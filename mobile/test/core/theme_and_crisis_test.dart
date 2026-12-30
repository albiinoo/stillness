import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stillness/core/storage/local_store.dart';
import 'package:stillness/core/theme/app_colors.dart';
import 'package:stillness/core/theme/app_theme.dart';
import 'package:stillness/core/theme/theme_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('Midnight Slate Theme & ThemeModeController', () {
    test('AppTheme.dark menggunakan token Midnight Slate yang tenang', () {
      final dark = AppTheme.dark();
      expect(dark.brightness, Brightness.dark);
      expect(dark.scaffoldBackgroundColor, AppColors.darkCanvas);
      expect(dark.colorScheme.surface, AppColors.darkSurface);
      expect(dark.colorScheme.outline, AppColors.darkBorder);
    });

    test('ThemeModeController default Calm Blue dan menyimpan preferensi Midnight Slate',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = LocalStore(prefs);

      final controller = ThemeModeController(store);
      expect(controller.state, ThemeMode.light);

      await controller.setMidnightSlate(true);
      expect(controller.state, ThemeMode.dark);
      expect(store.loadThemeModeName(), 'dark');

      // Instance baru memuat preferensi yang sama (state continuity)
      final restored = ThemeModeController(LocalStore(prefs));
      expect(restored.state, ThemeMode.dark);
    });
  });
}
