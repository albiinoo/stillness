import '../../../core/domain/models/empathy_reaction.dart';

enum ReportReason {
  hateOrProfanity('Bahasa kasar atau tidak sopan'),
  piiOrSpam('Mengandung info pribadi (kontak/akun) atau spam'),
  triggeringOrHarmful('Konten memicu atau membahayakan diri'),
  other('Alasan lainnya');

  const ReportReason(this.label);
  final String label;
}

class WallPost {
  const WallPost({
    required this.id,
    required this.topic,
    required this.authorAlias,
    required this.relativeTime,
    required this.content,
    required this.reactions,
    this.reportCount = 0,
    this.isMine = false,
  });

  final String id;
  final String topic;
  final String authorAlias;
  final String relativeTime;
  final String content;
  final Map<EmpathyReactionType, EmpathyReaction> reactions;
  final int reportCount;
  final bool isMine;

  WallPost copyWith({
    Map<EmpathyReactionType, EmpathyReaction>? reactions,
    int? reportCount,
  }) {
    return WallPost(
      id: id,
      topic: topic,
      authorAlias: authorAlias,
      relativeTime: relativeTime,
      content: content,
      reactions: reactions ?? this.reactions,
      reportCount: reportCount ?? this.reportCount,
      isMine: isMine,
    );
  }
}
