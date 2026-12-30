import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// Strip 7-day check-in (S M T W T F S) dengan ikon centang biru lembut.
class CheckInStripCard extends StatelessWidget {
  const CheckInStripCard({
    super.key,
    required this.checkInDays,
  });

  final List<bool> checkInDays;
  static const _labels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppTheme.coolCardShadow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(_labels.length, (i) {
          final done = i < checkInDays.length && checkInDays[i];
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_labels[i], style: textTheme.bodySmall),
              const SizedBox(height: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: done ? AppColors.accentSkySoft : AppColors.bgSurface,
                  shape: BoxShape.circle,
                  border: done
                      ? null
                      : Border.all(color: AppColors.borderSubtle, width: 1.5),
                ),
                child: done
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: AppColors.textOnCta,
                      )
                    : null,
              ),
            ],
          );
        }),
      ),
    );
  }
}
