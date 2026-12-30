import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/domain/models/garden_state.dart';
import '../../../core/domain/models/prompt.dart';
import '../../../core/domain/models/reflection.dart';
import '../../../core/storage/local_store.dart';

final dailyPromptRepositoryProvider = Provider<DailyPromptRepository>((ref) {
  return DailyPromptRepository(ref.watch(localStoreProvider));
});

class SaveReflectionOutput {
  const SaveReflectionOutput({
    required this.reflection,
    required this.gardenState,
    required this.queuedOffline,
  });

  final Reflection reflection;
  final GardenState gardenState;
  final bool queuedOffline;
}

/// Repository mock/lokal untuk Daily Prompt, Auto-Draft, Offline Queue,
/// dan pembaruan atomik Mindfulness Garden (siap ditukar ke REST/Firebase).
class DailyPromptRepository {
  DailyPromptRepository(this._store);

  final LocalStore _store;
  final _uuid = const Uuid();

  static String formatDateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Prompt getTodayPrompt({DateTime? now}) {
    final date = now ?? DateTime.now();
    final dateKey = formatDateKey(date);
    return Prompt(
      id: 'prompt-$dateKey',
      dateKey: dateKey,
      topic: 'Kuliah',
      question: 'Hal kecil apa yang bikin kamu tetap jalan hari ini?',
      subtitle: 'Pilih yang paling menggambarkan perasaanmu saat ini',
      options: const [
        PromptOption(
          code: 'A',
          label: 'Secangkir kopi / teh hangat di pagi hari',
        ),
        PromptOption(
          code: 'B',
          label: 'Istirahat sejenak dari tugas & kuliah',
        ),
        PromptOption(
          code: 'C',
          label: 'Obrolan ringan bareng teman / keluarga',
        ),
        PromptOption(
          code: 'D',
          label: 'Menyelesaikan satu hal kecil hari ini',
        ),
      ],
    );
  }

  ReflectionDraft? loadDraft(String todayDateKey) =>
      _store.loadPendingDraft(todayDateKey);

  Future<void> saveDraft(ReflectionDraft draft) =>
      _store.savePendingDraft(draft);

  Future<void> clearDraft() => _store.clearPendingDraft();

  GardenState loadGarden() => _store.loadGardenState();

  Reflection? findTodayReflection(String todayDateKey) {
    final all = _store.loadReflections();
    for (final item in all) {
      if (formatDateKey(item.createdAt) == todayDateKey) return item;
    }
    return null;
  }

  bool hasPendingOfflineItems() {
    return _store
        .loadReflections()
        .any((r) => r.syncStatus == ReflectionSyncStatus.pendingOffline);
  }

  Future<SaveReflectionOutput> submitReflection({
    required Prompt prompt,
    required String clientRequestId,
    required String authorAlias,
    required String? selectedOptionCode,
    required String? selectedOptionLabel,
    required String note,
    required ReflectionVisibility visibility,
    required bool isOffline,
  }) async {
    // Simulasi latensi ringan jaringan agar state loading terasa natural
    await Future<void>.delayed(const Duration(milliseconds: 280));

    final existing = List<Reflection>.from(_store.loadReflections());

    // Idempotency guard: jangan duplikasi jika clientRequestId sudah tersimpan
    Reflection? duplicate;
    for (final r in existing) {
      if (r.clientRequestId == clientRequestId) {
        duplicate = r;
        break;
      }
    }
    if (duplicate != null) {
      return SaveReflectionOutput(
        reflection: duplicate,
        gardenState: _store.loadGardenState(),
        queuedOffline:
            duplicate.syncStatus == ReflectionSyncStatus.pendingOffline,
      );
    }

    final reflection = Reflection(
      id: _uuid.v4(),
      clientRequestId: clientRequestId,
      promptId: prompt.id,
      promptQuestion: prompt.question,
      topic: prompt.topic,
      authorAlias: authorAlias,
      selectedOptionCode: selectedOptionCode,
      selectedOptionLabel: selectedOptionLabel,
      note: note.trim(),
      visibility: visibility,
      syncStatus: isOffline
          ? ReflectionSyncStatus.pendingOffline
          : ReflectionSyncStatus.synced,
      createdAt: DateTime.now(),
    );

    existing.insert(0, reflection);
    await _store.saveReflections(existing);

    // Update Mindfulness Garden (Gentle Streak: +1 hari, pulihkan bila layu)
    final updatedGarden =
        _store.loadGardenState().recordReflection(prompt.dateKey);
    await _store.saveGardenState(updatedGarden);

    // Bersihkan pending_draft setelah tersimpan (baik online maupun offline queue)
    await _store.clearPendingDraft();

    return SaveReflectionOutput(
      reflection: reflection,
      gardenState: updatedGarden,
      queuedOffline: isOffline,
    );
  }

  /// Sinkronisasi antrean offline saat koneksi kembali tersedia.
  Future<int> syncOfflineQueue() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final items = _store.loadReflections();
    var syncedCount = 0;
    final next = items.map((item) {
      if (item.syncStatus == ReflectionSyncStatus.pendingOffline) {
        syncedCount++;
        return item.copyWith(syncStatus: ReflectionSyncStatus.synced);
      }
      return item;
    }).toList();
    if (syncedCount > 0) {
      await _store.saveReflections(next);
    }
    return syncedCount;
  }
}
