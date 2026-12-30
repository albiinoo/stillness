import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import 'onboarding_controller.dart';

/// Layar Splash ringan dengan transisi fade 250ms langsung ke Home jika sesi
/// anonim sudah tersimpan (Zero-Friction Continuity).
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({
    super.key,
    required this.onResolved,
  });

  final void Function(bool isOnboarded) onResolved;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      final isOnboarded = ref.read(onboardingControllerProvider).isOnboarded;
      widget.onResolved(isOnboarded);
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  color: AppColors.bgSurfaceSky,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: const Icon(
                  Icons.spa_outlined,
                  size: 52,
                  color: AppColors.ctaPrimary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Stillness',
                style: textTheme.displaySmall?.copyWith(
                  color: AppColors.ctaPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Ruang refleksi harian yang tenang, anonim, dan bebas tekanan.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                'Anonim · Zero-PII · Non-medis',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
