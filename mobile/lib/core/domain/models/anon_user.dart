/// Identitas pengguna anonim (Zero-PII: tanpa nama asli, email, no HP, atau lokasi).
class AnonUser {
  const AnonUser({
    required this.id,
    required this.aliasName,
    required this.avatarIndex,
    required this.favoriteTopics,
    required this.contentWarningEnabled,
    required this.acceptedDisclaimerAt,
  });

  final String id;
  final String aliasName;
  final int avatarIndex;
  final List<String> favoriteTopics;
  final bool contentWarningEnabled;
  final DateTime acceptedDisclaimerAt;

  AnonUser copyWith({
    String? aliasName,
    int? avatarIndex,
    List<String>? favoriteTopics,
    bool? contentWarningEnabled,
  }) {
    return AnonUser(
      id: id,
      aliasName: aliasName ?? this.aliasName,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      favoriteTopics: favoriteTopics ?? this.favoriteTopics,
      contentWarningEnabled:
          contentWarningEnabled ?? this.contentWarningEnabled,
      acceptedDisclaimerAt: acceptedDisclaimerAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'aliasName': aliasName,
        'avatarIndex': avatarIndex,
        'favoriteTopics': favoriteTopics,
        'contentWarningEnabled': contentWarningEnabled,
        'acceptedDisclaimerAt': acceptedDisclaimerAt.toIso8601String(),
      };

  factory AnonUser.fromJson(Map<String, dynamic> json) => AnonUser(
        id: json['id'] as String,
        aliasName: json['aliasName'] as String,
        avatarIndex: (json['avatarIndex'] as num?)?.toInt() ?? 0,
        favoriteTopics: List<String>.from(json['favoriteTopics'] as List? ?? []),
        contentWarningEnabled: json['contentWarningEnabled'] as bool? ?? true,
        acceptedDisclaimerAt:
            DateTime.parse(json['acceptedDisclaimerAt'] as String),
      );
}
