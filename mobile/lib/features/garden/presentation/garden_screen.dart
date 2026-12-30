import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/models/garden_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/gentle_snackbar.dart';
import '../../../core/widgets/icon_button_48.dart';
import '../../../core/widgets/stillness_button.dart';
import '../../crisis_support/presentation/crisis_bottom_sheet.dart';
import '../../daily_prompt/presentation/daily_prompt_controller.dart';
import 'widgets/calm_plant_illustration.dart';
import 'widgets/check_in_strip_card.dart';
import 'widgets/garden_care_sheet.dart';
import 'widgets/weekly_consistency_card.dart';

/// Layar Mindfulness Garden Calm Blue:
/// - Weekly Consistency bar chart + persentase
/// - Kartu stage tanaman virtual (line-art biru tenang) + status Gentle Recovery
/// - 7-day check-in strip (S M T W T F S)
/// - CTA "Rawat tanaman" + Bottom Sheet info cara merawat
class GardenScreen extends ConsumerWidget {
  const GardenScreen({
    super.key,
    required this.onCarePlantTap,
  });

  final VoidCallback onCarePlantTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promptState = ref.watch(dailyPromptControllerProvider);
    final promptController = ref.read(dailyPromptControllerProvider.notifier);
    final garden = promptState.gardenState;
    final isWilted = garden.health == GardenHealth.wilted;
    final textTheme = Theme.of(context).textTheme;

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
                        Text('Mindfulness Garden', style: textTheme.titleLarge),
                        const SizedBox(height: 1),
                        Text(
                          isWilted
                              ? 'Progresmu tetap terjaga tanpa reset'
                              : 'Tumbuh pelan dari refleksi harianmu',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  // Demo pill untuk menguji transisi Gentle Recovery (Wilted <-> Healthy)
                  InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      promptController.toggleDemoWilted();
                      showGentleSnackbar(
                        context,
                        message: isWilted
                            ? 'Tanamanmu segar kembali · ${garden.totalActiveDays} hari terjaga!'
                            : 'Simulasi absen ≥ 2 hari: tanaman layu tanpa reset progres.',
                        isOfflineStyle: !isWilted,
                      );
                    },
                    child: Container(
                      height: 36,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isWilted
                            ? AppColors.offlineBg
                            : AppColors.bgSurface,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Text(
                        isWilted ? 'Layu' : 'Segar',
                        style: textTheme.bodySmall?.copyWith(
                          color: isWilted
                              ? AppColors.offlineText
                              : AppColors.accentSlateMid,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton48(
                    icon: Icons.info_outline_rounded,
                    tooltip: 'Cara merawat kebun',
                    iconColor: AppColors.accentSlateMid,
                    onPressed: () => showGardenCareSheet(context),
                  ),
                  const SizedBox(width: 6),
                  IconButton48(
                    icon: Icons.medical_information_outlined,
                    tooltip: 'Bantuan Krisis',
                    backgroundColor: AppColors.reportBg,
                    iconColor: AppColors.reportText,
                    showBorder: false,
                    onPressed: () => showCrisisBottomSheet(context),
                  ),
                ],
              ),
            ),

            // Scrollable Cards
            Expanded(
              child: ListView(
                key: const PageStorageKey<String>('garden_scroll'),
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                children: [
                  WeeklyConsistencyCard(
                    weeklyBars: garden.weeklyBars,
                    consistencyPercent: garden.consistencyPercent,
                  ),
                  const SizedBox(height: 14),

                  // Virtual Plant Stage & Gentle Recovery Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.bgSurface,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      border: Border.all(color: AppColors.borderSubtle),
                      boxShadow: AppTheme.coolCardShadow,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CalmPlantIllustration(
                              level: garden.level,
                              health: garden.health,
                              size: const Size(98, 112),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${garden.stageName}\n(Level ${garden.level})',
                                    style: textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    isWilted
                                        ? 'Tidak apa-apa sempat beristirahat. ${garden.totalActiveDays} hari progresmu tetap aman.'
                                        : 'Tanaman bertumbuh dari refleksi harianmu (${garden.totalActiveDays} hari aktif).',
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Inner Gentle Recovery Info Box
                        InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          onTap: () => showGardenCareSheet(context),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isWilted
                                  ? AppColors.offlineBg
                                  : AppColors.bgSurfaceSky,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.spa_outlined,
                                  size: 20,
                                  color: isWilted
                                      ? AppColors.offlineText
                                      : AppColors.accentSky,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isWilted
                                            ? 'Satu refleksi menyegarkannya kembali'
                                            : 'Tanaman bisa dipulihkan',
                                        style: textTheme.labelLarge?.copyWith(
                                          color: isWilted
                                              ? AppColors.offlineText
                                              : AppColors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'absen 1 hari tidak mereset progres',
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: isWilted
                                      ? AppColors.offlineText
                                      : AppColors.accentSlateMid,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 7-Day Check-In Strip
                  CheckInStripCard(checkInDays: garden.checkInDays),
                ],
              ),
            ),

            // Bottom Thumb-Zone CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
              child: StillnessButton(
                label: isWilted ? 'Segarkan tanaman hari ini' : 'Rawat tanaman',
                onPressed: onCarePlantTap,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
