/// Opsi jawaban singkat A/B/C/D pada Daily Prompt untuk menghilangkan blank page anxiety.
class PromptOption {
  const PromptOption({
    required this.code,
    required this.label,
  });

  final String code; // A, B, C, D
  final String label;
}

class Prompt {
  const Prompt({
    required this.id,
    required this.dateKey,
    required this.topic,
    required this.question,
    required this.subtitle,
    required this.options,
  });

  final String id;
  final String dateKey; // YYYY-MM-DD
  final String topic; // Kuliah, Overthinking, Lelah, Harapan
  final String question;
  final String subtitle;
  final List<PromptOption> options;
}
