import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/models/reflection.dart';
import '../../../core/moderation/content_guard.dart';
import '../../daily_prompt/presentation/daily_prompt_controller.dart';
import '../data/journal_repository.dart';
import '../domain/journal_state.dart';

final journalControllerProvider =
    NotifierProvider<JournalController, JournalState>(
  JournalController.new,
);

class PrivacyChangeResult {
  const PrivacyChangeResult({
    required this.changed,
    this.moderationResult,
  });

  final bool changed;
  final ModerationResult? moderationResult;
}

class JournalController extends Notifier<JournalState> {
  @override
  JournalState build() {
    // Reaktif bila ada refleksi baru yang disimpan dari Daily Prompt
    ref.watch(
      dailyPromptControllerProvider.select((s) => s.todayReflection?.id),
    );
    final repo = ref.watch(journalRepositoryProvider);
    return JournalState(reflections: repo.loadAll());
  }

  void setVisibilityFilter(JournalVisibilityFilter filter) {
    state = state.copyWith(visibilityFilter: filter, clearError: true);
  }

  void setTopicFilter(String topic) {
    state = state.copyWith(topicFilter: topic, clearError: true);
  }

  void resetFilters() {
    state = state.copyWith(
      visibilityFilter: JournalVisibilityFilter.all,
      topicFilter: 'Semua',
      clearError: true,
    );
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true, clearError: true);
    await Future<void>.delayed(const Duration(milliseconds: 280));
    final repo = ref.read(journalRepositoryProvider);
    state = state.copyWith(reflections: repo.loadAll(), isLoading: false);
  }

  /// Mengubah privasi entri (Private <-> Wall of Empathy) dengan pemeriksaan
  /// ContentGuard wajib saat mempublikasikan ke Wall.
  Future<PrivacyChangeResult> changeVisibility({
    required Reflection reflection,
    required bool shareToWall,
  }) async {
    if (shareToWall) {
      final mod = ContentGuard.evaluate(
        text: reflection.displaySummary,
        isSharingToWall: true,
      );
      if (!mod.isAllowedOnWall) {
        return PrivacyChangeResult(changed: false, moderationResult: mod);
      }
    }

    final repo = ref.read(journalRepositoryProvider);
    final nextList = await repo.updateVisibility(
      reflectionId: reflection.id,
      visibility: shareToWall
          ? ReflectionVisibility.wallOfEmpathy
          : ReflectionVisibility.privateOnly,
    );
    state = state.copyWith(reflections: nextList);
    return const PrivacyChangeResult(changed: true);
  }

  Future<void> deleteReflection(String reflectionId) async {
    final repo = ref.read(journalRepositoryProvider);
    final nextList = await repo.deleteById(reflectionId);
    state = state.copyWith(reflections: nextList);
  }
}
