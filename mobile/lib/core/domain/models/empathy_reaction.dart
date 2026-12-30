/// 3 reaksi empati terarah di Wall of Empathy (tanpa komentar teks bebas).
enum EmpathyReactionType {
  relate('Aku juga ngerasain'),
  cheer('Semangat ya'),
  hug('Peluk virtual');

  const EmpathyReactionType(this.label);
  final String label;
}

class EmpathyReaction {
  const EmpathyReaction({
    required this.reflectionId,
    required this.type,
    required this.count,
    required this.isSelectedByMe,
  });

  final String reflectionId;
  final EmpathyReactionType type;
  final int count;
  final bool isSelectedByMe;

  EmpathyReaction toggle() => EmpathyReaction(
        reflectionId: reflectionId,
        type: type,
        count: isSelectedByMe ? (count > 0 ? count - 1 : 0) : count + 1,
        isSelectedByMe: !isSelectedByMe,
      );
}
