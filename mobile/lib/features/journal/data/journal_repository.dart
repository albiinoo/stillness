import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/models/reflection.dart';
import '../../../core/storage/local_store.dart';

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  return JournalRepository(ref.watch(localStoreProvider));
});

class JournalRepository {
  JournalRepository(this._store);

  final LocalStore _store;

  List<Reflection> loadAll() => _store.loadReflections();

  Future<List<Reflection>> updateVisibility({
    required String reflectionId,
    required ReflectionVisibility visibility,
  }) async {
    final items = _store.loadReflections();
    final updated = items.map((item) {
      if (item.id != reflectionId) return item;
      return item.copyWith(visibility: visibility);
    }).toList();
    await _store.saveReflections(updated);
    return updated;
  }

  /// Menghapus refleksi dari arsip lokal & Wall (jika publik) tanpa
  /// mengurangi progres Mindfulness Garden (sesuai PRD AC 5.2).
  Future<List<Reflection>> deleteById(String reflectionId) async {
    final items = _store.loadReflections();
    final next = items.where((item) => item.id != reflectionId).toList();
    await _store.saveReflections(next);
    return next;
  }
}
