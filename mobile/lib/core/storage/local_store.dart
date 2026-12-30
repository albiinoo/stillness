import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models/anon_user.dart';
import '../domain/models/garden_state.dart';
import '../domain/models/reflection.dart';

/// Provider SharedPreferences yang di-override di main.dart sebelum runApp.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider belum diinisialisasi');
});

final localStoreProvider = Provider<LocalStore>((ref) {
  return LocalStore(ref.watch(sharedPreferencesProvider));
});

/// Lapisan penyimpanan lokal Zero-PII untuk kontinuitas sesi, auto-draft,
/// antrean offline, riwayat refleksi, dan progres Mindfulness Garden.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static const _kAnonUser = 'stillness_anon_user_v1';
  static const _kPendingDraft = 'stillness_pending_draft_v1';
  static const _kReflections = 'stillness_reflections_v1';
  static const _kGardenState = 'stillness_garden_state_v1';
  static const _kHiddenWallIds = 'stillness_hidden_wall_ids_v1';
  static const _kWallReactions = 'stillness_wall_reactions_v1';
  static const _kThemeMode = 'stillness_theme_mode_v1';

  AnonUser? loadAnonUser() {
    final raw = _prefs.getString(_kAnonUser);
    if (raw == null) return null;
    try {
      return AnonUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveAnonUser(AnonUser user) async {
    await _prefs.setString(_kAnonUser, jsonEncode(user.toJson()));
  }

  ReflectionDraft? loadPendingDraft(String todayDateKey) {
    final raw = _prefs.getString(_kPendingDraft);
    if (raw == null) return null;
    try {
      final draft =
          ReflectionDraft.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (draft.dateKey != todayDateKey) return null;
      return draft;
    } catch (_) {
      return null;
    }
  }

  Future<void> savePendingDraft(ReflectionDraft draft) async {
    await _prefs.setString(_kPendingDraft, jsonEncode(draft.toJson()));
  }

  Future<void> clearPendingDraft() async {
    await _prefs.remove(_kPendingDraft);
  }

  List<Reflection> loadReflections() {
    final raw = _prefs.getString(_kReflections);
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => Reflection.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveReflections(List<Reflection> items) async {
    await _prefs.setString(
      _kReflections,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  GardenState loadGardenState() {
    final raw = _prefs.getString(_kGardenState);
    if (raw == null) return GardenState.initial();
    try {
      return GardenState.fromJson(jsonDecode(raw) as Map<String, dynamic>)
          .evaluateForDate(DateTime.now());
    } catch (_) {
      return GardenState.initial();
    }
  }

  Future<void> saveGardenState(GardenState state) async {
    await _prefs.setString(_kGardenState, jsonEncode(state.toJson()));
  }

  Set<String> loadHiddenWallIds() {
    return (_prefs.getStringList(_kHiddenWallIds) ?? const <String>[]).toSet();
  }

  Future<void> saveHiddenWallIds(Set<String> ids) async {
    await _prefs.setStringList(_kHiddenWallIds, ids.toList());
  }

  Map<String, Set<String>> loadWallReactions() {
    final raw = _prefs.getString(_kWallReactions);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(
          key,
          Set<String>.from(value as List? ?? const <String>[]),
        ),
      );
    } catch (_) {
      return const {};
    }
  }

  Future<void> saveWallReactions(Map<String, Set<String>> reactions) async {
    final serialized = reactions.map(
      (key, value) => MapEntry(key, value.toList()),
    );
    await _prefs.setString(_kWallReactions, jsonEncode(serialized));
  }

  String loadThemeModeName() => _prefs.getString(_kThemeMode) ?? 'light';

  Future<void> saveThemeModeName(String modeName) async {
    await _prefs.setString(_kThemeMode, modeName);
  }
}
