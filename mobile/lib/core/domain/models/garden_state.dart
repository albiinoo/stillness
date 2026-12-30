enum GardenHealth { healthy, wilted }

/// State Mindfulness Garden dengan mekanik Gentle Streak:
/// absen >= 2 hari hanya membuat tanaman layu, TIDAK pernah mereset totalActiveDays ke 0.
class GardenState {
  const GardenState({
    required this.totalActiveDays,
    required this.health,
    required this.lastReflectionDateKey,
    required this.weeklyBars,
    required this.checkInDays,
  });

  final int totalActiveDays;
  final GardenHealth health;
  final String? lastReflectionDateKey; // YYYY-MM-DD
  final List<double> weeklyBars; // 7 values (0.0 .. 1.0) Mon..Sun
  final List<bool> checkInDays; // 7 values Sun..Sat

  int get level {
    if (totalActiveDays >= 14) return 4;
    if (totalActiveDays >= 7) return 3;
    if (totalActiveDays >= 3) return 2;
    return 1;
  }

  String get stageName => switch (level) {
        1 => 'Benih Tenang',
        2 => 'Tunas Muda',
        3 => 'Tunas Harapan',
        _ => 'Mekar Teduh',
      };

  int get consistencyPercent {
    if (checkInDays.isEmpty) return 0;
    final completed = checkInDays.where((e) => e).length;
    return ((completed / checkInDays.length) * 100).round();
  }

  factory GardenState.initial() => const GardenState(
        totalActiveDays: 5,
        health: GardenHealth.healthy,
        lastReflectionDateKey: null,
        weeklyBars: [0.66, 0.75, 0.56, 0.81, 0.59, 0.53, 0.78],
        checkInDays: [true, true, true, true, true, true, false],
      );

  /// Evaluasi lazy gentle streak: absen >= 2 hari -> wilted (tanpa reset progres).
  GardenState evaluateForDate(DateTime today) {
    if (lastReflectionDateKey == null || totalActiveDays == 0) return this;
    final last = DateTime.tryParse(lastReflectionDateKey!);
    if (last == null) return this;
    final todayDate = DateTime(today.year, today.month, today.day);
    final lastDate = DateTime(last.year, last.month, last.day);
    final diffDays = todayDate.difference(lastDate).inDays;
    if (diffDays >= 2 && health == GardenHealth.healthy) {
      return copyWith(health: GardenHealth.wilted);
    }
    return this;
  }

  /// Catat refleksi harian: +1 hari (maks 1x per tanggal) & pulihkan jika layu.
  GardenState recordReflection(String todayDateKey) {
    final alreadyReflectedToday = lastReflectionDateKey == todayDateKey;
    final updatedCheckIns = List<bool>.from(checkInDays);
    if (updatedCheckIns.isNotEmpty) {
      updatedCheckIns[updatedCheckIns.length - 1] = true;
    }
    return GardenState(
      totalActiveDays:
          alreadyReflectedToday ? totalActiveDays : totalActiveDays + 1,
      health: GardenHealth.healthy,
      lastReflectionDateKey: todayDateKey,
      weeklyBars: weeklyBars,
      checkInDays: updatedCheckIns,
    );
  }

  GardenState copyWith({
    int? totalActiveDays,
    GardenHealth? health,
    String? lastReflectionDateKey,
    List<double>? weeklyBars,
    List<bool>? checkInDays,
  }) {
    return GardenState(
      totalActiveDays: totalActiveDays ?? this.totalActiveDays,
      health: health ?? this.health,
      lastReflectionDateKey:
          lastReflectionDateKey ?? this.lastReflectionDateKey,
      weeklyBars: weeklyBars ?? this.weeklyBars,
      checkInDays: checkInDays ?? this.checkInDays,
    );
  }

  Map<String, dynamic> toJson() => {
        'totalActiveDays': totalActiveDays,
        'health': health.name,
        'lastReflectionDateKey': lastReflectionDateKey,
        'weeklyBars': weeklyBars,
        'checkInDays': checkInDays,
      };

  factory GardenState.fromJson(Map<String, dynamic> json) => GardenState(
        totalActiveDays: (json['totalActiveDays'] as num?)?.toInt() ?? 0,
        health: GardenHealth.values.byName(
          json['health'] as String? ?? GardenHealth.healthy.name,
        ),
        lastReflectionDateKey: json['lastReflectionDateKey'] as String?,
        weeklyBars: (json['weeklyBars'] as List?)
                ?.map((e) => (e as num).toDouble())
                .toList() ??
            const [0.66, 0.75, 0.56, 0.81, 0.59, 0.53, 0.78],
        checkInDays: (json['checkInDays'] as List?)
                ?.map((e) => e as bool)
                .toList() ??
            const [true, true, true, true, true, true, false],
      );
}
