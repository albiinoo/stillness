import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/domain/models/garden_state.dart';
import '../../../core/domain/models/reflection.dart';
import '../../../core/moderation/content_guard.dart';
import '../../../core/storage/local_store.dart';
import '../../onboarding/presentation/onboarding_controller.dart';
import '../data/daily_prompt_repository.dart';
import '../domain/daily_prompt_state.dart';

final dailyPromptControllerProvider =
    NotifierProvider<DailyPromptController, DailyPromptState>(
  DailyPromptController.new,
);

class SubmitActionResult {
  const SubmitActionResult({
    required this.saved,
    this.queuedOffline = false,
    this.triggerCrisisSheet = false,
    this.moderationBlockedWall = false,
    this.message,
  });

  final bool saved;
  final bool queuedOffline;
  final bool triggerCrisisSheet;
  final bool moderationBlockedWall;
  final String? message;
}

class DailyPromptController extends Notifier<DailyPromptState> {
  Timer? _draftDebounce;
  final _uuid = const Uuid();

  @override
  DailyPromptState build() {
    ref.onDispose(() => _draftDebounce?.cancel());

    final repo = ref.watch(dailyPromptRepositoryProvider);
    final prompt = repo.getTodayPrompt();
    final draft = repo.loadDraft(prompt.dateKey);
    final todayReflection = repo.findTodayReflection(prompt.dateKey);
    final garden = repo.loadGarden();

    return DailyPromptState(
      prompt: prompt,
      clientRequestId: draft?.clientRequestId ?? _uuid.v4(),
      gardenState: garden,
      selectedOptionCode: draft?.selectedOptionCode,
      note: draft?.note ?? '',
      shareToWall: draft?.shareToWall ?? false,
      draftSavedAt: draft?.updatedAt,
      todayReflection: todayReflection,
      hasPendingOfflineQueue: repo.hasPendingOfflineItems(),
    );
  }

  void selectOption(String code) {
    final nextCode = state.selectedOptionCode == code ? null : code;
    state = state.copyWith(
      selectedOptionCode: nextCode,
      clearSelectedOption: nextCode == null,
      clearInlineError: true,
      clearModerationAlert: true,
    );
    _scheduleAutoDraft();
  }

  void updateNote(String value) {
    final clamped = value.length > DailyPromptState.maxNoteChars
        ? value.substring(0, DailyPromptState.maxNoteChars)
        : value;
    state = state.copyWith(
      note: clamped,
      clearInlineError: true,
      clearModerationAlert: true,
    );
    _scheduleAutoDraft();
  }

  void setShareToWall(bool value) {
    state = state.copyWith(
      shareToWall: value,
      clearModerationAlert: true,
    );
    _scheduleAutoDraft();
  }

  void toggleOfflineSimulation(bool offline) {
    state = state.copyWith(isOfflineMode: offline, clearInlineError: true);
  }

  void _scheduleAutoDraft() {
    _draftDebounce?.cancel();
    _draftDebounce = Timer(const Duration(milliseconds: 400), persistDraftNow);
  }

  /// Dipanggil otomatis oleh debounce maupun lifecycle `onPause()` / `inactive`.
  Future<void> persistDraftNow() async {
    if (state.isCompletedToday) return;
    final repo = ref.read(dailyPromptRepositoryProvider);
    final now = DateTime.now();
    final draft = ReflectionDraft(
      dateKey: state.prompt.dateKey,
      clientRequestId: state.clientRequestId,
      selectedOptionCode: state.selectedOptionCode,
      note: state.note,
      shareToWall: state.shareToWall,
      updatedAt: now,
    );
    if (!draft.hasContent) {
      await repo.clearDraft();
      state = state.copyWith(clearDraftSavedAt: true);
      return;
    }
    await repo.saveDraft(draft);
    state = state.copyWith(draftSavedAt: now);
  }

  /// Submit refleksi dengan pemeriksaan ContentGuard (krisis, PII, profanity)
  /// dan dukungan offline queue tanpa menghapus input pengguna.
  Future<SubmitActionResult> submit({bool forcePrivate = false}) async {
    if (!state.canSubmit) {
      state = state.copyWith(
        inlineError:
            'Pilih salah satu opsi atau tulis satu kalimat singkat dulu ya.',
      );
      return const SubmitActionResult(saved: false);
    }

    final isSharingWall = forcePrivate ? false : state.shareToWall;
    final combinedText = [
      if (state.selectedOptionLabel != null) state.selectedOptionLabel!,
      state.note,
    ].join(' ');

    final mod = ContentGuard.evaluate(
      text: combinedText,
      isSharingToWall: isSharingWall,
    );

    // Jika terdeteksi kata kunci krisis dan user mencoba posting ke Wall -> blokir Wall
    if (mod.triggersCrisisSupport && isSharingWall) {
      state = state.copyWith(moderationAlert: mod);
      return SubmitActionResult(
        saved: false,
        triggerCrisisSheet: true,
        moderationBlockedWall: true,
        message: mod.friendlyMessage,
      );
    }

    // Jika terdeteksi PII/profanity pada publikasi Wall -> tawarkan Edit atau Simpan Privat
    if (!mod.isAllowedOnWall && !mod.triggersCrisisSupport) {
      state = state.copyWith(moderationAlert: mod);
      return SubmitActionResult(
        saved: false,
        moderationBlockedWall: true,
        message: mod.friendlyMessage,
      );
    }

    state = state.copyWith(
      isSubmitting: true,
      clearInlineError: true,
      clearModerationAlert: true,
    );

    final repo = ref.read(dailyPromptRepositoryProvider);
    final user = ref.read(onboardingControllerProvider).currentUser;

    final out = await repo.submitReflection(
      prompt: state.prompt,
      clientRequestId: state.clientRequestId,
      authorAlias: user?.aliasName ?? 'Anonim',
      selectedOptionCode: state.selectedOptionCode,
      selectedOptionLabel: state.selectedOptionLabel,
      note: state.note,
      visibility: isSharingWall
          ? ReflectionVisibility.wallOfEmpathy
          : ReflectionVisibility.privateOnly,
      isOffline: state.isOfflineMode,
    );

    state = state.copyWith(
      isSubmitting: false,
      todayReflection: out.reflection,
      gardenState: out.gardenState,
      hasPendingOfflineQueue: repo.hasPendingOfflineItems(),
      clearDraftSavedAt: true,
    );

    return SubmitActionResult(
      saved: true,
      queuedOffline: out.queuedOffline,
      triggerCrisisSheet: mod.triggersCrisisSupport,
      message: out.queuedOffline
          ? 'Tersimpan lokal, akan disinkronkan saat online'
          : 'Refleksi tersimpan · Kebun tumbuh!',
    );
  }

  Future<int> retrySyncOfflineQueue() async {
    if (state.isOfflineMode) return 0;
    final repo = ref.read(dailyPromptRepositoryProvider);
    final synced = await repo.syncOfflineQueue();
    final updatedToday = repo.findTodayReflection(state.prompt.dateKey);
    state = state.copyWith(
      todayReflection: updatedToday,
      hasPendingOfflineQueue: repo.hasPendingOfflineItems(),
    );
    return synced;
  }

  /// Memungkinkan pengguna menulis refleksi tambahan baru pada hari yang sama.
  void startNewAdditionalReflection({bool shareToWall = false}) {
    state = state.copyWith(
      clientRequestId: _uuid.v4(),
      clearTodayReflection: true,
      clearSelectedOption: true,
      note: '',
      shareToWall: shareToWall,
      clearDraftSavedAt: true,
      clearModerationAlert: true,
      clearInlineError: true,
    );
  }

  /// Helper demo untuk menguji transisi Gentle Recovery (Healthy <-> Wilted).
  Future<void> toggleDemoWilted() async {
    final nextHealth = state.gardenState.health == GardenHealth.healthy
        ? GardenHealth.wilted
        : GardenHealth.healthy;
    final nextGarden = state.gardenState.copyWith(health: nextHealth);
    await ref.read(localStoreProvider).saveGardenState(nextGarden);
    state = state.copyWith(gardenState: nextGarden);
  }
}
