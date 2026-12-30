/**
 * Server-side Content Moderation & Crisis Guard (selaras dengan ContentGuard di Flutter).
 * Catatan Privasi (Zero-PII): Modul ini TIDAK PERNAH menulis isi refleksi ke log.
 */

const CRISIS_KEYWORDS = [
  'bunuh diri',
  'akhiri hidup',
  'ingin mati',
  'mau mati',
  'self harm',
  'self-harm',
  'melukai diri',
  'nyakitin diri',
  'potong nadi',
  'gantung diri',
  'overdosis',
  'tidak kuat hidup',
];

const PROFANITY_WORDS = [
  'anjing',
  'bangsat',
  'kontol',
  'memek',
  'bajingan',
  'tolol banget',
  'bodoh banget',
  'brengsek',
  'goblog',
  'goblok',
  'tai lu',
  'jancok',
  'ngentot',
];

const EMAIL_REGEX = /[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}/;
const ID_PHONE_REGEX = /(?:\+62|62|0)8[1-9][0-9]{6,10}/;
const SOCIAL_HANDLE_REGEX = /(?:^|\s)@[a-zA-Z0-9._]{3,30}/;
const URL_REGEX = /https?:\/\/\S+|www\.\S+/i;

export function containsCrisisKeyword(text) {
  const lower = text.toLowerCase();
  return CRISIS_KEYWORDS.some((kw) => lower.includes(kw));
}

export function containsPii(text) {
  return (
    EMAIL_REGEX.test(text) ||
    ID_PHONE_REGEX.test(text) ||
    SOCIAL_HANDLE_REGEX.test(text) ||
    URL_REGEX.test(text)
  );
}

export function containsProfanity(text) {
  const lower = text.toLowerCase();
  return PROFANITY_WORDS.some((word) => {
    const escaped = word.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    const regex = new RegExp(`(?:^|[^a-z0-9])${escaped}(?:$|[^a-z0-9])`, 'i');
    return regex.test(lower);
  });
}

/**
 * Evaluasi teks refleksi sebelum disimpan atau dipublikasikan ke Wall of Empathy.
 * - Crisis keyword pada `public_anonymous` -> ditolak (422 CRISIS_WALL_BLOCKED) + flag crisis_support.
 * - Crisis keyword pada `private` -> tetap diizinkan disimpan pribadi + flag `crisisDetected: true`.
 * - PII / profanity pada `public_anonymous` -> ditolak (422 MODERATION_REJECTED).
 */
export function evaluateReflectionContent(text, visibility) {
  const normalized = (text || '').trim();
  const crisisDetected = containsCrisisKeyword(normalized);

  if (crisisDetected) {
    if (visibility === 'public_anonymous') {
      return {
        allowed: false,
        crisisDetected: true,
        code: 'CRISIS_WALL_BLOCKED',
        reason: 'crisis_keyword',
        message:
          'Kami peduli dengan keadaanmu. Untuk keamanan bersama, catatan ini belum bisa dibagikan ke Wall of Empathy. Kamu bisa menyimpannya di Private Journal atau membuka layanan bantuan Crisis Support kapan saja.',
      };
    }
    return {
      allowed: true,
      crisisDetected: true,
    };
  }

  if (visibility === 'public_anonymous') {
    if (containsPii(normalized)) {
      return {
        allowed: false,
        crisisDetected: false,
        code: 'MODERATION_REJECTED',
        reason: 'pii_detected',
        message:
          'Demi menjaga anonimitasmu, mohon hapus nomor telepon, email, username (@), atau tautan sebelum membagikan ke Wall of Empathy.',
      };
    }

    if (containsProfanity(normalized)) {
      return {
        allowed: false,
        crisisDetected: false,
        code: 'MODERATION_REJECTED',
        reason: 'profanity_detected',
        message:
          'Beberapa kata terdeteksi kurang ramah untuk ruang publik. Yuk sesuaikan kalimatmu atau simpan sebagai Private Journal.',
      };
    }
  }

  return {
    allowed: true,
    crisisDetected: false,
  };
}
