import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../daily_prompt/presentation/daily_prompt_controller.dart';

/// Placeholder Mindfulness Garden (membaca live GardenState; visual lengkap di Iterasi 2).
class GardenPlaceholder extends ConsumerWidget {
  const GardenPlaceholder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garden = ref.watch(dailyPromptControllerProvider).gardenState;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.bgCanvas,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.spa_outlined,
                  size: 44,
                  color: AppColors.accentSky,
                ),
                const SizedBox(height: 12),
                Text(
                  '${garden.stageName} (Level ${garden.level})',
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  '${garden.totalActiveDays} hari aktif · ${garden.consistencyPercent}% konsistensi.\nGrafik mingguan, 7-day strip, & Gentle Recovery UI akan dibangun pada Iterasi 2.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
