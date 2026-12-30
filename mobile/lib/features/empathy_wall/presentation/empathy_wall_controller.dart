import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/models/empathy_reaction.dart';
import '../../daily_prompt/presentation/daily_prompt_controller.dart';
import '../../journal/presentation/journal_controller.dart';
import '../data/empathy_wall_repository.dart';
import '../domain/empathy_wall_state.dart';
import '../domain/wall_post.dart';

final empathyWallControllerProvider =
    NotifierProvider<EmpathyWallController, EmpathyWallState>(
  EmpathyWallController.new,
);

class EmpathyWallController extends Notifier<EmpathyWallState> {
  @override
  EmpathyWallState build() {
    // Reaktif terhadap submission baru dari Daily Prompt & perubahan privasi/hapus di Journal
    ref.watch(
      dailyPromptControllerProvider.select((s) => s.todayReflection?.id),
    );
    ref.watch(journalControllerProvider.select((s) => s.reflections));
    final repo = ref.watch(empathyWallRepositoryProvider);
    return EmpathyWallState(
      selectedTopic: 'Semua',
      posts: repo.loadFeed(),
      hiddenIds: repo.loadHiddenIds(),
    );
  }

  void selectTopic(String topic) {
    state = state.copyWith(selectedTopic: topic, clearError: true);
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final repo = ref.read(empathyWallRepositoryProvider);
    state = state.copyWith(
      posts: repo.loadFeed(),
      hiddenIds: repo.loadHiddenIds(),
      isLoading: false,
    );
  }

  /// Optimistic UI (< 50ms) untuk 3 reaksi empati terarah.
  /// Mengembalikan `true` jika reaksi baru diaktifkan (untuk memicu snackbar Undo).
  Future<bool> toggleReaction(String postId, EmpathyReactionType type) async {
    var becameSelected = false;
    final updatedPosts = state.posts.map((post) {
      if (post.id != postId) return post;
      final current = post.reactions[type];
      if (current == null) return post;
      final toggled = current.toggle();
      becameSelected = toggled.isSelectedByMe;
      final nextReactions =
          Map<EmpathyReactionType, EmpathyReaction>.from(post.reactions);
      nextReactions[type] = toggled;
      return post.copyWith(reactions: nextReactions);
    }).toList();

    state = state.copyWith(posts: updatedPosts);

    // Persist reaction state lokal
    final repo = ref.read(empathyWallRepositoryProvider);
    final stored = Map<String, Set<String>>.from(repo.loadMyReactions());
    final setForPost = Set<String>.from(stored[postId] ?? const <String>{});
    if (becameSelected) {
      setForPost.add(type.name);
    } else {
      setForPost.remove(type.name);
    }
    stored[postId] = setForPost;
    await repo.saveMyReactions(stored);

    return becameSelected;
  }

  /// Instant local hide saat pengguna melaporkan postingan + increment reportCount.
  Future<void> reportPost(String postId, ReportReason reason) async {
    final nextHidden = Set<String>.from(state.hiddenIds)..add(postId);
    final updatedPosts = state.posts.map((post) {
      if (post.id != postId) return post;
      return post.copyWith(reportCount: post.reportCount + 1);
    }).toList();

    state = state.copyWith(posts: updatedPosts, hiddenIds: nextHidden);

    final repo = ref.read(empathyWallRepositoryProvider);
    await repo.saveHiddenIds(nextHidden);
  }

  /// Memungkinkan Undo singkat (4 detik) jika pengguna tidak sengaja menyembunyikan.
  Future<void> undoHidePost(String postId) async {
    final nextHidden = Set<String>.from(state.hiddenIds)..remove(postId);
    final updatedPosts = state.posts.map((post) {
      if (post.id != postId) return post;
      return post.copyWith(
        reportCount: post.reportCount > 0 ? post.reportCount - 1 : 0,
      );
    }).toList();

    state = state.copyWith(posts: updatedPosts, hiddenIds: nextHidden);

    final repo = ref.read(empathyWallRepositoryProvider);
    await repo.saveHiddenIds(nextHidden);
  }
}
