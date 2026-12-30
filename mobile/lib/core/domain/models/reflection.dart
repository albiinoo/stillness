enum ReflectionVisibility { privateOnly, wallOfEmpathy }

enum ReflectionSyncStatus { synced, pendingOffline }

class Reflection {
  const Reflection({
    required this.id,
    required this.clientRequestId,
    required this.promptId,
    required this.promptQuestion,
    required this.topic,
    required this.authorAlias,
    required this.selectedOptionCode,
    required this.selectedOptionLabel,
    required this.note,
    required this.visibility,
    required this.syncStatus,
    required this.createdAt,
  });

  final String id;
  final String clientRequestId;
  final String promptId;
  final String promptQuestion;
  final String topic;
  final String authorAlias;
  final String? selectedOptionCode;
  final String? selectedOptionLabel;
  final String note;
  final ReflectionVisibility visibility;
  final ReflectionSyncStatus syncStatus;
  final DateTime createdAt;

  String get displaySummary {
    if (note.trim().isNotEmpty) return note.trim();
    return selectedOptionLabel ?? '';
  }

  Reflection copyWith({
    ReflectionVisibility? visibility,
    ReflectionSyncStatus? syncStatus,
  }) {
    return Reflection(
      id: id,
      clientRequestId: clientRequestId,
      promptId: promptId,
      promptQuestion: promptQuestion,
      topic: topic,
      authorAlias: authorAlias,
      selectedOptionCode: selectedOptionCode,
      selectedOptionLabel: selectedOptionLabel,
      note: note,
      visibility: visibility ?? this.visibility,
      syncStatus: syncStatus ?? this.syncStatus,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'clientRequestId': clientRequestId,
        'promptId': promptId,
        'promptQuestion': promptQuestion,
        'topic': topic,
        'authorAlias': authorAlias,
        'selectedOptionCode': selectedOptionCode,
        'selectedOptionLabel': selectedOptionLabel,
        'note': note,
        'visibility': visibility.name,
        'syncStatus': syncStatus.name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Reflection.fromJson(Map<String, dynamic> json) => Reflection(
        id: json['id'] as String,
        clientRequestId: json['clientRequestId'] as String,
        promptId: json['promptId'] as String,
        promptQuestion: json['promptQuestion'] as String,
        topic: json['topic'] as String,
        authorAlias: json['authorAlias'] as String,
        selectedOptionCode: json['selectedOptionCode'] as String?,
        selectedOptionLabel: json['selectedOptionLabel'] as String?,
        note: json['note'] as String? ?? '',
        visibility: ReflectionVisibility.values.byName(
          json['visibility'] as String? ?? ReflectionVisibility.privateOnly.name,
        ),
        syncStatus: ReflectionSyncStatus.values.byName(
          json['syncStatus'] as String? ?? ReflectionSyncStatus.synced.name,
        ),
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

/// Draf otomatis yang disimpan pada setiap perubahan & lifecycle onPause().
class ReflectionDraft {
  const ReflectionDraft({
    required this.dateKey,
    required this.clientRequestId,
    required this.selectedOptionCode,
    required this.note,
    required this.shareToWall,
    required this.updatedAt,
  });

  final String dateKey;
  final String clientRequestId;
  final String? selectedOptionCode;
  final String note;
  final bool shareToWall;
  final DateTime updatedAt;

  bool get hasContent =>
      (selectedOptionCode != null && selectedOptionCode!.isNotEmpty) ||
      note.trim().isNotEmpty;

  Map<String, dynamic> toJson() => {
        'dateKey': dateKey,
        'clientRequestId': clientRequestId,
        'selectedOptionCode': selectedOptionCode,
        'note': note,
        'shareToWall': shareToWall,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ReflectionDraft.fromJson(Map<String, dynamic> json) =>
      ReflectionDraft(
        dateKey: json['dateKey'] as String,
        clientRequestId: json['clientRequestId'] as String,
        selectedOptionCode: json['selectedOptionCode'] as String?,
        note: json['note'] as String? ?? '',
        shareToWall: json['shareToWall'] as bool? ?? false,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
