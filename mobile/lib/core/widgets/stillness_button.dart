import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum StillnessButtonVariant { primary, skyTonal, reportSoft, offlineSoft }

/// Tombol CTA pill 52dp Calm Blue dengan dukungan state default, disabled,
/// loading, error, dan offline sesuai Figma Component Set `Button`.
class StillnessButton extends StatelessWidget {
  const StillnessButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = StillnessButtonVariant.primary,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final StillnessButtonVariant variant;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;

    final (bg, fg, borderColor) = switch (variant) {
      StillnessButtonVariant.primary => (
          AppColors.ctaPrimary,
          AppColors.textOnCta,
          null,
        ),
      StillnessButtonVariant.skyTonal => (
          AppColors.accentSkyTint,
          AppColors.ctaPrimary,
          null,
        ),
      StillnessButtonVariant.reportSoft => (
          AppColors.reportBg,
          AppColors.reportText,
          AppColors.reportText.withValues(alpha: 0.35),
        ),
      StillnessButtonVariant.offlineSoft => (
          AppColors.offlineBg,
          AppColors.offlineText,
          AppColors.offlineText.withValues(alpha: 0.35),
        ),
    };

    return SizedBox(
      width: double.infinity,
      height: AppSpacing.ctaHeight,
      child: Opacity(
        opacity: isDisabled && !isLoading ? 0.45 : 1.0,
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            side: borderColor != null
                ? BorderSide(color: borderColor, width: 1)
                : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            splashColor: fg.withValues(alpha: 0.12),
            highlightColor: fg.withValues(alpha: 0.08),
            onTap: isDisabled ? null : onPressed,
            child: Center(
              child: isLoading
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            valueColor: AlwaysStoppedAnimation<Color>(fg),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          label,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: fg),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: 18, color: fg),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          label,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(color: fg),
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
