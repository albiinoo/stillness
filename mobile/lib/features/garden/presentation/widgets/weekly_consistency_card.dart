import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// Kartu Weekly Consistency (grafik batang Mon–Sun + persentase konsistensi)
/// selaras dengan layar Mindfulness Garden di Figma Calm Blue.
class WeeklyConsistencyCard extends StatelessWidget {
  const WeeklyConsistencyCard({
    super.key,
    required this.weeklyBars,
    required this.consistencyPercent,
  });

  final List<double> weeklyBars;
  final int consistencyPercent;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const double trackHeight = 64;

    return Container(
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
          Text('Weekly Consistency', style: textTheme.titleMedium),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(_days.length, (i) {
                    final ratio = (i < weeklyBars.length ? weeklyBars[i] : 0.4)
                        .clamp(0.15, 1.0);
                    final isAccentBar = i == 2 || i == 5; // Wed & Sat highlight
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 10,
                          height: trackHeight,
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            color: AppColors.bgSurfaceMist,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeOut,
                            width: 10,
                            height: trackHeight * ratio,
                            decoration: BoxDecoration(
                              color: isAccentBar
                                  ? AppColors.accentSlateMid
                                  : AppColors.accentSkySoft,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _days[i],
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
              const SizedBox(width: 20),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$consistencyPercent%',
                    style: textTheme.displaySmall,
                  ),
                  Text('Konsistensi', style: textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
