import '../../../core/domain/models/reflection.dart';

enum JournalVisibilityFilter {
  all('Semua'),
  privateOnly('Privat'),
  wallOfEmpathy('Wall');

  const JournalVisibilityFilter(this.label);
  final String label;
}

class JournalState {
  const JournalState({
    required this.reflections,
    this.visibilityFilter = JournalVisibilityFilter.all,
    this.topicFilter = 'Semua',
    this.isLoading = false,
    this.errorMessage,
  });

  final List<Reflection> reflections;
  final JournalVisibilityFilter visibilityFilter;
  final String topicFilter;
  final bool isLoading;
  final String? errorMessage;

  static const List<String> topicOptions = [
    'Semua',
    'Kuliah',
    'Overthinking',
    'Lelah',
    'Harapan',
  ];

  bool get hasActiveFilter =>
      visibilityFilter != JournalVisibilityFilter.all || topicFilter != 'Semua';

  List<Reflection> get filteredReflections {
    return reflections.where((r) {
      if (visibilityFilter == JournalVisibilityFilter.privateOnly &&
          r.visibility != ReflectionVisibility.privateOnly) {
        return false;
      }
      if (visibilityFilter == JournalVisibilityFilter.wallOfEmpathy &&
          r.visibility != ReflectionVisibility.wallOfEmpathy) {
        return false;
      }
      if (topicFilter != 'Semua' &&
          r.topic.toLowerCase() != topicFilter.toLowerCase()) {
        return false;
      }
      return true;
    }).toList();
  }

  /// Ringkasan non-klinis jumlah catatan per topik untuk kartu Gentle Insight.
  Map<String, int> get topicSummary {
    final counts = <String, int>{};
    for (final r in reflections) {
      counts[r.topic] = (counts[r.topic] ?? 0) + 1;
    }
    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map<String, int>.fromEntries(entries.take(3));
  }

  JournalState copyWith({
    List<Reflection>? reflections,
    JournalVisibilityFilter? visibilityFilter,
    String? topicFilter,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return JournalState(
      reflections: reflections ?? this.reflections,
      visibilityFilter: visibilityFilter ?? this.visibilityFilter,
      topicFilter: topicFilter ?? this.topicFilter,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
