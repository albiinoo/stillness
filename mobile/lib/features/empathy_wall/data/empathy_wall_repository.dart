import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/models/empathy_reaction.dart';
import '../../../core/domain/models/reflection.dart';
import '../../../core/storage/local_store.dart';
import '../domain/wall_post.dart';

final empathyWallRepositoryProvider = Provider<EmpathyWallRepository>((ref) {
  return EmpathyWallRepository(ref.watch(localStoreProvider));
});

/// Repository mock/lokal untuk Wall of Empathy.
/// Menggabungkan postingan publik anonim milik pengguna (dari Daily Prompt)
/// dengan seed refleksi komunitas yang tenang.
class EmpathyWallRepository {
  EmpathyWallRepository(this._store);

  final LocalStore _store;

  Set<String> loadHiddenIds() => _store.loadHiddenWallIds();

  Future<void> saveHiddenIds(Set<String> ids) => _store.saveHiddenWallIds(ids);

  Map<String, Set<String>> loadMyReactions() => _store.loadWallReactions();

  Future<void> saveMyReactions(Map<String, Set<String>> map) =>
      _store.saveWallReactions(map);

  List<WallPost> loadFeed() {
    final myReactions = _store.loadWallReactions();

    // 1. Ambil refleksi publik milik pengguna sendiri dari LocalStore
    final myPublicReflections = _store
        .loadReflections()
        .where((r) => r.visibility == ReflectionVisibility.wallOfEmpathy)
        .map((r) {
      final selected = myReactions[r.id] ?? const <String>{};
      return WallPost(
        id: r.id,
        topic: r.topic,
        authorAlias: 'Anonim (Kamu)',
        relativeTime: _formatRelative(r.createdAt),
        content: r.displaySummary,
        isMine: true,
        reactions: _buildReactions(
          r.id,
          relateCount: 1,
          cheerCount: 2,
          hugCount: 1,
          selectedNames: selected,
        ),
      );
    }).toList();

    // 2. Seed cerita komunitas anonim (Zero-PII)
    final seeds = <WallPost>[
      _seed(
        id: 'wall-seed-1',
        topic: 'Kuliah',
        relativeTime: '2 jam lalu',
        content:
            'Hari ini tugas numpuk banget, tapi seneng bisa nyelesain satu tugas yang paling susah. Ternyata aku bisa kalau dicoba pelan-pelan.',
        relate: 24,
        cheer: 32,
        hug: 18,
        myReactions: myReactions,
      ),
      _seed(
        id: 'wall-seed-2',
        topic: 'Lelah',
        relativeTime: '3 jam lalu',
        content:
            'Malam ini aku mengizinkan diriku tidur lebih awal tanpa merasa bersalah. Besok masih ada waktu untuk lanjut mencicil lagi.',
        relate: 19,
        cheer: 15,
        hug: 27,
        myReactions: myReactions,
      ),
      _seed(
        id: 'wall-seed-3',
        topic: 'Overthinking',
        relativeTime: '5 jam lalu',
        content:
            'Kadang takut progresku lebih lambat dari teman-teman lain, tapi setelah tarik napas sebentar aku ingat tiap orang punya ritmenya masing-masing.',
        relate: 31,
        cheer: 22,
        hug: 29,
        myReactions: myReactions,
      ),
      _seed(
        id: 'wall-seed-4',
        topic: 'Harapan',
        relativeTime: '6 jam lalu',
        content:
            'Semoga minggu depan terasa lebih ringan, dan semoga kita semua tetap punya ruang buat istirahat di tengah sibuknya semester ini.',
        relate: 14,
        cheer: 28,
        hug: 16,
        myReactions: myReactions,
      ),
    ];

    return [...myPublicReflections, ...seeds];
  }

  WallPost _seed({
    required String id,
    required String topic,
    required String relativeTime,
    required String content,
    required int relate,
    required int cheer,
    required int hug,
    required Map<String, Set<String>> myReactions,
  }) {
    final selected = myReactions[id] ?? const <String>{};
    return WallPost(
      id: id,
      topic: topic,
      authorAlias: 'Anonim',
      relativeTime: relativeTime,
      content: content,
      reactions: _buildReactions(
        id,
        relateCount: relate,
        cheerCount: cheer,
        hugCount: hug,
        selectedNames: selected,
      ),
    );
  }

  Map<EmpathyReactionType, EmpathyReaction> _buildReactions(
    String postId, {
    required int relateCount,
    required int cheerCount,
    required int hugCount,
    required Set<String> selectedNames,
  }) {
    final rSel = selectedNames.contains(EmpathyReactionType.relate.name);
    final cSel = selectedNames.contains(EmpathyReactionType.cheer.name);
    final hSel = selectedNames.contains(EmpathyReactionType.hug.name);
    return {
      EmpathyReactionType.relate: EmpathyReaction(
        reflectionId: postId,
        type: EmpathyReactionType.relate,
        count: relateCount + (rSel ? 1 : 0),
        isSelectedByMe: rSel,
      ),
      EmpathyReactionType.cheer: EmpathyReaction(
        reflectionId: postId,
        type: EmpathyReactionType.cheer,
        count: cheerCount + (cSel ? 1 : 0),
        isSelectedByMe: cSel,
      ),
      EmpathyReactionType.hug: EmpathyReaction(
        reflectionId: postId,
        type: EmpathyReactionType.hug,
        count: hugCount + (hSel ? 1 : 0),
        isSelectedByMe: hSel,
      ),
    };
  }

  String _formatRelative(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inHours < 1) return '${diff.inMinutes} menit lalu';
    if (diff.inDays < 1) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }
}
