import 'package:flutter_test/flutter_test.dart';
import 'package:stillness/core/moderation/content_guard.dart';

void main() {
  group('ContentGuard — Moderasi Kata, PII & Crisis Detection', () {
    test('teks refleksi normal lolos untuk Wall of Empathy', () {
      final result = ContentGuard.evaluate(
        text: 'Hari ini lelah kuliah tapi secangkir teh hangat bikin lega.',
        isSharingToWall: true,
      );
      expect(result.outcome, ModerationOutcome.clean);
      expect(result.isAllowedOnWall, isTrue);
      expect(result.triggersCrisisSupport, isFalse);
    });

    test('kata kunci krisis memblokir Wall dan memicu Crisis Support', () {
      final result = ContentGuard.evaluate(
        text: 'Rasanya berat banget sampai pengen bunuh diri saja.',
        isSharingToWall: true,
      );
      expect(result.outcome, ModerationOutcome.crisisDetected);
      expect(result.isAllowedOnWall, isFalse);
      expect(result.triggersCrisisSupport, isTrue);
      expect(result.canSavePrivate, isTrue);
    });

    test('kata kunci krisis pada Private Journal tetap memicu Crisis Support',
        () {
      final result = ContentGuard.evaluate(
        text: 'Aku takut ingin menyakiti diri malam ini.',
        isSharingToWall: false,
      );
      expect(result.triggersCrisisSupport, isTrue);
      expect(result.canSavePrivate, isTrue);
    });

    test('nomor HP, email, URL, dan @handle ditolak saat bagikan ke Wall', () {
      final phone = ContentGuard.evaluate(
        text: 'Hubungi aku di 081234567890 ya',
        isSharingToWall: true,
      );
      final email = ContentGuard.evaluate(
        text: 'Emailku budi@kampus.ac.id',
        isSharingToWall: true,
      );
      final handle = ContentGuard.evaluate(
        text: 'Follow ig aku @nadia_kuliah',
        isSharingToWall: true,
      );
      expect(phone.outcome, ModerationOutcome.piiDetected);
      expect(email.outcome, ModerationOutcome.piiDetected);
      expect(handle.outcome, ModerationOutcome.piiDetected);
    });

    test('PII dan kata kasar tetap diperbolehkan di Jurnal Privat', () {
      final priv = ContentGuard.evaluate(
        text: 'Catatan pribadi @akun_sendiri 081234567890',
        isSharingToWall: false,
      );
      expect(priv.outcome, ModerationOutcome.clean);
    });

    test('kata kasar berat ditolak di Wall of Empathy', () {
      final bad = ContentGuard.evaluate(
        text: 'Hari ini benar-benar goblok banget rasanya',
        isSharingToWall: true,
      );
      expect(bad.outcome, ModerationOutcome.profanityDetected);
      expect(bad.isAllowedOnWall, isFalse);
    });
  });
}
