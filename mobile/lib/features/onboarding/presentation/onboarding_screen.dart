import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/icon_button_48.dart';
import '../../../core/widgets/stillness_button.dart';
import '../../crisis_support/presentation/crisis_bottom_sheet.dart';
import '../data/onboarding_repository.dart';
import 'onboarding_controller.dart';

/// 1-Step Zero-Friction Onboarding Calm Blue:
/// langsung menampilkan identitas anonim, pilihan avatar 48dp, topik favorit 48dp,
/// serta pengaturan Content Warning & disclaimer non-medis tanpa friksi berlebih.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinished,
  });

  final VoidCallback onFinished;

  static const _avatarIcons = <IconData>[
    Icons.spa_outlined,
    Icons.cloud_outlined,
    Icons.water_drop_outlined,
    Icons.nights_stay_outlined,
  ];

  static const _avatarColors = <Color>[
    AppColors.accentSkyTint,
    AppColors.accentTealBg,
    AppColors.accentPeriwinkleBg,
    AppColors.bgSurfaceMist,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentSkyTint,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Text(
                            'Siap dalam 10 detik · Zero-PII',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.ctaPrimary,
                            ),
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
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Selamat datang di Stillness',
                      style: textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Refleksi ringan dalam < 2 menit. Identitas anonimmu sudah disiapkan tanpa email atau nama asli.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Anon Nickname & Botanical Avatar Card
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
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: _avatarColors[state.avatarIndex],
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.borderFocus,
                                    width: 1.5,
                                  ),
                                ),
                                child: Icon(
                                  _avatarIcons[state.avatarIndex],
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
                                      'Nickname anonim · tersimpan di perangkat',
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
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  controller.randomizeAlias();
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: List.generate(_avatarIcons.length, (i) {
                              final selected = state.avatarIndex == i;
                              return Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    controller.selectAvatar(i);
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    width: AppSpacing.touchMin,
                                    height: AppSpacing.touchMin,
                                    decoration: BoxDecoration(
                                      color: _avatarColors[i],
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.borderFocus
                                            : AppColors.borderSubtle,
                                        width: selected ? 2 : 1,
                                      ),
                                    ),
                                    child: Icon(
                                      _avatarIcons[i],
                                      size: 20,
                                      color: AppColors.ctaPrimary,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Topic Selector (48dp Pills)
                    Text(
                      'Topik yang dekat denganmu (opsional)',
                      style: textTheme.labelLarge,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: OnboardingRepository.availableTopics.map((t) {
                        final selected = state.selectedTopics.contains(t);
                        return SizedBox(
                          height: AppSpacing.touchMin,
                          child: Material(
                            color: selected
                                ? AppColors.accentSkyTint
                                : AppColors.bgSurface,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              side: BorderSide(
                                color: selected
                                    ? AppColors.accentSky
                                    : AppColors.borderSubtle,
                              ),
                            ),
                            child: InkWell(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                controller.toggleTopic(t);
                              },
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 18),
                                child: Center(
                                  widthFactor: 1,
                                  child: Text(
                                    t,
                                    style: textTheme.labelLarge?.copyWith(
                                      color: selected
                                          ? AppColors.ctaPrimary
                                          : AppColors.textSecondary,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // Content Warning & Non-Medical Note
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.bgSurfaceSky,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Content Warning & Filter Aman',
                                      style: textTheme.labelLarge?.copyWith(
                                        color: AppColors.ctaPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Saring kata pemicu di Wall of Empathy',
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
                          const SizedBox(height: 8),
                          Text(
                            'Disclaimer Non-Medis: Stillness adalah ruang refleksi harian ringan, bukan layanan diagnosis atau pengganti tenaga kesehatan mental profesional.',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Thumb-zone Primary CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: StillnessButton(
                label: 'Mulai refleksi',
                isLoading: state.isSubmitting,
                onPressed: () async {
                  await controller.completeOnboarding();
                  onFinished();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
