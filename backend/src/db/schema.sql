-- Stillness Database Schema (SQLite — 7 Entitas SDD, Zero-PII)
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  alias_name TEXT NOT NULL,
  avatar_seed TEXT NOT NULL,
  accepted_disclaimer_at TEXT NOT NULL,
  created_at TEXT NOT NULL,
  last_active_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS prompts (
  id TEXT PRIMARY KEY,
  day_index INTEGER NOT NULL UNIQUE,
  topic TEXT NOT NULL,
  prompt_text TEXT NOT NULL,
  subtitle TEXT NOT NULL,
  options_json TEXT NOT NULL,
  is_active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS reflections (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  prompt_id TEXT NOT NULL REFERENCES prompts(id),
  client_request_id TEXT NOT NULL UNIQUE,
  selected_option_code TEXT,
  selected_option_label TEXT,
  content TEXT NOT NULL,
  mood_tag TEXT,
  visibility TEXT NOT NULL CHECK (visibility IN ('private', 'public_anonymous')),
  moderation_status TEXT NOT NULL DEFAULT 'active'
    CHECK (moderation_status IN ('active', 'hidden_under_review', 'deleted')),
  report_count INTEGER NOT NULL DEFAULT 0,
  reflection_date TEXT NOT NULL,
  created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_reflections_user_created
  ON reflections(user_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_reflections_wall_feed
  ON reflections(visibility, moderation_status, created_at DESC);

CREATE TABLE IF NOT EXISTS empathy_reactions (
  id TEXT PRIMARY KEY,
  reflection_id TEXT NOT NULL REFERENCES reflections(id) ON DELETE CASCADE,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  reaction_type TEXT NOT NULL CHECK (reaction_type IN ('relate', 'cheer', 'hug')),
  created_at TEXT NOT NULL,
  UNIQUE(reflection_id, user_id, reaction_type)
);

CREATE TABLE IF NOT EXISTS gardens (
  user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  total_active_days INTEGER NOT NULL DEFAULT 0,
  growth_stage INTEGER NOT NULL DEFAULT 1,
  health_status TEXT NOT NULL DEFAULT 'healthy'
    CHECK (health_status IN ('healthy', 'wilted')),
  last_reflection_date TEXT,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS reports (
  id TEXT PRIMARY KEY,
  reflection_id TEXT NOT NULL REFERENCES reflections(id) ON DELETE CASCADE,
  reporter_user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  reason TEXT NOT NULL CHECK (
    reason IN ('hate_or_profanity', 'pii_or_spam', 'triggering_or_harmful', 'other')
  ),
  created_at TEXT NOT NULL,
  UNIQUE(reflection_id, reporter_user_id)
);

CREATE TABLE IF NOT EXISTS crisis_resources (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  category TEXT NOT NULL,
  contact_type TEXT NOT NULL,
  contact_value TEXT NOT NULL,
  description TEXT NOT NULL,
  display_order INTEGER NOT NULL DEFAULT 0,
  is_active INTEGER NOT NULL DEFAULT 1,
  updated_at TEXT NOT NULL
);
