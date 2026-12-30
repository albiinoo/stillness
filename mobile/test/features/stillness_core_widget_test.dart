import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stillness/core/storage/local_store.dart';
import 'package:stillness/features/crisis_support/presentation/crisis_bottom_sheet.dart';
import 'package:stillness/features/daily_prompt/data/daily_prompt_repository.dart';
import 'package:stillness/features/daily_prompt/presentation/daily_prompt_screen.dart';
import 'package:stillness/features/onboarding/presentation/onboarding_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Stillness Core Widget Tests', () {
    testWidgets('Onboarding menampilkan identitas anonim, topik, dan CTA 52dp',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var finished = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: OnboardingScreen(onFinished: () => finished = true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Selamat datang di Stillness'), findsOneWidget);
      expect(find.text('Kuliah'), findsOneWidget);
      expect(find.text('Content Warning & Filter Aman'), findsOneWidget);

      await tester.tap(find.text('Mulai refleksi'));
      await tester.pumpAndSettle();

      expect(finished, isTrue);
    });

    testWidgets('Daily Prompt memungkinkan pilih opsi A dan simpan refleksi',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: MaterialApp(
            home: DailyPromptScreen(onNavigateToTab: (_) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final todayPrompt = DailyPromptRepository(LocalStore(prefs)).getTodayPrompt();

      expect(find.text(todayPrompt.question), findsAtLeastNWidgets(1));

      // Pilih Opsi A dari prompt hari ini (rotasi 30 hari)
      await tester.tap(find.text(todayPrompt.options.first.label));
      await tester.pumpAndSettle();

      // Pastikan tombol simpan terlihat lalu tap
      final saveBtn = find.text('Simpan refleksi');
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.text('Refleksi hari ini selesai'), findsOneWidget);
    });

    testWidgets('CrisisBottomSheet tampil offline-ready dengan grounding 5-4-3-2-1',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: CrisisBottomSheet()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bantuan Krisis (Offline-Ready)'), findsOneWidget);
      expect(find.text('Disclaimer Non-Medis'), findsOneWidget);
      expect(find.text('Layanan Darurat Nasional 112 / 119'), findsOneWidget);

      // Expand panduan Grounding
      await tester.tap(find.text('Grounding 5-4-3-2-1 (1 Menit)'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('5 hal yang bisa kamu lihat'),
        findsOneWidget,
      );
    });
  });
}
