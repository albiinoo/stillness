import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/models/reflection.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_button_48.dart';
import '../../../core/widgets/stillness_button.dart';
import '../../crisis_support/presentation/crisis_bottom_sheet.dart';
import '../../crisis_support/presentation/profile_privacy_screen.dart';
import '../../daily_prompt/presentation/daily_prompt_controller.dart';
import '../domain/journal_state.dart';
import 'journal_controller.dart';
import 'reflection_detail_screen.dart';

/// Layar Journal & Insight Calm Blue:
/// - Ringkasan non-klinis bulanan (total refleksi, konsistensi, pill topik)
/// - Filter cepat 48dp (Semua / Privat / Wall + Topik)
/// - Daftar catatan Privat & Wall + transisi halus ke Detail Refleksi
/// - Skeleton loading & Supportive Empty State
class JournalScreen extends ConsumerWidget {
  const JournalScreen({
    super.key,
    required this.onWriteReflectionTap,
  });

  final VoidCallback onWriteReflectionTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(journalControllerProvider);
    final controller = ref.read(journalControllerProvider.notifier);
    final garden = ref.watch(dailyPromptControllerProvider).gardenState;
    final textTheme = Theme.of(context).textTheme;
    final items = state.filteredReflections;
    final summary = state.topicSummary;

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
                        Text('Journal & Insight', style: textTheme.titleLarge),
                        const SizedBox(height: 1),
                        Text(
                          'Riwayat & ringkasan ringan pribadimu',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton48(
                    icon: Icons.medical_information_outlined,
                    tooltip: 'Bantuan Krisis',
                    backgroundColor: AppColors.reportBg,
                    iconColor: AppColors.reportText,
                    showBorder: false,
                    onPressed: () => showCrisisBottomSheet(context),
                  ),
                  const SizedBox(width: 6),
                  IconButton48(
                    icon: Icons.person_outline_rounded,
                    tooltip: 'Profile, Privasi & Disclaimer',
                    backgroundColor: AppColors.accentSkyTint,
                    iconColor: AppColors.ctaPrimary,
                    showBorder: false,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ProfilePrivacyScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            Expanded(
              child: RefreshIndicator(
                color: AppColors.accentSky,
                backgroundColor: AppColors.bgSurface,
                onRefresh: controller.refresh,
                child: ListView(
                  key: const PageStorageKey<String>('journal_scroll'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  children: [
                    // Gentle Non-Clinical Insight Summary Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.bgSurface,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: AppColors.borderSubtle),
                        boxShadow: AppTheme.coolCardShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ringkasan Refleksi',
                                    style: textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${state.reflections.length} Catatan Tersimpan',
                                    style: textTheme.titleMedium,
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accentSkyTint,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.pill),
                                ),
                                child: Text(
                                  '${garden.consistencyPercent}% Konsisten',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.ctaPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (summary.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: summary.entries.map((entry) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.bgSurfaceSky,
                                    borderRadius:
                                        BorderRadius.circular(AppRadius.pill),
                                  ),
                                  child: Text(
                                    '${entry.key} · ${entry.value}',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.ctaPrimary,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 48dp Visibility Filter Row
                    SizedBox(
                      height: AppSpacing.touchMin,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          ...JournalVisibilityFilter.values.map((vf) {
                            final active = state.visibilityFilter == vf;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _FilterChip48(
                                label: vf.label,
                                isActive: active,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  controller.setVisibilityFilter(vf);
                                },
                              ),
                            );
                          }),
                          _FilterChip48(
                            label: state.topicFilter == 'Semua'
                                ? 'Topik ▾'
                                : '${state.topicFilter} ▾',
                            isActive: state.topicFilter != 'Semua',
                            onTap: () => _pickTopicFilter(
                              context,
                              state.topicFilter,
                              controller.setTopicFilter,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // List / Skeleton / Empty States
                    if (state.isLoading)
                      ...List.generate(2, (_) => const _JournalSkeleton())
                    else if (items.isEmpty)
                      _JournalEmptyCard(
                        hasFilter: state.hasActiveFilter,
                        onPrimaryTap: state.hasActiveFilter
                            ? controller.resetFilters
                            : onWriteReflectionTap,
                      )
                    else
                      ...items.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _JournalCard(
                            reflection: item,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ReflectionDetailScreen(
                                    reflectionId: item.id,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickTopicFilter(
    BuildContext context,
    String current,
    ValueChanged<String> onSelected,
  ) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      backgroundColor: AppColors.bgSurface,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter Topik Catatan',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: JournalState.topicOptions
                  .map(
                    (t) => _FilterChip48(
                      label: t,
                      isActive: current == t,
                      onTap: () => Navigator.of(ctx).pop(t),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
    if (chosen != null) onSelected(chosen);
  }
}

class _FilterChip48 extends StatelessWidget {
  const _FilterChip48({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      height: AppSpacing.touchMin,
      child: Material(
        color: isActive ? AppColors.accentSkyTint : AppColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          side: isActive
              ? BorderSide.none
              : const BorderSide(color: AppColors.borderSubtle),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: textTheme.labelLarge?.copyWith(
                  color:
                      isActive ? AppColors.ctaPrimary : AppColors.textSecondary,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _JournalCard extends StatelessWidget {
  const _JournalCard({
    required this.reflection,
    required this.onTap,
  });

  final Reflection reflection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isPublic =
        reflection.visibility == ReflectionVisibility.wallOfEmpathy;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final dateStr =
        '${reflection.createdAt.day} ${months[reflection.createdAt.month - 1]} · ${reflection.topic}';

    return Material(
      color: isPublic ? AppColors.bgSurfaceMist : AppColors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.borderSubtle),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(dateStr, style: textTheme.bodySmall),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isPublic
                          ? AppColors.accentSkyTint
                          : AppColors.bgSurfaceMist,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPublic
                              ? Icons.public_rounded
                              : Icons.lock_outline_rounded,
                          size: 12,
                          color: isPublic
                              ? AppColors.ctaPrimary
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isPublic ? 'Wall of Empathy' : 'Privat',
                          style: textTheme.bodySmall?.copyWith(
                            color: isPublic
                                ? AppColors.ctaPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                reflection.displaySummary,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium,
              ),
              if (reflection.syncStatus ==
                  ReflectionSyncStatus.pendingOffline) ...[
                const SizedBox(height: 8),
                Text(
                  '○ Tersimpan lokal, akan disinkronkan',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.offlineText,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _JournalSkeleton extends StatelessWidget {
  const _JournalSkeleton();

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
            Container(
              width: 120,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.bgSurfaceMist,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
            const SizedBox(height: 10),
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
              width: 210,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.bgSurfaceMist,
                borderRadius: BorderRadius.circular(7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JournalEmptyCard extends StatelessWidget {
  const _JournalEmptyCard({
    required this.hasFilter,
    required this.onPrimaryTap,
  });

  final bool hasFilter;
  final VoidCallback onPrimaryTap;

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
            width: 56,
            height: 56,
            decoration: const BoxDecoration(
              color: AppColors.bgSurfaceSky,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: AppColors.accentSky,
              size: 26,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            hasFilter
                ? 'Tidak ada catatan untuk filter ini'
                : 'Ruang catatanmu siap menemani',
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            hasFilter
                ? 'Coba reset filter untuk melihat seluruh catatan yang tersimpan.'
                : 'Tidak perlu menulis panjang. Satu kalimat singkat hari ini sudah lebih dari cukup.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          StillnessButton(
            label: hasFilter ? 'Reset filter' : 'Tulis refleksi pertama',
            variant: hasFilter
                ? StillnessButtonVariant.skyTonal
                : StillnessButtonVariant.primary,
            onPressed: onPrimaryTap,
          ),
        ],
      ),
    );
  }
}
