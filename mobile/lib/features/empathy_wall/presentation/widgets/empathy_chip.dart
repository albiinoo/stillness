import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/domain/models/empathy_reaction.dart';
import '../../../../core/theme/app_colors.dart';

/// Tombol reaksi empati terarah 48dp (Sky Blue, Muted Teal-Blue, Dusty Periwinkle).
class EmpathyChip extends StatelessWidget {
  const EmpathyChip({
    super.key,
    required this.reaction,
    required this.onTap,
  });

  final EmpathyReaction reaction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final selected = reaction.isSelectedByMe;

    final (icon, selBg, selFg, selBorder, iconCol) = switch (reaction.type) {
      EmpathyReactionType.relate => (
          Icons.favorite_rounded,
          AppColors.accentSkyTint,
          AppColors.ctaPrimary,
          AppColors.accentSky,
          AppColors.accentSky,
        ),
      EmpathyReactionType.cheer => (
          Icons.auto_awesome_rounded,
          AppColors.accentTealBg,
          AppColors.accentTealText,
          AppColors.accentTealText,
          AppColors.accentTealText,
        ),
      EmpathyReactionType.hug => (
          Icons.volunteer_activism_rounded,
          AppColors.accentPeriwinkleBg,
          AppColors.accentPeriwinkleText,
          AppColors.accentPeriwinkleText,
          AppColors.accentPeriwinkleText,
        ),
    };

    return SizedBox(
      height: AppSpacing.touchMin,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? selBg : AppColors.bgSurface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? selBorder : AppColors.borderSubtle,
            width: 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            onTap: () {
              HapticFeedback.lightImpact();
              onTap();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 15, color: iconCol),
                  const SizedBox(width: 6),
                  Text(
                    reaction.type.label,
                    style: textTheme.bodySmall?.copyWith(
                      color: selected ? selFg : AppColors.textPrimary,
                      fontWeight:
                          selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '· ${reaction.count}',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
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
