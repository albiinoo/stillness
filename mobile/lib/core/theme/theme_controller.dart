import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_store.dart';

final themeModeControllerProvider =
    StateNotifierProvider<ThemeModeController, ThemeMode>((ref) {
  return ThemeModeController(ref.watch(localStoreProvider));
});

/// Mengelola preferensi permukaan Calm Blue (Light) vs Midnight Slate (Dark)
/// dengan penyimpanan persisten di LocalStore (Zero-PII).
class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController(this._store) : super(_parseMode(_store.loadThemeModeName()));

  final LocalStore _store;

  static ThemeMode _parseMode(String raw) {
    switch (raw) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await _store.saveThemeModeName(mode.name);
  }

  Future<void> setMidnightSlate(bool enabled) {
    return setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
  }
}
