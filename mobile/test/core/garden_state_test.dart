import 'package:flutter_test/flutter_test.dart';
import 'package:stillness/core/domain/models/garden_state.dart';

void main() {
  group('GardenState — Gentle Streak (Tanpa Reset Menghukum)', () {
    test('refleksi harian menambah +1 hari maks 1x per tanggal', () {
      const base = GardenState(
        totalActiveDays: 6,
        health: GardenHealth.healthy,
        lastReflectionDateKey: '2026-12-29',
        weeklyBars: [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5],
        checkInDays: [true, true, true, true, true, false, false],
      );

      final afterFirst = base.recordReflection('2026-12-30');
      expect(afterFirst.totalActiveDays, 7);
      expect(afterFirst.level, 3);
      expect(afterFirst.stageName, 'Tunas Harapan');

      // Refleksi kedua di hari yang sama tidak menggandakan totalActiveDays
      final afterSecondSameDay = afterFirst.recordReflection('2026-12-30');
      expect(afterSecondSameDay.totalActiveDays, 7);
    });

    test('absen 1 hari tetap menjaga kondisi healthy', () {
      const base = GardenState(
        totalActiveDays: 5,
        health: GardenHealth.healthy,
        lastReflectionDateKey: '2026-12-29',
        weeklyBars: [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5],
        checkInDays: [true, true, true, true, true, false, false],
      );

      final evaluated = base.evaluateForDate(DateTime(2026, 12, 30));
      expect(evaluated.health, GardenHealth.healthy);
      expect(evaluated.totalActiveDays, 5);
    });

    test('absen >= 2 hari membuat tanaman layu TANPA mereset totalActiveDays',
        () {
      const base = GardenState(
        totalActiveDays: 7,
        health: GardenHealth.healthy,
        lastReflectionDateKey: '2026-12-27',
        weeklyBars: [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5],
        checkInDays: [true, true, true, true, true, true, false],
      );

      final wilted = base.evaluateForDate(DateTime(2026, 12, 30));
      expect(wilted.health, GardenHealth.wilted);
      expect(wilted.totalActiveDays, 7); // Tidak pernah reset ke 0!
      expect(wilted.level, 3);
    });

    test('1 refleksi baru langsung memulihkan tanaman layu kembali healthy',
        () {
      const wilted = GardenState(
        totalActiveDays: 7,
        health: GardenHealth.wilted,
        lastReflectionDateKey: '2026-12-27',
        weeklyBars: [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5],
        checkInDays: [true, true, true, true, true, true, false],
      );

      final recovered = wilted.recordReflection('2026-12-30');
      expect(recovered.health, GardenHealth.healthy);
      expect(recovered.totalActiveDays, 8);
      expect(recovered.level, 3);
    });
  });
}
