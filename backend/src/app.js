import { randomUUID } from 'node:crypto';
import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import {
  formatUtcDateKey,
  getPromptDayIndex,
  isValidDateKey,
} from './db/database.js';
import {
  createRequireAuth,
  getJwtConfig,
  signTokenPair,
  verifyRefreshToken,
} from './middleware/auth.js';
import { evaluateReflectionContent } from './services/moderation.js';
import {
  getEvaluatedGarden,
  recordGardenReflection,
} from './services/garden.js';

const VALID_VISIBILITIES = new Set(['private', 'public_anonymous']);
const VALID_REACTIONS = new Set(['relate', 'cheer', 'hug']);
const VALID_REPORT_REASONS = new Set([
  'hate_or_profanity',
  'pii_or_spam',
  'triggering_or_harmful',
  'other',
]);
const VALID_TOPICS = new Set(['Kuliah', 'Overthinking', 'Lelah', 'Harapan']);

const NON_MEDICAL_DISCLAIMER =
  'Stillness adalah ruang refleksi diri & dukungan sebaya anonim, bukan layanan diagnosis, terapi, atau penanganan darurat medis/psikologis. Jika kamu sedang dalam kondisi krisis, segera hubungi layanan profesional atau nomor darurat.';

function sendError(res, status, code, message, details = null) {
  return res.status(status).json({
    error: { code, message, details },
  });
}

function resolveLocalDate(raw) {
  if (raw === undefined || raw === null || raw === '') {
    return { ok: true, value: formatUtcDateKey() };
  }
  if (!isValidDateKey(raw)) {
    return { ok: false, value: null };
  }
  return { ok: true, value: raw };
}

function getReactionSummary(db, reflectionId, currentUserId) {
  const rows = db
    .prepare(
      `SELECT reaction_type, COUNT(*) AS cnt
       FROM empathy_reactions
       WHERE reflection_id = ?
       GROUP BY reaction_type`,
    )
    .all(reflectionId);

  const counts = { relate: 0, cheer: 0, hug: 0 };
  for (const row of rows) {
    if (Object.prototype.hasOwnProperty.call(counts, row.reaction_type)) {
      counts[row.reaction_type] = Number(row.cnt);
    }
  }

  let myReactions = [];
  if (currentUserId) {
    const mine = db
      .prepare(
        `SELECT reaction_type FROM empathy_reactions
         WHERE reflection_id = ? AND user_id = ?`,
      )
      .all(reflectionId, currentUserId);
    myReactions = mine.map((m) => m.reaction_type);
  }

  return { counts, myReactions };
}

function formatPromptRow(row, dateKey) {
  return {
    id: row.id,
    day_index: row.day_index,
    date_key: dateKey,
    topic: row.topic,
    question: row.prompt_text,
    subtitle: row.subtitle,
    options: JSON.parse(row.options_json),
  };
}

function formatPrivateReflection(row, reactionSummary) {
  return {
    id: row.id,
    client_request_id: row.client_request_id,
    prompt_id: row.prompt_id,
    prompt_question: row.prompt_text ?? null,
    topic: row.topic ?? row.mood_tag ?? null,
    selected_option_code: row.selected_option_code,
    selected_option_label: row.selected_option_label,
    content: row.content,
    mood_tag: row.mood_tag,
    visibility: row.visibility,
    moderation_status: row.moderation_status,
    reflection_date: row.reflection_date,
    created_at: row.created_at,
    reactions: reactionSummary.counts,
  };
}

function formatPublicWallReflection(row, reactionSummary) {
  // ZERO-PII: Sengaja TIDAK menyertakan user_id maupun client_request_id.
  return {
    id: row.id,
    prompt_id: row.prompt_id,
    topic: row.topic ?? row.mood_tag ?? 'Umum',
    alias_name: row.alias_name,
    avatar_seed: row.avatar_seed,
    selected_option_code: row.selected_option_code,
    selected_option_label: row.selected_option_label,
    content: row.content,
    reflection_date: row.reflection_date,
    created_at: row.created_at,
    reactions: reactionSummary.counts,
    my_reactions: reactionSummary.myReactions,
  };
}

export function createApp(db, options = {}) {
  const jwtConfig = getJwtConfig(options.jwt);
  const wallDailyLimit = Number(
    options.wallDailyLimit ?? process.env.WALL_DAILY_LIMIT ?? 2,
  );
  const reportAutoHideThreshold = Number(
    options.reportAutoHideThreshold ?? process.env.REPORT_AUTO_HIDE_THRESHOLD ?? 3,
  );

  const app = express();
  app.use(helmet());
  app.use(cors());
  app.use(express.json({ limit: '32kb' }));

  const requireAuth = createRequireAuth(jwtConfig, db);

  // ── Health Check ───────────────────────────────────────────────────────────
  app.get('/health', (_req, res) => {
    const promptCount = db.prepare('SELECT COUNT(*) AS cnt FROM prompts WHERE is_active = 1').get();
    return res.status(200).json({
      status: 'ok',
      service: 'stillness-backend',
      active_prompts: Number(promptCount?.cnt ?? 0),
      timestamp: new Date().toISOString(),
    });
  });

  // ── 1. Auth Anonim (Zero-PII) ──────────────────────────────────────────────
  app.post('/api/v1/auth/anonymous', (req, res) => {
    const body = req.body || {};
    if (body.accepted_disclaimer !== true) {
      return sendError(
        res,
        400,
        'DISCLAIMER_REQUIRED',
        'Kamu perlu menyetujui disclaimer non-medis sebelum mulai menggunakan Stillness.',
      );
    }

    const rawAlias = typeof body.alias_name === 'string' ? body.alias_name.trim() : '';
    const aliasName = rawAlias || 'Langit Tenang';
    if (aliasName.length < 2 || aliasName.length > 24) {
      return sendError(
        res,
        400,
        'INVALID_ALIAS',
        'Nama panggilan anonim harus terdiri dari 2 hingga 24 karakter.',
      );
    }

    const avatarSeed =
      typeof body.avatar_seed === 'string' && body.avatar_seed.trim()
        ? body.avatar_seed.trim().slice(0, 40)
        : 'leaf_blue';

    const userId = randomUUID();
    const nowIso = new Date().toISOString();

    db.exec('BEGIN');
    try {
      db.prepare(
        `INSERT INTO users (id, alias_name, avatar_seed, accepted_disclaimer_at, created_at, last_active_at)
         VALUES (?, ?, ?, ?, ?, ?)`,
      ).run(userId, aliasName, avatarSeed, nowIso, nowIso, nowIso);

      db.prepare(
        `INSERT INTO gardens (user_id, total_active_days, growth_stage, health_status, last_reflection_date, updated_at)
         VALUES (?, 0, 1, 'healthy', NULL, ?)`,
      ).run(userId, nowIso);

      db.exec('COMMIT');
    } catch (err) {
      db.exec('ROLLBACK');
      throw err;
    }

    const { accessToken, refreshToken } = signTokenPair(userId, jwtConfig);
    return res.status(201).json({
      user: {
        id: userId,
        alias_name: aliasName,
        avatar_seed: avatarSeed,
        accepted_disclaimer_at: nowIso,
      },
      access_token: accessToken,
      refresh_token: refreshToken,
    });
  });

  app.post('/api/v1/auth/refresh', (req, res) => {
    const refreshToken = req.body?.refresh_token;
    if (typeof refreshToken !== 'string' || !refreshToken.trim()) {
      return sendError(res, 400, 'MISSING_REFRESH_TOKEN', 'refresh_token wajib dikirim.');
    }

    try {
      const userId = verifyRefreshToken(refreshToken.trim(), jwtConfig);
      const user = db.prepare('SELECT id FROM users WHERE id = ?').get(userId);
      if (!user) {
        return sendError(res, 401, 'USER_NOT_FOUND', 'Sesi anonim tidak ditemukan.');
      }

      db.prepare('UPDATE users SET last_active_at = ? WHERE id = ?').run(
        new Date().toISOString(),
        userId,
      );

      const tokens = signTokenPair(userId, jwtConfig);
      return res.status(200).json({
        access_token: tokens.accessToken,
        refresh_token: tokens.refreshToken,
      });
    } catch {
      return sendError(
        res,
        401,
        'INVALID_REFRESH_TOKEN',
        'Refresh token tidak valid atau sudah kedaluwarsa.',
      );
    }
  });

  // ── 2. Daily Prompt (Rotasi Deterministik 30 Hari) ─────────────────────────
  app.get('/api/v1/prompts/today', requireAuth, (req, res) => {
    const dateCheck = resolveLocalDate(req.query.local_date);
    if (!dateCheck.ok) {
      return sendError(
        res,
        400,
        'INVALID_DATE',
        'Format local_date harus YYYY-MM-DD.',
      );
    }
    const localDate = dateCheck.value;

    const activePrompts = db
      .prepare('SELECT COUNT(*) AS cnt FROM prompts WHERE is_active = 1')
      .get();
    const totalPrompts = Number(activePrompts?.cnt ?? 30) || 30;
    const dayIndex = getPromptDayIndex(localDate, totalPrompts);

    const promptRow = db
      .prepare('SELECT * FROM prompts WHERE day_index = ? AND is_active = 1')
      .get(dayIndex);

    if (!promptRow) {
      return sendError(res, 404, 'PROMPT_NOT_FOUND', 'Prompt harian belum tersedia.');
    }

    const todayReflection = db
      .prepare(
        `SELECT id, visibility, created_at
         FROM reflections
         WHERE user_id = ? AND reflection_date = ? AND moderation_status != 'deleted'
         ORDER BY created_at DESC
         LIMIT 1`,
      )
      .get(req.userId, localDate);

    return res.status(200).json({
      prompt: formatPromptRow(promptRow, localDate),
      total_prompts_in_rotation: totalPrompts,
      has_reflected_today: Boolean(todayReflection),
      today_reflection_id: todayReflection?.id ?? null,
    });
  });

  // ── 3. Reflections (Private & Wall of Empathy) + Atomic Garden Update ──────
  app.post('/api/v1/reflections', requireAuth, (req, res) => {
    const body = req.body || {};
    const dateCheck = resolveLocalDate(body.local_date);
    if (!dateCheck.ok) {
      return sendError(res, 400, 'INVALID_DATE', 'Format local_date harus YYYY-MM-DD.');
    }
    const localDate = dateCheck.value;

    const visibility = body.visibility || 'private';
    if (!VALID_VISIBILITIES.has(visibility)) {
      return sendError(
        res,
        400,
        'INVALID_VISIBILITY',
        'visibility harus bernilai private atau public_anonymous.',
      );
    }

    const selectedOptionCode =
      typeof body.selected_option_code === 'string' && body.selected_option_code.trim()
        ? body.selected_option_code.trim().slice(0, 4)
        : null;
    const selectedOptionLabel =
      typeof body.selected_option_label === 'string' && body.selected_option_label.trim()
        ? body.selected_option_label.trim().slice(0, 160)
        : null;

    const rawContent = typeof body.content === 'string' ? body.content.trim() : '';
    const finalContent = rawContent || selectedOptionLabel || '';

    if (finalContent.length < 1 || finalContent.length > 400) {
      return sendError(
        res,
        400,
        'INVALID_CONTENT_LENGTH',
        'Isi refleksi harus terdiri dari 1 hingga 400 karakter.',
      );
    }

    const idempotencyKey =
      (typeof req.headers['idempotency-key'] === 'string' &&
        req.headers['idempotency-key'].trim()) ||
      (typeof body.client_request_id === 'string' && body.client_request_id.trim()) ||
      randomUUID();

    // Idempotency guard: replay aman bila client retry request offline yang sudah masuk
    const existingByReqId = db
      .prepare(
        `SELECT r.*, p.prompt_text, p.topic
         FROM reflections r
         JOIN prompts p ON p.id = r.prompt_id
         WHERE r.client_request_id = ?`,
      )
      .get(idempotencyKey);

    if (existingByReqId) {
      if (existingByReqId.user_id !== req.userId) {
        return sendError(
          res,
          409,
          'IDEMPOTENCY_CONFLICT',
          'Idempotency key sudah digunakan oleh permintaan lain.',
        );
      }
      const reactionSummary = getReactionSummary(db, existingByReqId.id, req.userId);
      const garden = getEvaluatedGarden(db, req.userId, localDate);
      return res.status(200).json({
        idempotent_replay: true,
        reflection: formatPrivateReflection(existingByReqId, reactionSummary),
        garden,
        crisis_support_recommended: false,
      });
    }

    // Resolve prompt_id (default ke prompt hari ini sesuai localDate)
    let promptRow;
    if (typeof body.prompt_id === 'string' && body.prompt_id.trim()) {
      promptRow = db
        .prepare('SELECT * FROM prompts WHERE id = ?')
        .get(body.prompt_id.trim());
      if (!promptRow) {
        return sendError(res, 404, 'PROMPT_NOT_FOUND', 'Prompt tidak ditemukan.');
      }
    } else {
      const dayIndex = getPromptDayIndex(localDate, 30);
      promptRow = db
        .prepare('SELECT * FROM prompts WHERE day_index = ? AND is_active = 1')
        .get(dayIndex);
    }

    // Moderation & Crisis Guard (Zero-PII: tidak log isi refleksi)
    const modResult = evaluateReflectionContent(finalContent, visibility);
    if (!modResult.allowed) {
      return sendError(res, 422, modResult.code, modResult.message, {
        reason: modResult.reason,
        crisis_detected: modResult.crisisDetected,
      });
    }

    // Rate limit khusus Wall of Empathy: maks N postingan per 24 jam
    if (visibility === 'public_anonymous') {
      const cutoffIso = new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString();
      const recentPublic = db
        .prepare(
          `SELECT COUNT(*) AS cnt
           FROM reflections
           WHERE user_id = ?
             AND visibility = 'public_anonymous'
             AND moderation_status != 'deleted'
             AND created_at >= ?`,
        )
        .get(req.userId, cutoffIso);

      if (Number(recentPublic?.cnt ?? 0) >= wallDailyLimit) {
        return sendError(
          res,
          429,
          'WALL_RATE_LIMIT',
          `Kamu sudah membagikan ${wallDailyLimit} refleksi ke Wall of Empathy dalam 24 jam terakhir. Kamu tetap bisa menulis bebas di Private Journal kapan saja.`,
          { limit_per_24h: wallDailyLimit },
        );
      }
    }

    const reflectionId = randomUUID();
    const nowIso = new Date().toISOString();
    const moodTag =
      typeof body.mood_tag === 'string' && body.mood_tag.trim()
        ? body.mood_tag.trim().slice(0, 32)
        : promptRow.topic;

    let updatedGarden;
    db.exec('BEGIN');
    try {
      db.prepare(
        `INSERT INTO reflections (
          id, user_id, prompt_id, client_request_id,
          selected_option_code, selected_option_label,
          content, mood_tag, visibility, moderation_status,
          report_count, reflection_date, created_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'active', 0, ?, ?)`,
      ).run(
        reflectionId,
        req.userId,
        promptRow.id,
        idempotencyKey,
        selectedOptionCode,
        selectedOptionLabel,
        finalContent,
        moodTag,
        visibility,
        localDate,
        nowIso,
      );

      updatedGarden = recordGardenReflection(db, req.userId, localDate, nowIso);
      db.prepare('UPDATE users SET last_active_at = ? WHERE id = ?').run(nowIso, req.userId);
      db.exec('COMMIT');
    } catch (err) {
      db.exec('ROLLBACK');
      throw err;
    }

    const savedRow = db
      .prepare(
        `SELECT r.*, p.prompt_text, p.topic
         FROM reflections r
         JOIN prompts p ON p.id = r.prompt_id
         WHERE r.id = ?`,
      )
      .get(reflectionId);

    return res.status(201).json({
      idempotent_replay: false,
      reflection: formatPrivateReflection(savedRow, {
        counts: { relate: 0, cheer: 0, hug: 0 },
        myReactions: [],
      }),
      garden: updatedGarden,
      crisis_support_recommended: modResult.crisisDetected,
    });
  });

  app.get('/api/v1/reflections/me', requireAuth, (req, res) => {
    const conditions = ['r.user_id = ?', "r.moderation_status != 'deleted'"];
    const params = [req.userId];

    if (typeof req.query.visibility === 'string' && req.query.visibility.trim()) {
      if (!VALID_VISIBILITIES.has(req.query.visibility.trim())) {
        return sendError(res, 400, 'INVALID_VISIBILITY', 'Filter visibility tidak valid.');
      }
      conditions.push('r.visibility = ?');
      params.push(req.query.visibility.trim());
    }

    if (typeof req.query.topic === 'string' && req.query.topic.trim()) {
      conditions.push('p.topic = ?');
      params.push(req.query.topic.trim());
    }

    const rows = db
      .prepare(
        `SELECT r.*, p.prompt_text, p.topic
         FROM reflections r
         JOIN prompts p ON p.id = r.prompt_id
         WHERE ${conditions.join(' AND ')}
         ORDER BY r.created_at DESC`,
      )
      .all(...params);

    const items = rows.map((row) =>
      formatPrivateReflection(row, getReactionSummary(db, row.id, req.userId)),
    );

    return res.status(200).json({
      items,
      total: items.length,
    });
  });

  app.patch('/api/v1/reflections/:id/visibility', requireAuth, (req, res) => {
    const nextVisibility = req.body?.visibility;
    if (!VALID_VISIBILITIES.has(nextVisibility)) {
      return sendError(
        res,
        400,
        'INVALID_VISIBILITY',
        'visibility harus bernilai private atau public_anonymous.',
      );
    }

    const row = db
      .prepare(
        `SELECT r.*, p.prompt_text, p.topic
         FROM reflections r
         JOIN prompts p ON p.id = r.prompt_id
         WHERE r.id = ? AND r.moderation_status != 'deleted'`,
      )
      .get(req.params.id);

    if (!row) {
      return sendError(res, 404, 'REFLECTION_NOT_FOUND', 'Refleksi tidak ditemukan.');
    }
    if (row.user_id !== req.userId) {
      return sendError(
        res,
        403,
        'FORBIDDEN',
        'Kamu tidak memiliki akses untuk mengubah refleksi ini.',
      );
    }

    if (row.visibility !== 'public_anonymous' && nextVisibility === 'public_anonymous') {
      const modResult = evaluateReflectionContent(row.content, 'public_anonymous');
      if (!modResult.allowed) {
        return sendError(res, 422, modResult.code, modResult.message, {
          reason: modResult.reason,
          crisis_detected: modResult.crisisDetected,
        });
      }

      const cutoffIso = new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString();
      const recentPublic = db
        .prepare(
          `SELECT COUNT(*) AS cnt
           FROM reflections
           WHERE user_id = ?
             AND visibility = 'public_anonymous'
             AND moderation_status != 'deleted'
             AND created_at >= ?`,
        )
        .get(req.userId, cutoffIso);

      if (Number(recentPublic?.cnt ?? 0) >= wallDailyLimit) {
        return sendError(
          res,
          429,
          'WALL_RATE_LIMIT',
          `Batas ${wallDailyLimit} postingan Wall of Empathy per 24 jam sudah tercapai.`,
          { limit_per_24h: wallDailyLimit },
        );
      }
    }

    db.prepare('UPDATE reflections SET visibility = ? WHERE id = ?').run(
      nextVisibility,
      row.id,
    );
    row.visibility = nextVisibility;

    return res.status(200).json({
      reflection: formatPrivateReflection(
        row,
        getReactionSummary(db, row.id, req.userId),
      ),
    });
  });

  app.delete('/api/v1/reflections/:id', requireAuth, (req, res) => {
    const row = db
      .prepare("SELECT id, user_id FROM reflections WHERE id = ? AND moderation_status != 'deleted'")
      .get(req.params.id);

    if (!row) {
      return sendError(res, 404, 'REFLECTION_NOT_FOUND', 'Refleksi tidak ditemukan.');
    }
    if (row.user_id !== req.userId) {
      return sendError(
        res,
        403,
        'FORBIDDEN',
        'Kamu tidak memiliki akses untuk menghapus refleksi ini.',
      );
    }

    // Menghapus catatan TIDAK mengurangi progres Mindfulness Garden (Gentle Streak)
    db.prepare('DELETE FROM reflections WHERE id = ?').run(row.id);
    return res.status(204).send();
  });

  // ── 4. Wall of Empathy, Reactions & Report Auto-Hide ───────────────────────
  app.get('/api/v1/wall', requireAuth, (req, res) => {
    const limitRaw = Number(req.query.limit ?? 20);
    const limit = Number.isFinite(limitRaw)
      ? Math.max(1, Math.min(50, Math.floor(limitRaw)))
      : 20;

    const conditions = [
      "r.visibility = 'public_anonymous'",
      "r.moderation_status = 'active'",
      `NOT EXISTS (
        SELECT 1 FROM reports rep
        WHERE rep.reflection_id = r.id AND rep.reporter_user_id = ?
      )`,
    ];
    const params = [req.userId];

    if (typeof req.query.topic === 'string' && req.query.topic.trim() && req.query.topic !== 'Semua') {
      const topic = req.query.topic.trim();
      if (!VALID_TOPICS.has(topic)) {
        return sendError(res, 400, 'INVALID_TOPIC', 'Topik filter tidak dikenali.');
      }
      conditions.push('p.topic = ?');
      params.push(topic);
    }

    params.push(limit);

    const rows = db
      .prepare(
        `SELECT r.id, r.prompt_id, r.selected_option_code, r.selected_option_label,
                r.content, r.mood_tag, r.reflection_date, r.created_at,
                u.alias_name, u.avatar_seed, p.topic
         FROM reflections r
         JOIN users u ON u.id = r.user_id
         JOIN prompts p ON p.id = r.prompt_id
         WHERE ${conditions.join(' AND ')}
         ORDER BY r.created_at DESC
         LIMIT ?`,
      )
      .all(...params);

    const items = rows.map((row) =>
      formatPublicWallReflection(row, getReactionSummary(db, row.id, req.userId)),
    );

    return res.status(200).json({
      items,
      count: items.length,
    });
  });

  app.put('/api/v1/wall/:id/reactions/:type', requireAuth, (req, res) => {
    const reactionType = req.params.type;
    if (!VALID_REACTIONS.has(reactionType)) {
      return sendError(
        res,
        400,
        'INVALID_REACTION_TYPE',
        'Tipe reaksi hanya mendukung relate, cheer, atau hug.',
      );
    }

    const target = db
      .prepare(
        `SELECT id FROM reflections
         WHERE id = ? AND visibility = 'public_anonymous' AND moderation_status = 'active'`,
      )
      .get(req.params.id);

    if (!target) {
      return sendError(
        res,
        404,
        'REFLECTION_NOT_FOUND',
        'Refleksi publik tidak ditemukan atau sedang ditinjau.',
      );
    }

    db.prepare(
      `INSERT OR IGNORE INTO empathy_reactions (id, reflection_id, user_id, reaction_type, created_at)
       VALUES (?, ?, ?, ?, ?)`,
    ).run(randomUUID(), target.id, req.userId, reactionType, new Date().toISOString());

    const summary = getReactionSummary(db, target.id, req.userId);
    return res.status(200).json({
      reflection_id: target.id,
      reaction_type: reactionType,
      reactions: summary.counts,
      my_reactions: summary.myReactions,
    });
  });

  app.delete('/api/v1/wall/:id/reactions/:type', requireAuth, (req, res) => {
    const reactionType = req.params.type;
    if (!VALID_REACTIONS.has(reactionType)) {
      return sendError(
        res,
        400,
        'INVALID_REACTION_TYPE',
        'Tipe reaksi hanya mendukung relate, cheer, atau hug.',
      );
    }

    db.prepare(
      `DELETE FROM empathy_reactions
       WHERE reflection_id = ? AND user_id = ? AND reaction_type = ?`,
    ).run(req.params.id, req.userId, reactionType);

    return res.status(204).send();
  });

  app.post('/api/v1/wall/:id/reports', requireAuth, (req, res) => {
    const reason = req.body?.reason;
    if (!VALID_REPORT_REASONS.has(reason)) {
      return sendError(
        res,
        400,
        'INVALID_REPORT_REASON',
        'Alasan laporan tidak valid.',
      );
    }

    const target = db
      .prepare(
        `SELECT id, report_count, moderation_status
         FROM reflections
         WHERE id = ? AND visibility = 'public_anonymous' AND moderation_status != 'deleted'`,
      )
      .get(req.params.id);

    if (!target) {
      return sendError(res, 404, 'REFLECTION_NOT_FOUND', 'Refleksi publik tidak ditemukan.');
    }

    const alreadyReported = db
      .prepare(
        `SELECT id FROM reports WHERE reflection_id = ? AND reporter_user_id = ?`,
      )
      .get(target.id, req.userId);

    if (alreadyReported) {
      return sendError(
        res,
        409,
        'ALREADY_REPORTED',
        'Kamu sudah melaporkan catatan ini sebelumnya.',
      );
    }

    let updated;
    db.exec('BEGIN');
    try {
      db.prepare(
        `INSERT INTO reports (id, reflection_id, reporter_user_id, reason, created_at)
         VALUES (?, ?, ?, ?, ?)`,
      ).run(randomUUID(), target.id, req.userId, reason, new Date().toISOString());

      db.prepare(
        `UPDATE reflections
         SET report_count = report_count + 1,
             moderation_status = CASE
               WHEN report_count + 1 >= ? THEN 'hidden_under_review'
               ELSE moderation_status
             END
         WHERE id = ?`,
      ).run(reportAutoHideThreshold, target.id);

      updated = db
        .prepare('SELECT report_count, moderation_status FROM reflections WHERE id = ?')
        .get(target.id);

      db.exec('COMMIT');
    } catch (err) {
      db.exec('ROLLBACK');
      throw err;
    }

    return res.status(201).json({
      reported: true,
      reflection_id: target.id,
      hidden_for_me: true,
      hidden_globally: updated.moderation_status === 'hidden_under_review',
    });
  });

  // ── 5. Mindfulness Garden (Gentle Streak) ──────────────────────────────────
  app.get('/api/v1/garden/me', requireAuth, (req, res) => {
    const dateCheck = resolveLocalDate(req.query.local_date);
    if (!dateCheck.ok) {
      return sendError(res, 400, 'INVALID_DATE', 'Format local_date harus YYYY-MM-DD.');
    }

    const garden = getEvaluatedGarden(db, req.userId, dateCheck.value);
    return res.status(200).json({ garden });
  });

  // ── 6. Crisis Support Resources (Public / Pre-Auth) ────────────────────────
  app.get('/api/v1/crisis-resources', (_req, res) => {
    const rows = db
      .prepare(
        `SELECT id, title, category, contact_type, contact_value, description, display_order
         FROM crisis_resources
         WHERE is_active = 1
         ORDER BY display_order ASC`,
      )
      .all();

    return res.status(200).json({
      disclaimer: NON_MEDICAL_DISCLAIMER,
      resources: rows,
    });
  });

  // ── 404 & Error Fallback ───────────────────────────────────────────────────
  app.use((_req, res) => {
    return sendError(res, 404, 'ROUTE_NOT_FOUND', 'Endpoint tidak ditemukan.');
  });

  app.use((err, _req, res, _next) => {
    if (err?.type === 'entity.parse.failed') {
      return sendError(res, 400, 'INVALID_JSON', 'Payload JSON tidak valid.');
    }
    // Zero-PII: hanya log nama/kode error, tidak pernah log req.body
    console.error('[stillness-backend] unexpected error:', err?.message || 'unknown');
    return sendError(res, 500, 'INTERNAL_ERROR', 'Terjadi kesalahan pada server.');
  });

  return app;
}
