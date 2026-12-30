import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/models/reflection.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gentle_snackbar.dart';
import '../../../core/widgets/icon_button_48.dart';
import '../../../core/widgets/stillness_button.dart';
import '../../crisis_support/presentation/crisis_bottom_sheet.dart';
import 'journal_controller.dart';

/// Layar Detail Refleksi Calm Blue:
/// menampilkan teks lengkap, toggle ubah privasi (Private <-> Wall of Empathy)
/// dengan ContentGuard, dan tombol hapus catatan (tanpa mengurangi progres kebun).
class ReflectionDetailScreen extends ConsumerWidget {
  const ReflectionDetailScreen({
    super.key,
    required this.reflectionId,
  });

  final String reflectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(journalControllerProvider);
    final controller = ref.read(journalControllerProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    Reflection? reflection;
    for (final item in state.reflections) {
      if (item.id == reflectionId) {
        reflection = item;
        break;
      }
    }

    if (reflection == null) {
      return Scaffold(
        backgroundColor: AppColors.bgCanvas,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Catatan tidak ditemukan.', style: textTheme.titleMedium),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final item = reflection;
    final isPublic = item.visibility == ReflectionVisibility.wallOfEmpathy;

    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      body: SafeArea(
        child: Column(
          children: [
            // Centered Nav with 48dp Back button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton48(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Kembali',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Text('Detail Refleksi', style: textTheme.titleLarge),
                  const SizedBox(width: 48, height: 48),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MetaTag(
                          label: _formatDateTime(item.createdAt),
                          bg: AppColors.bgSurfaceMist,
                          fg: AppColors.textSecondary,
                        ),
                        _MetaTag(
                          label: 'Topik: ${item.topic}',
                          bg: AppColors.accentSkyTint,
                          fg: AppColors.ctaPrimary,
                        ),
                        if (item.syncStatus ==
                            ReflectionSyncStatus.pendingOffline)
                          const _MetaTag(
                            label: 'Tersimpan lokal',
                            bg: AppColors.offlineBg,
                            fg: AppColors.offlineText,
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Full Reflection Content Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.bgSurface,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        border: Border.all(color: AppColors.borderSubtle),
                        boxShadow: AppTheme.coolCardShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.promptQuestion,
                            style: textTheme.titleMedium?.copyWith(
                              color: AppColors.accentSlateMid,
                            ),
                          ),
                          if (item.selectedOptionLabel != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              'Pilihan ${item.selectedOptionCode}: ${item.selectedOptionLabel}',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.accentSky,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          if (item.note.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(item.note, style: textTheme.bodyMedium),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Change Privacy Card (Private <-> Wall of Empathy)
                    Container(
                      padding: const EdgeInsets.all(16),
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
                              Expanded(
                                child: Text(
                                  'Bagikan anonim ke Wall of Empathy',
                                  style: textTheme.labelLarge,
                                ),
                              ),
                              Switch(
                                value: isPublic,
                                onChanged: (next) async {
                                  final res = await controller.changeVisibility(
                                    reflection: item,
                                    shareToWall: next,
                                  );
                                  if (!context.mounted) return;
                                  if (!res.changed &&
                                      res.moderationResult != null) {
                                    if (res.moderationResult!
                                        .triggersCrisisSupport) {
                                      await showCrisisBottomSheet(
                                        context,
                                        empathyLead: res
                                            .moderationResult!.friendlyMessage,
                                      );
                                    } else {
                                      showGentleSnackbar(
                                        context,
                                        message: res.moderationResult!
                                                .friendlyMessage ??
                                            'Catatan tetap disimpan secara privat.',
                                        isOfflineStyle: true,
                                      );
                                    }
                                    return;
                                  }
                                  showGentleSnackbar(
                                    context,
                                    message: next
                                        ? 'Refleksi dibagikan secara anonim ke Wall.'
                                        : 'Refleksi ditarik dari Wall ke Jurnal Privat.',
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isPublic
                                ? 'Saat ini tampil anonim di Wall of Empathy. Matikan toggle kapan saja untuk menariknya kembali ke Privat.'
                                : 'Saat ini hanya tersimpan di Jurnal Privat dan tidak dapat dilihat pengguna lain.',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Delete Action (52dp Soft Rose-Slate)
                    StillnessButton(
                      label: 'Hapus catatan ini',
                      icon: Icons.delete_outline_rounded,
                      variant: StillnessButtonVariant.reportSoft,
                      onPressed: () async {
                        final confirmed = await _confirmDelete(context);
                        if (!confirmed) return;
                        await controller.deleteReflection(item.id);
                        if (context.mounted) {
                          Navigator.of(context).pop();
                          showGentleSnackbar(
                            context,
                            message:
                                'Catatan dihapus. Progres Mindfulness Garden tetap terjaga.',
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Menghapus catatan tidak akan mengurangi progres kebunmu.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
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

  Future<bool> _confirmDelete(BuildContext context) async {
    final textTheme = Theme.of(context).textTheme;
    final res = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      backgroundColor: AppColors.bgSurface,
      barrierColor: AppColors.textPrimary.withValues(alpha: 0.42),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderSubtle,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Hapus catatan ini?', style: textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'Catatan akan dihapus dari Riwayat (dan Wall jika sebelumnya dibagikan). Progres Mindfulness Garden-mu tetap aman.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            StillnessButton(
              label: 'Ya, hapus catatan',
              variant: StillnessButtonVariant.reportSoft,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: AppSpacing.touchMin,
              child: TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Batal'),
              ),
            ),
          ],
        ),
      ),
    );
    return res ?? false;
  }

  String _formatDateTime(DateTime dt) {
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
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} · $hh:$mm';
  }
}

class _MetaTag extends StatelessWidget {
  const _MetaTag({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg),
      ),
    );
  }
}
