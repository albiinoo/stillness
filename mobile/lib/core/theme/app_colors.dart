import 'package:flutter/material.dart';

/// Stillness Calm Blue Design Tokens (selaras dengan Figma & docs/UI_UX_SPEC.md).
/// Hindari merah menyala untuk notifikasi biasa; gunakan Soft Amber & Muted Rose-Slate.
abstract final class AppColors {
  // Surfaces & Backgrounds (Light — Calm Blue)
  static const Color bgCanvas = Color(0xFFF6F8FA);
  static const Color bgSurface = Color(0xFFFFFFFF);
  static const Color bgSurfaceMist = Color(0xFFEDF2F6);
  static const Color bgSurfaceSky = Color(0xFFE4EEF6);

  // Borders
  static const Color borderSubtle = Color(0xFFDCE4EC);
  static const Color borderFocus = Color(0xFF4F79A4);

  // Typography
  static const Color textPrimary = Color(0xFF182430);
  static const Color textSecondary = Color(0xFF5A6B7B);
  static const Color textMuted = Color(0xFF8A9AA8);
  static const Color textOnCta = Color(0xFFFFFFFF);

  // Primary CTA (Deep Slate Blue)
  static const Color ctaPrimary = Color(0xFF1E2E3E);
  static const Color ctaPrimaryAlt = Color(0xFF1F3A52);
  static const Color ctaPressed = Color(0xFF15222E);

  // Supporting Accents (Soft Sky, Muted Teal-Blue, Dusty Periwinkle)
  static const Color accentSky = Color(0xFF4F79A4);
  static const Color accentSkySoft = Color(0xFF93B5D4);
  static const Color accentSkyTint = Color(0xFFD6E5F3);
  static const Color accentSlateMid = Color(0xFF3D5E7C);

  static const Color accentTealBg = Color(0xFFE3F0F4);
  static const Color accentTealText = Color(0xFF4E8091);

  static const Color accentPeriwinkleBg = Color(0xFFEAEFF8);
  static const Color accentPeriwinkleText = Color(0xFF6878A8);

  // Calm Semantic Colors (No Bright Red)
  static const Color offlineBg = Color(0xFFFEF6E8);
  static const Color offlineText = Color(0xFF805723);

  static const Color reportBg = Color(0xFFF8ECEB);
  static const Color reportText = Color(0xFF8C4742);

  // Midnight Slate (Dark Calm Optional Mode)
  static const Color darkCanvas = Color(0xFF101820);
  static const Color darkSurface = Color(0xFF17222D);
  static const Color darkSurfaceMist = Color(0xFF1F2D3B);
  static const Color darkBorder = Color(0xFF2A3B4C);
  static const Color darkTextPrimary = Color(0xFFEBF0F5);
  static const Color darkTextSecondary = Color(0xFFA7B6C5);
}

/// Grid spacing 4/8pt & minimum touch target Android 48dp.
abstract final class AppSpacing {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double touchMin = 48;
  static const double ctaHeight = 52;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 22;
  static const double sheet = 24;
  static const double pill = 999;
}
