import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/gentle_snackbar.dart';
import '../../../core/widgets/icon_button_48.dart';
import '../../../core/widgets/stillness_button.dart';
import '../../onboarding/presentation/onboarding_controller.dart';
import 'crisis_bottom_sheet.dart';

/// Layar Profile, Privasi, Pengaturan Content Warning, Disclaimer Non-Medis,
/// dan akses cepat ke Crisis Support Bottom Sheet (offline-ready).
class ProfilePrivacyScreen extends ConsumerWidget {
  const ProfilePrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final themeMode = ref.watch(themeModeControllerProvider);
    final themeController = ref.read(themeModeControllerProvider.notifier);
    final isMidnight = themeMode == ThemeMode.dark;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textTheme = theme.textTheme;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.bgSurface;
    final mistColor =
        isDark ? AppColors.darkSurfaceMist : AppColors.bgSurfaceMist;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.borderSubtle;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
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
                  Text('Profile & Privasi', style: textTheme.titleLarge),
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
                    // Anonymous Identity Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: borderColor),
                        boxShadow: isDark ? const [] : AppTheme.coolCardShadow,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: const BoxDecoration(
                              color: AppColors.accentSkyTint,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.spa_outlined,
                              color: AppColors.ctaPrimary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.aliasName,
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Anonim · Zero-PII di perangkat ini',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          IconButton48(
                            icon: Icons.refresh_rounded,
                            tooltip: 'Acak nickname anonim',
                            backgroundColor: AppColors.bgSurfaceSky,
                            iconColor: AppColors.accentSlateMid,
                            showBorder: false,
                            onPressed: () async {
                              HapticFeedback.lightImpact();
                              await controller.randomizeAlias();
                              if (context.mounted) {
                                showGentleSnackbar(
                                  context,
                                  message: 'Nickname anonim diperbarui.',
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Privacy & Content Warning Settings
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Filter Content Warning (Wall)',
                                      style: textTheme.labelLarge,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Saring kata pemicu secara otomatis',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: state.contentWarningEnabled,
                                onChanged: controller.setContentWarning,
                              ),
                            ],
                          ),
                          Divider(
                            height: 24,
                            color: borderColor,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Mode Permukaan',
                                      style: textTheme.labelLarge,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      isMidnight
                                          ? 'Midnight Slate (Gelap Tenang)'
                                          : 'Calm Blue (Terang Lembut)',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: isDark
                                            ? AppColors.accentSkySoft
                                            : AppColors.accentSky,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: isMidnight,
                                onChanged: (enabled) async {
                                  HapticFeedback.selectionClick();
                                  await themeController
                                      .setMidnightSlate(enabled);
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Penyimpanan Sesi',
                                style: textTheme.labelLarge,
                              ),
                              Text(
                                'Terkait Perangkat (MVP)',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Non-Medical Disclaimer Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: mistColor,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Disclaimer Non-Medis',
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Stillness adalah aplikasi refleksi harian dan dukungan empati ringan, bukan alat diagnosis, terapi klinis, atau pengganti psikolog/psikiater. Kami tidak mengumpulkan nama asli, email, nomor HP, atau lokasi presisi.',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Quick-Access Crisis Support Card (Offline-Ready)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.reportBg,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Butuh bantuan profesional segera?',
                            style: textTheme.titleMedium?.copyWith(
                              color: AppColors.reportText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Akses layanan darurat 112/119, Kemenkes, Into The Light, dan panduan Grounding 5-4-3-2-1 meski sedang offline.',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          StillnessButton(
                            label: 'Buka Bantuan Krisis (Offline-Ready)',
                            variant: StillnessButtonVariant.primary,
                            onPressed: () => showCrisisBottomSheet(context),
                          ),
                        ],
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
}
