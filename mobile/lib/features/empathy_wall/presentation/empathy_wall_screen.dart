import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/models/empathy_reaction.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/gentle_snackbar.dart';
import '../../../core/widgets/icon_button_48.dart';
import '../../../core/widgets/stillness_button.dart';
import '../../crisis_support/presentation/crisis_bottom_sheet.dart';
import '../domain/empathy_wall_state.dart';
import '../domain/wall_post.dart';
import 'empathy_wall_controller.dart';
import 'widgets/calm_wall_banner.dart';
import 'widgets/empathy_chip.dart';
import 'widgets/report_bottom_sheet.dart';

/// Layar Wall of Empathy Calm Blue:
/// - Filter pills 48dp (Semua, Kuliah, Overthinking, Lelah, Harapan)
/// - Banner ilustrasi botani biru tenang
/// - Feed kartu anonim dengan 3 EmpathyChip + Undo snackbar 3,5 detik
/// - Tombol Report 48dp -> ReportBottomSheet + instant local hide + Undo 4 detik
/// - Loading skeleton & Empty state suportif
class EmpathyWallScreen extends ConsumerWidget {
  const EmpathyWallScreen({
    super.key,
    required this.onShareAnonymously,
  });

  final VoidCallback onShareAnonymously;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(empathyWallControllerProvider);
    final controller = ref.read(empathyWallControllerProvider.notifier);
    final textTheme = Theme.of(context).textTheme;
    final posts = state.visiblePosts;

    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Wall of Empathy', style: textTheme.titleLarge),
                        const SizedBox(height: 1),
                        Text(
                          'Ruang saling menguatkan secara anonim',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton48(
                    icon: Icons.medical_information_outlined,
                    tooltip: 'Bantuan Krisis (Offline-Ready)',
                    backgroundColor: AppColors.reportBg,
                    iconColor: AppColors.reportText,
                    showBorder: false,
                    onPressed: () => showCrisisBottomSheet(context),
                  ),
                ],
              ),
            ),

            // Horizontal Topic Filter Pills (48dp touch targets)
            SizedBox(
              height: AppSpacing.touchMin,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: EmpathyWallState.topics.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final topic = EmpathyWallState.topics[index];
                  final isActive = state.selectedTopic == topic;
                  return Material(
                    color: isActive
                        ? AppColors.accentSkyTint
                        : AppColors.bgSurface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      side: isActive
                          ? BorderSide.none
                          : const BorderSide(color: AppColors.borderSubtle),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        controller.selectTopic(topic);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Center(
                          child: Text(
                            topic,
                            style: textTheme.labelLarge?.copyWith(
                              color: isActive
                                  ? AppColors.ctaPrimary
                                  : AppColors.textSecondary,
                              fontWeight: isActive
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Main Feed Area
            Expanded(
              child: RefreshIndicator(
                color: AppColors.accentSky,
                backgroundColor: AppColors.bgSurface,
                onRefresh: controller.refresh,
                child: ListView(
                  key: const PageStorageKey<String>('empathy_wall_scroll'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  children: [
                    const CalmWallBanner(),
                    const SizedBox(height: 14),
                    if (state.isLoading)
                      ...List.generate(2, (_) => const _WallSkeletonCard())
                    else if (posts.isEmpty)
                      _WallEmptyCard(
                        selectedTopic: state.selectedTopic,
                        onResetTopic: () => controller.selectTopic('Semua'),
                      )
                    else
                      ...posts.map(
                        (post) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _WallPostCard(
                            post: post,
                            onToggleReaction: (type) async {
                              final added = await controller.toggleReaction(
                                post.id,
                                type,
                              );
                              if (context.mounted && added) {
                                showGentleSnackbar(
                                  context,
                                  message:
                                      '"${type.label}" terkirim secara anonim',
                                  actionLabel: 'Urungkan',
                                  onAction: () =>
                                      controller.toggleReaction(post.id, type),
                                );
                              }
                            },
                            onReportTap: () async {
                              final reason =
                                  await showReportBottomSheet(context);
                              if (reason == null) return;
                              await controller.reportPost(post.id, reason);
                              if (context.mounted) {
                                showGentleSnackbar(
                                  context,
                                  message:
                                      'Cerita disembunyikan. Terima kasih telah menjaga ruang ini.',
                                  duration: const Duration(seconds: 4),
                                  actionLabel: 'Urungkan',
                                  onAction: () =>
                                      controller.undoHidePost(post.id),
                                );
                              }
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Bottom Thumb-Zone CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
              child: StillnessButton(
                label: 'Bagikan anonim',
                onPressed: onShareAnonymously,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WallPostCard extends StatelessWidget {
  const _WallPostCard({
    required this.post,
    required this.onToggleReaction,
    required this.onReportTap,
  });

  final WallPost post;
  final ValueChanged<EmpathyReactionType> onToggleReaction;
  final VoidCallback onReportTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 16),
      decoration: BoxDecoration(
        color: AppColors.bgSurfaceMist,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(
                  color: AppColors.accentSkyTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  size: 16,
                  color: AppColors.accentSlateMid,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${post.authorAlias} · ${post.relativeTime} · ${post.topic}',
                  style: textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton48(
                icon: Icons.more_vert_rounded,
                tooltip: 'Laporkan cerita',
                backgroundColor: AppColors.bgSurface,
                iconColor: AppColors.textSecondary,
                onPressed: onReportTap,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Text(post.content, style: textTheme.bodyMedium),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: EmpathyReactionType.values.map((type) {
              final reaction = post.reactions[type]!;
              return EmpathyChip(
                reaction: reaction,
                onTap: () => onToggleReaction(type),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _WallSkeletonCard extends StatelessWidget {
  const _WallSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: AppColors.bgSurfaceMist,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 140,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.bgSurfaceMist,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.bgSurfaceMist,
                borderRadius: BorderRadius.circular(7),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 220,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.bgSurfaceMist,
                borderRadius: BorderRadius.circular(7),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [110.0, 92.0, 96.0]
                  .map(
                    (w) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Container(
                        width: w,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.bgSurfaceMist,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _WallEmptyCard extends StatelessWidget {
  const _WallEmptyCard({
    required this.selectedTopic,
    required this.onResetTopic,
  });

  final String selectedTopic;
  final VoidCallback onResetTopic;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.bgSurfaceSky,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.spa_outlined,
              color: AppColors.accentSky,
              size: 26,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Belum ada cerita di topik "$selectedTopic" hari ini.',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Kamu bisa mencoba topik lain atau menjadi yang pertama berbagi refleksi ringan secara anonim.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          StillnessButton(
            label: 'Tampilkan semua topik',
            variant: StillnessButtonVariant.skyTonal,
            onPressed: onResetTopic,
          ),
        ],
      ),
    );
  }
}
