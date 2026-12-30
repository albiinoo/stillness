import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { DatabaseSync } from 'node:sqlite';
import { CRISIS_RESOURCES_SEED, DAILY_PROMPTS_30 } from './seed_prompts.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const DEFAULT_DB_PATH = path.resolve(__dirname, '../../stillness.db');
const SCHEMA_PATH = path.resolve(__dirname, 'schema.sql');

const DATE_KEY_REGEX = /^\d{4}-\d{2}-\d{2}$/;
const MS_PER_DAY = 86_400_000;

export function isValidDateKey(dateStr) {
  if (typeof dateStr !== 'string' || !DATE_KEY_REGEX.test(dateStr)) {
    return false;
  }
  const [y, m, d] = dateStr.split('-').map(Number);
  const dt = new Date(Date.UTC(y, m - 1, d));
  return (
    dt.getUTCFullYear() === y &&
    dt.getUTCMonth() === m - 1 &&
    dt.getUTCDate() === d
  );
}

export function formatUtcDateKey(date = new Date()) {
  const y = String(date.getUTCFullYear()).padStart(4, '0');
  const m = String(date.getUTCMonth() + 1).padStart(2, '0');
  const d = String(date.getUTCDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

export function dateKeyToEpochDay(dateStr) {
  const [y, m, d] = dateStr.split('-').map(Number);
  return Math.floor(Date.UTC(y, m - 1, d) / MS_PER_DAY);
}

export function daysBetweenDateKeys(fromDateStr, toDateStr) {
  return dateKeyToEpochDay(toDateStr) - dateKeyToEpochDay(fromDateStr);
}

export function shiftDateKey(dateStr, deltaDays) {
  const [y, m, d] = dateStr.split('-').map(Number);
  const dt = new Date(Date.UTC(y, m - 1, d + deltaDays));
  return formatUtcDateKey(dt);
}

/**
 * Menghitung index rotasi deterministik 0..29 dari tanggal YYYY-MM-DD.
 * Rumus ini sama persis dengan Flutter DailyPromptRepository agar sinkron online/offline.
 */
export function getPromptDayIndex(dateStr, totalPrompts = 30) {
  const epochDay = dateKeyToEpochDay(dateStr);
  return ((epochDay % totalPrompts) + totalPrompts) % totalPrompts;
}

export function initDatabase(dbPath = process.env.DB_PATH || DEFAULT_DB_PATH) {
  if (dbPath !== ':memory:') {
    const dir = path.dirname(path.resolve(dbPath));
    fs.mkdirSync(dir, { recursive: true });
  }

  const db = new DatabaseSync(dbPath);
  const schemaSql = fs.readFileSync(SCHEMA_PATH, 'utf8');
  db.exec(schemaSql);

  seedPromptsAndResources(db);
  return db;
}

export function seedPromptsAndResources(db) {
  const nowIso = new Date().toISOString();

  const insertPrompt = db.prepare(`
    INSERT OR IGNORE INTO prompts (
      id, day_index, topic, prompt_text, subtitle, options_json, is_active, created_at
    ) VALUES (?, ?, ?, ?, ?, ?, 1, ?)
  `);

  const insertCrisis = db.prepare(`
    INSERT OR IGNORE INTO crisis_resources (
      id, title, category, contact_type, contact_value, description, display_order, is_active, updated_at
    ) VALUES (?, ?, ?, ?, ?, ?, ?, 1, ?)
  `);

  db.exec('BEGIN');
  try {
    for (const p of DAILY_PROMPTS_30) {
      const id = `prompt-day-${String(p.dayIndex + 1).padStart(2, '0')}`;
      insertPrompt.run(
        id,
        p.dayIndex,
        p.topic,
        p.question,
        p.subtitle,
        JSON.stringify(p.options),
        nowIso,
      );
    }

    for (const r of CRISIS_RESOURCES_SEED) {
      insertCrisis.run(
        r.id,
        r.title,
        r.category,
        r.contact_type,
        r.contact_value,
        r.description,
        r.display_order,
        nowIso,
      );
    }
    db.exec('COMMIT');
  } catch (err) {
    db.exec('ROLLBACK');
    throw err;
  }
}
