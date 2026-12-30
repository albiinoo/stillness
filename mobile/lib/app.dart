import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/daily_prompt/presentation/daily_prompt_controller.dart';
import 'features/daily_prompt/presentation/daily_prompt_screen.dart';
import 'features/empathy_wall/presentation/empathy_wall_screen.dart';
import 'features/garden/presentation/garden_screen.dart';
import 'features/journal/presentation/journal_screen.dart';
import 'features/onboarding/presentation/onboarding_screen.dart';
import 'features/onboarding/presentation/splash_screen.dart';

enum _EntryStage { splash, onboarding, home }

class StillnessApp extends StatefulWidget {
  const StillnessApp({super.key});

  @override
  State<StillnessApp> createState() => _StillnessAppState();
}

class _StillnessAppState extends State<StillnessApp> {
  _EntryStage _stage = _EntryStage.splash;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stillness',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: switch (_stage) {
          _EntryStage.splash => SplashScreen(
              key: const ValueKey('splash'),
              onResolved: (isOnboarded) {
                setState(() {
                  _stage =
                      isOnboarded ? _EntryStage.home : _EntryStage.onboarding;
                });
              },
            ),
          _EntryStage.onboarding => OnboardingScreen(
              key: const ValueKey('onboarding'),
              onFinished: () => setState(() => _stage = _EntryStage.home),
            ),
          _EntryStage.home => const AppShell(key: ValueKey('home')),
        },
      ),
    );
  }
}

/// Shell 4 tab utama menggunakan IndexedStack untuk mempertahankan state
/// & posisi scroll setiap tab (Android Seamlessness).
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _currentIndex = 0;

  void _goToTab(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        // Predictive back: jika di tab lain, kembali ke Home terlebih dahulu
        if (!didPop && _currentIndex != 0) {
          setState(() => _currentIndex = 0);
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: [
            DailyPromptScreen(onNavigateToTab: _goToTab),
            EmpathyWallScreen(
              onShareAnonymously: () {
                final ctrl =
                    ref.read(dailyPromptControllerProvider.notifier);
                final st = ref.read(dailyPromptControllerProvider);
                if (st.isCompletedToday) {
                  ctrl.startNewAdditionalReflection(shareToWall: true);
                } else {
                  ctrl.setShareToWall(true);
                }
                _goToTab(0);
              },
            ),
            GardenScreen(
              onCarePlantTap: () {
                final st = ref.read(dailyPromptControllerProvider);
                if (st.isCompletedToday &&
                    st.gardenState.health.name == 'wilted') {
                  ref
                      .read(dailyPromptControllerProvider.notifier)
                      .startNewAdditionalReflection();
                }
                _goToTab(0);
              },
            ),
            JournalScreen(
              onWriteReflectionTap: () => _goToTab(0),
            ),
          ],
        ),
        // Sembunyikan BottomNav saat soft keyboard terbuka agar Sticky Keyboard Bar lega
        bottomNavigationBar: isKeyboardOpen
            ? null
            : Container(
                decoration: const BoxDecoration(
                  color: AppColors.bgSurface,
                  border: Border(
                    top: BorderSide(color: AppColors.borderSubtle),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _NavItem(
                          icon: Icons.home_outlined,
                          activeIcon: Icons.home_rounded,
                          label: 'Home',
                          isActive: _currentIndex == 0,
                          onTap: () => _goToTab(0),
                        ),
                        _NavItem(
                          icon: Icons.favorite_border_rounded,
                          activeIcon: Icons.favorite_rounded,
                          label: 'Wall',
                          isActive: _currentIndex == 1,
                          onTap: () => _goToTab(1),
                        ),
                        _NavItem(
                          icon: Icons.spa_outlined,
                          activeIcon: Icons.spa_rounded,
                          label: 'Garden',
                          isActive: _currentIndex == 2,
                          onTap: () => _goToTab(2),
                        ),
                        _NavItem(
                          icon: Icons.book_outlined,
                          activeIcon: Icons.book_rounded,
                          label: 'Journal',
                          isActive: _currentIndex == 3,
                          onTap: () => _goToTab(3),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        constraints: const BoxConstraints(
          minWidth: 68,
          minHeight: AppSpacing.touchMin,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppColors.accentSkyTint : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              size: 20,
              color:
                  isActive ? AppColors.ctaPrimary : AppColors.textSecondary,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color:
                    isActive ? AppColors.ctaPrimary : AppColors.textSecondary,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
