import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_store.dart';
import '../data/onboarding_repository.dart';
import '../domain/onboarding_state.dart';

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
  OnboardingController.new,
);

class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() {
    final repo = ref.watch(onboardingRepositoryProvider);
    final saved = repo.getSavedUser();
    if (saved != null) {
      return OnboardingState(
        aliasName: saved.aliasName,
        avatarIndex: saved.avatarIndex,
        selectedTopics: saved.favoriteTopics.toSet(),
        contentWarningEnabled: saved.contentWarningEnabled,
        currentUser: saved,
      );
    }
    return OnboardingState(
      aliasName: repo.generateAlias(),
      avatarIndex: 0,
      selectedTopics: const {'Kuliah', 'Overthinking'},
      contentWarningEnabled: true,
    );
  }

  Future<void> randomizeAlias() async {
    final repo = ref.read(onboardingRepositoryProvider);
    final nextAlias = repo.generateAlias();
    final updatedUser = state.currentUser?.copyWith(aliasName: nextAlias);
    state = state.copyWith(aliasName: nextAlias, currentUser: updatedUser);
    if (updatedUser != null) {
      await ref.read(localStoreProvider).saveAnonUser(updatedUser);
    }
  }

  void selectAvatar(int index) {
    state = state.copyWith(avatarIndex: index);
  }

  void toggleTopic(String topic) {
    final next = Set<String>.from(state.selectedTopics);
    if (next.contains(topic)) {
      next.remove(topic);
    } else {
      next.add(topic);
    }
    state = state.copyWith(selectedTopics: next);
  }

  Future<void> setContentWarning(bool enabled) async {
    final updatedUser =
        state.currentUser?.copyWith(contentWarningEnabled: enabled);
    state = state.copyWith(
      contentWarningEnabled: enabled,
      currentUser: updatedUser,
    );
    if (updatedUser != null) {
      await ref.read(localStoreProvider).saveAnonUser(updatedUser);
    }
  }

  Future<void> completeOnboarding() async {
    if (state.isSubmitting) return;
    state = state.copyWith(isSubmitting: true);
    final repo = ref.read(onboardingRepositoryProvider);
    final user = await repo.createAndSaveAnonUser(
      aliasName: state.aliasName,
      avatarIndex: state.avatarIndex,
      favoriteTopics: state.selectedTopics.toList(),
      contentWarningEnabled: state.contentWarningEnabled,
    );
    state = state.copyWith(isSubmitting: false, currentUser: user);
  }
}
