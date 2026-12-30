import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Menampilkan floating Calm Blue snackbar non-intrusif dengan aksi opsional (Urungkan / Lihat).
void showGentleSnackbar(
  BuildContext context, {
  required String message,
  String? actionLabel,
  VoidCallback? onAction,
  bool isOfflineStyle = false,
  Duration duration = const Duration(milliseconds: 3500),
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: duration,
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      backgroundColor:
          isOfflineStyle ? AppColors.offlineBg : AppColors.ctaPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      content: Text(
        message,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color:
                  isOfflineStyle ? AppColors.offlineText : AppColors.textOnCta,
            ),
      ),
      action: actionLabel != null && onAction != null
          ? SnackBarAction(
              label: actionLabel,
              textColor: isOfflineStyle
                  ? AppColors.offlineText
                  : AppColors.accentSkySoft,
              onPressed: onAction,
            )
          : null,
    ),
  );
}
