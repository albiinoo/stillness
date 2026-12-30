import { daysBetweenDateKeys, shiftDateKey } from '../db/database.js';

export function computeGrowthStage(totalActiveDays) {
  if (totalActiveDays >= 14) return 5;
  if (totalActiveDays >= 7) return 4;
  if (totalActiveDays >= 3) return 3;
  if (totalActiveDays >= 1) return 2;
  return 1;
}

export function getStageMeta(stage) {
  switch (stage) {
    case 5:
      return { name: 'Taman Mekar', nextStageDays: null };
    case 4:
      return { name: 'Pohon Muda', nextStageDays: 14 };
    case 3:
      return { name: 'Tunas Harapan', nextStageDays: 7 };
    case 2:
      return { name: 'Kecambah Tenang', nextStageDays: 3 };
    default:
      return { name: 'Benih Tenang', nextStageDays: 1 };
  }
}

/**
 * Evaluasi Gentle Streak secara lazy:
 * - Absen 0-1 hari -> healthy
 * - Absen >= 2 hari -> wilted (TANPA mereset total_active_days maupun growth_stage)
 */
export function evaluateHealthStatus(lastReflectionDate, todayDateKey) {
  if (!lastReflectionDate) return 'healthy';
  const delta = daysBetweenDateKeys(lastReflectionDate, todayDateKey);
  return delta >= 2 ? 'wilted' : 'healthy';
}

export function ensureGardenRow(db, userId, nowIso) {
  let row = db.prepare('SELECT * FROM gardens WHERE user_id = ?').get(userId);
  if (!row) {
    db.prepare(
      `INSERT INTO gardens (user_id, total_active_days, growth_stage, health_status, last_reflection_date, updated_at)
       VALUES (?, 0, 1, 'healthy', NULL, ?)`,
    ).run(userId, nowIso);
    row = db.prepare('SELECT * FROM gardens WHERE user_id = ?').get(userId);
  }
  return row;
}

export function buildWeeklyCheckIns(db, userId, todayDateKey) {
  const startKey = shiftDateKey(todayDateKey, -6);
  const rows = db
    .prepare(
      `SELECT DISTINCT reflection_date
       FROM reflections
       WHERE user_id = ?
         AND moderation_status != 'deleted'
         AND reflection_date >= ?
         AND reflection_date <= ?`,
    )
    .all(userId, startKey, todayDateKey);

  const activeSet = new Set(rows.map((r) => r.reflection_date));
  const days = [];
  let activeCount = 0;

  for (let offset = -6; offset <= 0; offset++) {
    const dateKey = shiftDateKey(todayDateKey, offset);
    const completed = activeSet.has(dateKey);
    if (completed) activeCount++;
    days.push({ date: dateKey, completed });
  }

  return {
    weekly_days: days,
    weekly_active_count: activeCount,
    weekly_consistency_pct: Math.round((activeCount / 7) * 100),
  };
}

export function getEvaluatedGarden(db, userId, todayDateKey) {
  const nowIso = new Date().toISOString();
  const row = ensureGardenRow(db, userId, nowIso);
  const evaluatedStatus = evaluateHealthStatus(row.last_reflection_date, todayDateKey);

  if (evaluatedStatus !== row.health_status) {
    db.prepare(
      `UPDATE gardens SET health_status = ?, updated_at = ? WHERE user_id = ?`,
    ).run(evaluatedStatus, nowIso, userId);
    row.health_status = evaluatedStatus;
    row.updated_at = nowIso;
  }

  const stageMeta = getStageMeta(row.growth_stage);
  const weekly = buildWeeklyCheckIns(db, userId, todayDateKey);

  return {
    user_id: row.user_id,
    total_active_days: row.total_active_days,
    growth_stage: row.growth_stage,
    stage_name: stageMeta.name,
    next_stage_days: stageMeta.nextStageDays,
    health_status: row.health_status,
    last_reflection_date: row.last_reflection_date,
    updated_at: row.updated_at,
    ...weekly,
  };
}

/**
 * Dipanggil di dalam transaksi atomik saat refleksi baru disimpan.
 * Memulihkan tanaman layu secara otomatis tanpa penalti dan menambah hari aktif (maks +1 per tanggal).
 */
export function recordGardenReflection(db, userId, todayDateKey, nowIso) {
  const row = ensureGardenRow(db, userId, nowIso);
  const previousStatus = evaluateHealthStatus(row.last_reflection_date, todayDateKey);
  const recoveredFromWilt = previousStatus === 'wilted';

  let nextActiveDays = row.total_active_days;
  if (row.last_reflection_date !== todayDateKey) {
    nextActiveDays += 1;
  }
  const nextStage = computeGrowthStage(nextActiveDays);

  db.prepare(
    `UPDATE gardens
     SET total_active_days = ?,
         growth_stage = ?,
         health_status = 'healthy',
         last_reflection_date = ?,
         updated_at = ?
     WHERE user_id = ?`,
  ).run(nextActiveDays, nextStage, todayDateKey, nowIso, userId);

  const stageMeta = getStageMeta(nextStage);
  const weekly = buildWeeklyCheckIns(db, userId, todayDateKey);

  return {
    user_id: userId,
    total_active_days: nextActiveDays,
    growth_stage: nextStage,
    stage_name: stageMeta.name,
    next_stage_days: stageMeta.nextStageDays,
    health_status: 'healthy',
    recovered_from_wilt: recoveredFromWilt,
    last_reflection_date: todayDateKey,
    updated_at: nowIso,
    ...weekly,
  };
}
