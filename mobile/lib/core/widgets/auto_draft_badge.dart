import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

enum AutoDraftStatus { autoSaved, offlineQueued, inlineRetry }

/// Banner status kontinuitas draf & antrean offline non-intrusif.
class AutoDraftBadge extends StatelessWidget {
  const AutoDraftBadge({
    super.key,
    required this.status,
    required this.message,
    this.onRetry,
  });

  final AutoDraftStatus status;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (status) {
      AutoDraftStatus.autoSaved => (
          AppColors.bgSurfaceSky,
          AppColors.accentSlateMid,
          Icons.check_circle_outline_rounded,
        ),
      AutoDraftStatus.offlineQueued => (
          AppColors.offlineBg,
          AppColors.offlineText,
          Icons.cloud_off_rounded,
        ),
      AutoDraftStatus.inlineRetry => (
          AppColors.reportBg,
          AppColors.reportText,
          Icons.refresh_rounded,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg),
            ),
          ),
          if (status == AutoDraftStatus.inlineRetry && onRetry != null)
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: fg,
                minimumSize: const Size(48, 36),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                backgroundColor: AppColors.bgSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
              child: const Text('Coba lagi'),
            ),
        ],
      ),
    );
  }
}
