import '../../../core/domain/models/garden_state.dart';
import '../../../core/domain/models/prompt.dart';
import '../../../core/domain/models/reflection.dart';
import '../../../core/moderation/content_guard.dart';

class DailyPromptState {
  const DailyPromptState({
    required this.prompt,
    required this.clientRequestId,
    required this.gardenState,
    this.selectedOptionCode,
    this.note = '',
    this.shareToWall = false,
    this.isSubmitting = false,
    this.isOfflineMode = false,
    this.hasPendingOfflineQueue = false,
    this.draftSavedAt,
    this.todayReflection,
    this.moderationAlert,
    this.inlineError,
  });

  final Prompt prompt;
  final String clientRequestId;
  final GardenState gardenState;
  final String? selectedOptionCode;
  final String note;
  final bool shareToWall;
  final bool isSubmitting;
  final bool isOfflineMode;
  final bool hasPendingOfflineQueue;
  final DateTime? draftSavedAt;
  final Reflection? todayReflection;
  final ModerationResult? moderationAlert;
  final String? inlineError;

  static const int maxNoteChars = 400;

  bool get isCompletedToday => todayReflection != null;

  bool get canSubmit =>
      (selectedOptionCode != null || note.trim().isNotEmpty) && !isSubmitting;

  String? get selectedOptionLabel {
    if (selectedOptionCode == null) return null;
    for (final opt in prompt.options) {
      if (opt.code == selectedOptionCode) return opt.label;
    }
    return null;
  }

  DailyPromptState copyWith({
    String? clientRequestId,
    GardenState? gardenState,
    String? selectedOptionCode,
    bool clearSelectedOption = false,
    String? note,
    bool? shareToWall,
    bool? isSubmitting,
    bool? isOfflineMode,
    bool? hasPendingOfflineQueue,
    DateTime? draftSavedAt,
    bool clearDraftSavedAt = false,
    Reflection? todayReflection,
    bool clearTodayReflection = false,
    ModerationResult? moderationAlert,
    bool clearModerationAlert = false,
    String? inlineError,
    bool clearInlineError = false,
  }) {
    return DailyPromptState(
      prompt: prompt,
      clientRequestId: clientRequestId ?? this.clientRequestId,
      gardenState: gardenState ?? this.gardenState,
      selectedOptionCode: clearSelectedOption
          ? null
          : (selectedOptionCode ?? this.selectedOptionCode),
      note: note ?? this.note,
      shareToWall: shareToWall ?? this.shareToWall,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isOfflineMode: isOfflineMode ?? this.isOfflineMode,
      hasPendingOfflineQueue:
          hasPendingOfflineQueue ?? this.hasPendingOfflineQueue,
      draftSavedAt:
          clearDraftSavedAt ? null : (draftSavedAt ?? this.draftSavedAt),
      todayReflection: clearTodayReflection
          ? null
          : (todayReflection ?? this.todayReflection),
      moderationAlert: clearModerationAlert
          ? null
          : (moderationAlert ?? this.moderationAlert),
      inlineError:
          clearInlineError ? null : (inlineError ?? this.inlineError),
    );
  }
}
