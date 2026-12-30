import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Banner botani biru lembut untuk Wall of Empathy ("Kita tumbuh pelan-pelan bersama.")
/// menggunakan CustomPainter agar ringan dan 100% offline tanpa aset raster.
class CalmWallBanner extends StatelessWidget {
  const CalmWallBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        width: double.infinity,
        height: 116,
        decoration: BoxDecoration(
          color: AppColors.bgSurfaceSky,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: CustomPaint(
          painter: _BotanicalBannerPainter(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 230),
                child: Text(
                  'Kita tumbuh pelan-pelan\nbersama.',
                  style: textTheme.titleLarge?.copyWith(
                    color: AppColors.ctaPrimary,
                    height: 1.35,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BotanicalBannerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Soft off-white glow in center
    final glowPaint = Paint()
      ..color = AppColors.bgSurface.withValues(alpha: 0.72);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.46, size.height * 0.5),
        width: size.width * 0.78,
        height: size.height * 1.05,
      ),
      glowPaint,
    );

    final stemPaint = Paint()
      ..color = AppColors.accentSkySoft.withValues(alpha: 0.7)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final leafLight = Paint()..color = AppColors.accentSkyTint;
    final leafMid = Paint()
      ..color = AppColors.accentSkySoft.withValues(alpha: 0.55);

    // Top-left gentle branch
    final tlStem = Path()
      ..moveTo(-4, 14)
      ..quadraticBezierTo(24, 14, 48, 38);
    canvas.drawPath(tlStem, stemPaint);

    _drawLeaf(canvas, const Offset(22, 16), -0.4, 18, 9, leafMid);
    _drawLeaf(canvas, const Offset(38, 25), 0.1, 17, 8, leafLight);

    // Bottom-right graceful botanical leaves
    final brStem = Path()
      ..moveTo(size.width + 4, size.height + 2)
      ..quadraticBezierTo(
        size.width - 42,
        size.height - 20,
        size.width - 66,
        size.height - 70,
      );
    canvas.drawPath(brStem, stemPaint);

    _drawLeaf(
      canvas,
      Offset(size.width - 54, size.height - 46),
      -2.3,
      26,
      12,
      leafMid,
    );
    _drawLeaf(
      canvas,
      Offset(size.width - 34, size.height - 34),
      -1.4,
      28,
      13,
      leafLight,
    );
    _drawLeaf(
      canvas,
      Offset(size.width - 66, size.height - 64),
      -2.9,
      22,
      10,
      leafLight,
    );
    _drawLeaf(
      canvas,
      Offset(size.width - 20, size.height - 56),
      -1.1,
      24,
      11,
      leafMid,
    );
  }

  void _drawLeaf(
    Canvas canvas,
    Offset center,
    double angle,
    double length,
    double width,
    Paint paint,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.5, -width, length, 0)
      ..quadraticBezierTo(length * 0.5, width, 0, 0);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
