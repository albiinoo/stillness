import 'package:flutter/material.dart';

import '../../../../core/domain/models/garden_state.dart';
import '../../../../core/theme/app_colors.dart';

/// Ilustrasi tanaman virtual bergaya line-art Calm Slate Blue (sesuai mockup)
/// dengan transisi halus 450ms antara state Healthy dan Wilted (Gentle Recovery).
class CalmPlantIllustration extends StatelessWidget {
  const CalmPlantIllustration({
    super.key,
    required this.level,
    required this.health,
    this.size = const Size(104, 120),
  });

  final int level;
  final GardenHealth health;
  final Size size;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: CustomPaint(
        key: ValueKey('plant_${level}_${health.name}'),
        size: size,
        painter: _CalmPlantPainter(level: level, health: health),
      ),
    );
  }
}

class _CalmPlantPainter extends CustomPainter {
  _CalmPlantPainter({required this.level, required this.health});

  final int level;
  final GardenHealth health;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 112;
    final sy = size.height / 128;
    canvas.save();
    canvas.scale(sx, sy);

    final isHealthy = health == GardenHealth.healthy;

    final outline = Paint()
      ..color = isHealthy ? AppColors.ctaPrimary : AppColors.textSecondary
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final potOutline = Paint()
      ..color = AppColors.ctaPrimary
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leafFill1 = Paint()
      ..color = isHealthy ? const Color(0xFFC5D9EB) : AppColors.borderSubtle;
    final leafFill2 = Paint()
      ..color = isHealthy ? const Color(0xFFA6C4DF) : const Color(0xFFC6D4E1);
    final leafFill3 = Paint()
      ..color = isHealthy ? AppColors.accentSkyTint : AppColors.bgSurfaceMist;

    // 1. Stem & Leaves
    if (isHealthy) {
      final stemTop = level >= 3 ? 32.0 : (level == 2 ? 44.0 : 58.0);
      canvas.drawLine(const Offset(56, 74), Offset(56, stemTop), outline);

      // Left leaf
      final leftLeaf = Path()
        ..moveTo(56, 56)
        ..cubicTo(38, 54, 28, 42, 31, 30)
        ..cubicTo(44, 31, 54, 41, 56, 56);
      canvas.drawPath(leftLeaf, leafFill1);
      canvas.drawPath(leftLeaf, outline);

      if (level >= 2) {
        // Right leaf
        final rightLeaf = Path()
          ..moveTo(56, 48)
          ..cubicTo(74, 46, 84, 34, 81, 22)
          ..cubicTo(68, 23, 58, 33, 56, 48);
        canvas.drawPath(rightLeaf, leafFill2);
        canvas.drawPath(rightLeaf, outline);
      }

      if (level >= 3) {
        // Center top sprout / bud
        final topLeaf = Path()
          ..moveTo(56, 36)
          ..cubicTo(49, 25, 50, 15, 56, 10)
          ..cubicTo(62, 15, 63, 25, 56, 36);
        canvas.drawPath(topLeaf, leafFill3);
        canvas.drawPath(topLeaf, outline);
      }

      if (level >= 4) {
        // Subtle bloom halo dot for Mekar Teduh
        final bloomPaint = Paint()..color = AppColors.accentSky;
        canvas.drawCircle(const Offset(56, 16), 4.5, bloomPaint);
      }
    } else {
      // Gentle wilted pose (drooping calmly, never harsh/dead)
      final stem = Path()
        ..moveTo(56, 74)
        ..quadraticBezierTo(56, 52, 73, 40);
      canvas.drawPath(stem, outline);

      final wLeaf1 = Path()
        ..moveTo(58, 56)
        ..cubicTo(43, 58, 34, 65, 36, 71)
        ..cubicTo(47, 70, 55, 64, 58, 56);
      canvas.drawPath(wLeaf1, leafFill1);
      canvas.drawPath(wLeaf1, outline);

      final wLeaf2 = Path()
        ..moveTo(68, 46)
        ..cubicTo(80, 48, 87, 56, 84, 63)
        ..cubicTo(74, 61, 68, 54, 68, 46);
      canvas.drawPath(wLeaf2, leafFill2);
      canvas.drawPath(wLeaf2, outline);
    }

    // 2. Clean Minimalist Slate-Blue Pot
    final potBody = Path()
      ..moveTo(34, 80)
      ..lineTo(78, 80)
      ..lineTo(73, 114)
      ..quadraticBezierTo(72, 120, 66, 120)
      ..lineTo(46, 120)
      ..quadraticBezierTo(40, 120, 39, 114)
      ..close();
    canvas.drawPath(
      potBody,
      Paint()..color = isHealthy ? AppColors.bgSurfaceSky : AppColors.bgSurfaceMist,
    );
    canvas.drawPath(potBody, potOutline);

    final rim = RRect.fromRectAndRadius(
      const Rect.fromLTWH(29, 72, 54, 10),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      rim,
      Paint()..color = isHealthy ? AppColors.accentSkyTint : AppColors.borderSubtle,
    );
    canvas.drawRRect(rim, potOutline);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CalmPlantPainter oldDelegate) =>
      oldDelegate.level != level || oldDelegate.health != health;
}
