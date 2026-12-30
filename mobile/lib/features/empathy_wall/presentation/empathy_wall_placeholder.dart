import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Placeholder Wall of Empathy (akan diisi penuh pada Iterasi 2).
class EmpathyWallPlaceholder extends StatelessWidget {
  const EmpathyWallPlaceholder({super.key});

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
                  Icons.favorite_border_rounded,
                  size: 40,
                  color: AppColors.accentSky,
                ),
                const SizedBox(height: 12),
                Text('Wall of Empathy', style: textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'Akan diimplementasikan pada Iterasi 2 (Filter Topik, Feed Anonim, 3 Reaksi Empati + Undo, dan Report Bottom Sheet).',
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
