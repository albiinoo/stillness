import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/stillness_button.dart';
import '../../domain/wall_post.dart';

/// Menampilkan Report Bottom Sheet Calm Blue non-blocking (slide-up 280ms).
/// Mengembalikan `ReportReason` yang dipilih jika pengguna menekan Kirim.
Future<ReportReason?> showReportBottomSheet(BuildContext context) {
  return showModalBottomSheet<ReportReason>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.bgSurface,
    barrierColor: AppColors.textPrimary.withValues(alpha: 0.42),
    builder: (_) => const _ReportBottomSheetContent(),
  );
}

class _ReportBottomSheetContent extends StatefulWidget {
  const _ReportBottomSheetContent();

  @override
  State<_ReportBottomSheetContent> createState() =>
      _ReportBottomSheetContentState();
}

class _ReportBottomSheetContentState extends State<_ReportBottomSheetContent> {
  ReportReason? _selected = ReportReason.hateOrProfanity;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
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
          Text('Laporkan cerita ini', style: textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Cerita akan langsung disembunyikan dari feed-mu agar ruang ini tetap tenang dan aman.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          ...ReportReason.values.map((reason) {
            final isSel = _selected == reason;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selected = reason);
                },
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: AppSpacing.touchMin,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSel
                        ? AppColors.bgSurfaceSky
                        : AppColors.bgSurfaceMist,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: isSel
                          ? AppColors.borderFocus
                          : AppColors.borderSubtle,
                      width: isSel ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSel
                              ? AppColors.accentSky
                              : AppColors.bgSurface,
                          border: Border.all(
                            color: isSel
                                ? AppColors.accentSky
                                : AppColors.borderSubtle,
                            width: 1.5,
                          ),
                        ),
                        child: isSel
                            ? const Icon(
                                Icons.check_rounded,
                                size: 12,
                                color: AppColors.textOnCta,
                              )
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          reason.label,
                          style: textTheme.labelLarge,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 6),
          StillnessButton(
            label: 'Kirim laporan & sembunyikan',
            onPressed: _selected == null
                ? null
                : () => Navigator.of(context).pop(_selected),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: AppSpacing.touchMin,
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
              ),
              child: const Text('Batal'),
            ),
          ),
        ],
      ),
    );
  }
}
