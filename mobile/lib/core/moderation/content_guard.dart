enum ModerationOutcome {
  clean,
  crisisDetected,
  piiDetected,
  profanityDetected,
}

class ModerationResult {
  const ModerationResult({
    required this.outcome,
    this.friendlyMessage,
    this.canSavePrivate = true,
  });

  final ModerationOutcome outcome;
  final String? friendlyMessage;
  final bool canSavePrivate;

  bool get isAllowedOnWall => outcome == ModerationOutcome.clean;
  bool get triggersCrisisSupport => outcome == ModerationOutcome.crisisDetected;
}

/// Filter moderasi pra-publikasi (klien) sesuai SRS FR-16 & FR-20.
/// Catatan: validasi serupa WAJIB diulang di sisi backend saat terhubung API.
abstract final class ContentGuard {
  static const List<String> _crisisKeywords = [
    'bunuh diri',
    'akhiri hidup',
    'mengakhiri hidup',
    'ingin mati',
    'pengen mati',
    'mau mati',
    'sakiti diri',
    'menyakiti diri',
    'melukai diri',
    'self harm',
    'self-harm',
    'suicide',
  ];

  static const List<String> _profanityBlocklist = [
    'anjing',
    'bangsat',
    'bajingan',
    'kontol',
    'memek',
    'tolol',
    'goblok',
    'bego',
  ];

  static final RegExp _phoneRegex = RegExp(r'(\+62|62|08)[0-9\-\s]{8,14}');
  static final RegExp _emailRegex = RegExp(r'[\w.+-]+@[\w-]+\.[\w.-]+');
  static final RegExp _urlRegex = RegExp(r'(https?:\/\/|www\.)\S+');
  static final RegExp _handleRegex = RegExp(r'@[a-zA-Z0-9_.]{3,}');

  static ModerationResult evaluate({
    required String text,
    required bool isSharingToWall,
  }) {
    final normalized = text.trim().toLowerCase();
    if (normalized.isEmpty) {
      return const ModerationResult(outcome: ModerationOutcome.clean);
    }

    // 1. Deteksi kata kunci krisis (berlaku untuk Private maupun Wall)
    for (final keyword in _crisisKeywords) {
      if (normalized.contains(keyword)) {
        return const ModerationResult(
          outcome: ModerationOutcome.crisisDetected,
          friendlyMessage:
              'Kami dengar hari ini terasa sangat berat. Demi keamanan bersama, tulisan ini tidak dibagikan ke Wall of Empathy, namun tetap bisa kamu simpan secara privat.',
          canSavePrivate: true,
        );
      }
    }

    // Filter PII & profanity hanya memblokir publikasi ke Wall of Empathy
    if (!isSharingToWall) {
      return const ModerationResult(outcome: ModerationOutcome.clean);
    }

    // 2. Deteksi PII (nomor HP, email, URL, @handle)
    if (_phoneRegex.hasMatch(normalized) ||
        _emailRegex.hasMatch(normalized) ||
        _urlRegex.hasMatch(normalized) ||
        _handleRegex.hasMatch(normalized)) {
      return const ModerationResult(
        outcome: ModerationOutcome.piiDetected,
        friendlyMessage:
            'Demi keamanan privasimu, hapus nomor HP, email, tautan, atau @username sebelum berbagi ke Wall—atau simpan di Jurnal Privat.',
        canSavePrivate: true,
      );
    }

    // 3. Filter kata kasar dasar
    for (final badWord in _profanityBlocklist) {
      final wordPattern = RegExp(r'\b' + RegExp.escape(badWord) + r'\b');
      if (wordPattern.hasMatch(normalized)) {
        return const ModerationResult(
          outcome: ModerationOutcome.profanityDetected,
          friendlyMessage:
              'Beberapa kata mungkin terasa kurang nyaman di Wall of Empathy. Kamu bisa mengeditnya dulu atau menyimpannya di Jurnal Privat.',
          canSavePrivate: true,
        );
      }
    }

    return const ModerationResult(outcome: ModerationOutcome.clean);
  }
}
