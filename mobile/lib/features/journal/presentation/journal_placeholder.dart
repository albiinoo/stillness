import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Placeholder Journal & Insight (akan diimplementasikan penuh pada Iterasi 3).
class JournalPlaceholder extends StatelessWidget {
  const JournalPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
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
                  Icons.book_outlined,
                  size: 40,
                  color: AppColors.accentSky,
                ),
                const SizedBox(height: 12),
                Text('Journal & Insight', style: textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'Riwayat catatan, filter tanggal/topik, ubah privasi, dan hapus akan dibangun pada Iterasi 3.',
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
