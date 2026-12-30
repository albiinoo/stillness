import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Tombol ikon melingkar dengan ukuran tepat 48x48dp (standar ergonomis Android).
class IconButton48 extends StatelessWidget {
  const IconButton48({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.backgroundColor = AppColors.bgSurface,
    this.iconColor = AppColors.textPrimary,
    this.showBorder = true,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color iconColor;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: AppSpacing.touchMin,
        height: AppSpacing.touchMin,
        child: Material(
          color: backgroundColor,
          shape: CircleBorder(
            side: showBorder
                ? const BorderSide(color: AppColors.borderSubtle, width: 1)
                : BorderSide.none,
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: Icon(icon, size: 20, color: iconColor),
          ),
        ),
      ),
    );
  }
}
