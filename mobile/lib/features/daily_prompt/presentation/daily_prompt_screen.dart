import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/models/reflection.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/auto_draft_badge.dart';
import '../../../core/widgets/gentle_snackbar.dart';
import '../../../core/widgets/icon_button_48.dart';
import '../../../core/widgets/stillness_button.dart';
import '../../crisis_support/presentation/crisis_bottom_sheet.dart';
import '../../onboarding/presentation/onboarding_controller.dart';
import '../domain/daily_prompt_state.dart';
import 'daily_prompt_controller.dart';
import 'widgets/option_card.dart';

/// Layar Daily Prompt Calm Blue lengkap dengan:
/// - Progress bar pertanyaan harian
/// - 4 kartu jawaban A/B/C/D (56dp) + input teks singkat <= 400 karakter
/// - Auto-draft pada debounce & Android lifecycle `onPause()` / `inactive`
/// - Toggle "Bagikan anonim ke Wall of Empathy"
/// - Sticky 48dp keyboard-safe toolbar saat soft keyboard terbuka
/// - Filter moderasi (PII/profanity) & dukungan Crisis Support non-blocking
class DailyPromptScreen extends ConsumerStatefulWidget {
  const DailyPromptScreen({
    super.key,
    required this.onNavigateToTab,
  });

  final ValueChanged<int> onNavigateToTab;

  @override
  ConsumerState<DailyPromptScreen> createState() => _DailyPromptScreenState();
}

class _DailyPromptScreenState extends ConsumerState<DailyPromptScreen>
    with WidgetsBindingObserver {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final initialNote = ref.read(dailyPromptControllerProvider).note;
    _noteController = TextEditingController(text: initialNote);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _noteController.dispose();
    super.dispose();
  }

  /// Seamlessness Android: simpan draf otomatis saat app masuk background / rotasi.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      ref.read(dailyPromptControllerProvider.notifier).persistDraftNow();
    }
  }

  Future<void> _handleSubmit({bool forcePrivate = false}) async {
    FocusScope.of(context).unfocus();
    final controller = ref.read(dailyPromptControllerProvider.notifier);
    final res = await controller.submit(forcePrivate: forcePrivate);
    if (!mounted) return;

    if (res.triggerCrisisSheet) {
      await showCrisisBottomSheet(
        context,
        empathyLead: res.message,
        onSavePrivateInstead: res.saved
            ? null
            : () {
                Navigator.of(context).pop();
                _handleSubmit(forcePrivate: true);
              },
      );
      if (!res.saved) return;
    }

    if (res.saved && res.message != null) {
      showGentleSnackbar(
        context,
        message: res.message!,
        isOfflineStyle: res.queuedOffline,
        actionLabel: res.queuedOffline ? null : 'Lihat Kebun',
        onAction: res.queuedOffline ? null : () => widget.onNavigateToTab(2),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dailyPromptControllerProvider);
    final controller = ref.read(dailyPromptControllerProvider.notifier);
    final user = ref.watch(onboardingControllerProvider).currentUser;
    final textTheme = Theme.of(context).textTheme;
    final isKeyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        // Predictive Back aman: simpan draf diam-diam tanpa dialog konfirmasi
        controller.persistDraftNow();
      },
      child: Scaffold(
        backgroundColor: AppColors.bgCanvas,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Column(
            children: [
              // Top App Bar (48dp ergonomic targets)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Daily Prompt', style: textTheme.titleLarge),
                          const SizedBox(height: 1),
                          Text(
                            user?.aliasName ?? 'Anonim',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    // Subtle Demo Toggle untuk menguji Offline Queue indicator
                    InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      onTap: () async {
                        final nextOffline = !state.isOfflineMode;
                        controller.toggleOfflineSimulation(nextOffline);
                        if (!nextOffline && state.hasPendingOfflineQueue) {
                          final count =
                              await controller.retrySyncOfflineQueue();
                          if (context.mounted && count > 0) {
                            showGentleSnackbar(
                              context,
                              message: '$count refleksi lokal berhasil disinkronkan.',
                            );
                          }
                        }
                      },
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: state.isOfflineMode
                              ? AppColors.offlineBg
                              : AppColors.bgSurface,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Text(
                          state.isOfflineMode ? 'Offline' : 'Online',
                          style: textTheme.bodySmall?.copyWith(
                            color: state.isOfflineMode
                                ? AppColors.offlineText
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton48(
                      icon: Icons.medical_information_outlined,
                      tooltip: 'Bantuan Krisis (Offline-Ready)',
                      backgroundColor: AppColors.reportBg,
                      iconColor: AppColors.reportText,
                      showBorder: false,
                      onPressed: () {
                        controller.persistDraftNow();
                        showCrisisBottomSheet(context);
                      },
                    ),
                  ],
                ),
              ),

              // Main Scrollable Area
              Expanded(
                child: state.isCompletedToday
                    ? _CompletedView(
                        state: state,
                        onOpenWall: () => widget.onNavigateToTab(1),
                        onOpenGarden: () => widget.onNavigateToTab(2),
                        onWriteAnother: () {
                          _noteController.clear();
                          controller.startNewAdditionalReflection();
                        },
                        onRetrySync: () async {
                          if (state.isOfflineMode) {
                            showGentleSnackbar(
                              context,
                              message:
                                  'Masih offline. Ketuk chip "Offline" di atas untuk simulasi online.',
                              isOfflineStyle: true,
                            );
                            return;
                          }
                          final synced =
                              await controller.retrySyncOfflineQueue();
                          if (context.mounted && synced > 0) {
                            showGentleSnackbar(
                              context,
                              message: 'Refleksi lokal berhasil disinkronkan.',
                            );
                          }
                        },
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Offline Queue / Auto-Draft Continuity Indicator
                            if (state.isOfflineMode) ...[
                              const AutoDraftBadge(
                                status: AutoDraftStatus.offlineQueued,
                                message:
                                    'Tersimpan lokal, akan disinkronkan saat online',
                              ),
                              const SizedBox(height: 12),
                            ] else if (state.draftSavedAt != null) ...[
                              const AutoDraftBadge(
                                status: AutoDraftStatus.autoSaved,
                                message: 'Draf tersimpan otomatis di perangkat',
                              ),
                              const SizedBox(height: 12),
                            ],

                            // Progress Card (Compacts smoothly when keyboard is open)
                            AnimatedCrossFade(
                              duration: const Duration(milliseconds: 240),
                              crossFadeState: isKeyboardOpen
                                  ? CrossFadeState.showSecond
                                  : CrossFadeState.showFirst,
                              firstChild: _ProgressHeaderCard(
                                progress: state.canSubmit ? 0.85 : 0.55,
                              ),
                              secondChild: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.bgSurfaceSky,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                ),
                                child: Text(
                                  state.prompt.question,
                                  style: textTheme.labelLarge?.copyWith(
                                    color: AppColors.ctaPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            if (!isKeyboardOpen) ...[
                              Text(
                                state.prompt.question,
                                style: textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                state.prompt.subtitle,
                                style: textTheme.bodySmall,
                              ),
                              const SizedBox(height: 14),

                              // 4 OptionCards A/B/C/D (56dp each)
                              ...state.prompt.options.map(
                                (opt) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: OptionCard(
                                    option: opt,
                                    isSelected:
                                        state.selectedOptionCode == opt.code,
                                    onTap: () =>
                                        controller.selectOption(opt.code),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                            ],

                            // Optional Short Micro-Journal Input (<= 400 chars)
                            Text(
                              'Catatan singkat (opsional)',
                              style: textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _noteController,
                              maxLines: isKeyboardOpen ? 4 : 3,
                              maxLength: DailyPromptState.maxNoteChars,
                              onChanged: controller.updateNote,
                              textInputAction: TextInputAction.newline,
                              decoration: InputDecoration(
                                hintText:
                                    'Tulis 1–3 kalimat singkat untuk dirimu hari ini...',
                                counterText: '',
                                helperText:
                                    '${state.note.length} / ${DailyPromptState.maxNoteChars} · tersimpan otomatis',
                                helperStyle: textTheme.bodySmall?.copyWith(
                                  color: state.note.length >= 380
                                      ? AppColors.offlineText
                                      : AppColors.textMuted,
                                ),
                              ),
                            ),

                            // Gentle Validation / Moderation Notice (NO bright red)
                            if (state.inlineError != null) ...[
                              const SizedBox(height: 10),
                              AutoDraftBadge(
                                status: AutoDraftStatus.offlineQueued,
                                message: state.inlineError!,
                              ),
                            ],

                            if (state.moderationAlert != null &&
                                !state.moderationAlert!.triggersCrisisSupport) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.offlineBg,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.moderationAlert!.friendlyMessage ??
                                          '',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppColors.offlineText,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    StillnessButton(
                                      label: 'Simpan di Jurnal Privat saja',
                                      variant: StillnessButtonVariant.skyTonal,
                                      onPressed: () =>
                                          _handleSubmit(forcePrivate: true),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            if (!isKeyboardOpen) ...[
                              const SizedBox(height: 12),
                              // Toggle "Bagikan anonim ke Wall of Empathy"
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.bgSurface,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.md),
                                  border:
                                      Border.all(color: AppColors.borderSubtle),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Bagikan anonim ke Wall of Empathy',
                                            style: textTheme.labelLarge,
                                          ),
                                          if (state.shareToWall)
                                            Text(
                                              'Hindari nama asli atau kontak pribadi.',
                                              style: textTheme.bodySmall,
                                            ),
                                        ],
                                      ),
                                    ),
                                    Switch(
                                      value: state.shareToWall,
                                      onChanged: controller.setShareToWall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
              ),

              // Bottom CTA: Adaptive Sticky Toolbar when Keyboard Open vs Full 52dp CTA
              if (!state.isCompletedToday)
                isKeyboardOpen
                    ? _StickyKeyboardBar(
                        shareToWall: state.shareToWall,
                        canSubmit: state.canSubmit,
                        isSubmitting: state.isSubmitting,
                        onToggleVisibility: () =>
                            controller.setShareToWall(!state.shareToWall),
                        onSubmit: _handleSubmit,
                      )
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
                        child: StillnessButton(
                          label: state.isOfflineMode
                              ? 'Simpan ke antrean offline'
                              : 'Simpan refleksi',
                          variant: state.isOfflineMode
                              ? StillnessButtonVariant.offlineSoft
                              : StillnessButtonVariant.primary,
                          isLoading: state.isSubmitting,
                          onPressed: state.canSubmit ? _handleSubmit : null,
                        ),
                      ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressHeaderCard extends StatelessWidget {
  const _ProgressHeaderCard({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppTheme.coolCardShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.bgSurfaceMist,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.help_outline_rounded,
                  size: 18,
                  color: AppColors.accentSlateMid,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pertanyaan hari ini',
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text('Question 1 of 1', style: textTheme.bodySmall),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.bgSurfaceMist,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.accentSkySoft,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sticky 64dp Toolbar tepat di atas soft keyboard agar tombol Simpan & Privasi
/// tidak pernah tertutup (touch target >= 48dp).
class _StickyKeyboardBar extends StatelessWidget {
  const _StickyKeyboardBar({
    required this.shareToWall,
    required this.canSubmit,
    required this.isSubmitting,
    required this.onToggleVisibility,
    required this.onSubmit,
  });

  final bool shareToWall;
  final bool canSubmit;
  final bool isSubmitting;
  final VoidCallback onToggleVisibility;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.bgSurface,
        border: Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            height: AppSpacing.touchMin,
            child: Material(
              color: shareToWall
                  ? AppColors.accentSkyTint
                  : AppColors.bgSurfaceMist,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                side: const BorderSide(color: AppColors.borderSubtle),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                onTap: onToggleVisibility,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      Icon(
                        shareToWall
                            ? Icons.public_rounded
                            : Icons.lock_outline_rounded,
                        size: 16,
                        color: AppColors.ctaPrimary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        shareToWall ? 'Wall Anonim' : 'Privat',
                        style: textTheme.labelLarge,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 136,
            height: AppSpacing.touchMin,
            child: StillnessButton(
              label: 'Simpan',
              isLoading: isSubmitting,
              onPressed: canSubmit ? onSubmit : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompletedView extends StatelessWidget {
  const _CompletedView({
    required this.state,
    required this.onOpenWall,
    required this.onOpenGarden,
    required this.onWriteAnother,
    required this.onRetrySync,
  });

  final DailyPromptState state;
  final VoidCallback onOpenWall;
  final VoidCallback onOpenGarden;
  final VoidCallback onWriteAnother;
  final VoidCallback onRetrySync;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final today = state.todayReflection!;
    final isQueued = today.syncStatus == ReflectionSyncStatus.pendingOffline;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isQueued) ...[
            AutoDraftBadge(
              status: AutoDraftStatus.inlineRetry,
              message: 'Tersimpan lokal, akan disinkronkan saat online',
              onRetry: onRetrySync,
            ),
            const SizedBox(height: 12),
          ],

          // 100% Completed Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.borderSubtle),
              boxShadow: AppTheme.coolCardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Refleksi hari ini selesai',
                      style: textTheme.titleMedium,
                    ),
                    Text(
                      '100%',
                      style: textTheme.labelLarge?.copyWith(
                        color: AppColors.accentSky,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: const LinearProgressIndicator(
                    value: 1.0,
                    minHeight: 6,
                    backgroundColor: AppColors.bgSurfaceMist,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.accentSky,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '"${today.displaySummary}"',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  today.visibility == ReflectionVisibility.wallOfEmpathy
                      ? 'Dibagikan anonim ke Wall of Empathy'
                      : 'Tersimpan di Jurnal Privat',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Garden Growth Confirmation Card
          InkWell(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            onTap: onOpenGarden,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.bgSurfaceSky,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: AppColors.bgSurface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.spa_outlined,
                      size: 30,
                      color: AppColors.ctaPrimary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${state.gardenState.stageName} bertumbuh!',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${state.gardenState.totalActiveDays} hari aktif · ${state.gardenState.consistencyPercent}% konsistensi minggu ini.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.accentSlateMid,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          StillnessButton(
            label: 'Kunjungi Wall of Empathy',
            onPressed: onOpenWall,
          ),
          const SizedBox(height: 10),
          StillnessButton(
            label: 'Tulis catatan tambahan',
            variant: StillnessButtonVariant.skyTonal,
            onPressed: onWriteAnother,
          ),
        ],
      ),
    );
  }
}
