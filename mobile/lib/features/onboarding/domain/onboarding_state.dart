import '../../../core/domain/models/anon_user.dart';

class OnboardingState {
  const OnboardingState({
    required this.aliasName,
    required this.avatarIndex,
    required this.selectedTopics,
    required this.contentWarningEnabled,
    this.isSubmitting = false,
    this.currentUser,
  });

  final String aliasName;
  final int avatarIndex;
  final Set<String> selectedTopics;
  final bool contentWarningEnabled;
  final bool isSubmitting;
  final AnonUser? currentUser;

  bool get isOnboarded => currentUser != null;

  OnboardingState copyWith({
    String? aliasName,
    int? avatarIndex,
    Set<String>? selectedTopics,
    bool? contentWarningEnabled,
    bool? isSubmitting,
    AnonUser? currentUser,
  }) {
    return OnboardingState(
      aliasName: aliasName ?? this.aliasName,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      selectedTopics: selectedTopics ?? this.selectedTopics,
      contentWarningEnabled:
          contentWarningEnabled ?? this.contentWarningEnabled,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      currentUser: currentUser ?? this.currentUser,
    );
  }
}
