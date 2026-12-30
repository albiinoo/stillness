import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stillness/core/storage/local_store.dart';
import 'package:stillness/features/daily_prompt/data/daily_prompt_repository.dart';
import 'package:stillness/features/daily_prompt/data/daily_prompts_bank.dart';

void main() {
  group('Rotasi 30 Daily Prompts', () {
    test('bank berisi tepat 30 prompt dengan 4 opsi A/B/C/D per prompt', () {
      expect(kDailyPrompts30.length, 30);
      for (var i = 0; i < kDailyPrompts30.length; i++) {
        final item = kDailyPrompts30[i];
        expect(item.dayIndex, i);
        expect(item.options.length, 4);
        expect(
          item.options.map((o) => o.code).toList(),
          ['A', 'B', 'C', 'D'],
        );
      }
    });

    test('30 hari berurutan menghasilkan 30 prompt unik dan berputar di hari ke-31', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = DailyPromptRepository(LocalStore(prefs));

      final seenIds = <String>{};
      for (var day = 1; day <= 30; day++) {
        final prompt = repo.getTodayPrompt(now: DateTime(2026, 5, day));
        seenIds.add(prompt.id);
      }

      expect(seenIds.length, 30);

      final day1 = repo.getTodayPrompt(now: DateTime(2026, 5, 1));
      final day31 = repo.getTodayPrompt(now: DateTime(2026, 5, 31));
      expect(day31.id, day1.id);
      expect(day31.question, day1.question);
    });
  });
}
