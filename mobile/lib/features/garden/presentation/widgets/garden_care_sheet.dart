import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/stillness_button.dart';

/// Bottom sheet panduan cara merawat Mindfulness Garden (Gentle Streak).
Future<void> showGardenCareSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.bgSurface,
    barrierColor: AppColors.textPrimary.withValues(alpha: 0.42),
    builder: (_) => const _GardenCareSheetContent(),
  );
}

class _GardenCareSheetContent extends StatelessWidget {
  const _GardenCareSheetContent();

  static const _rules = [
    (
      '1',
      '1 refleksi harian = +1 hari tumbuh',
      'Baik disimpan di Jurnal Privat maupun dibagikan ke Wall of Empathy, tanamanmu tetap bertumbuh.',
    ),
    (
      '2',
      'Absen tidak pernah mereset ke 0',
      'Jika absen ≥ 2 hari, tanaman hanya layu sementara. Level dan total harimu tetap tersimpan aman.',
    ),
    (
      '3',
      'Pulih instan lewat 1 refleksi baru',
      'Kapan pun kamu siap kembali, satu refleksi singkat langsung menyegarkan tanamanmu kembali.',
    ),
  ];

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
          Text('Cara Merawat Mindfulness Garden', style: textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            'Kebunmu dirancang dengan Gentle Streak agar tetap ramah tanpa rasa bersalah.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 14),
          ..._rules.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.bgSurfaceMist,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.accentSkyTint,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        r.$1,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.ctaPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.$2,
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(r.$3, style: textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          StillnessButton(
            label: 'Mengerti, lanjut merawat',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
