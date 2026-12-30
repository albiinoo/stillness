-- Stillness Database Schema (PostgreSQL Production Migration — 7 Entitas SDD, Zero-PII)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  alias_name VARCHAR(32) NOT NULL,
  avatar_seed VARCHAR(32) NOT NULL,
  accepted_disclaimer_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_active_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS prompts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  day_index SMALLINT NOT NULL UNIQUE,
  topic VARCHAR(32) NOT NULL,
  prompt_text TEXT NOT NULL,
  subtitle TEXT NOT NULL,
  options_json JSONB NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS reflections (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  prompt_id UUID NOT NULL REFERENCES prompts(id),
  client_request_id UUID NOT NULL UNIQUE,
  selected_option_code VARCHAR(4),
  selected_option_label TEXT,
  content TEXT NOT NULL CHECK (char_length(content) BETWEEN 1 AND 400),
  mood_tag VARCHAR(24),
  visibility VARCHAR(24) NOT NULL CHECK (visibility IN ('private', 'public_anonymous')),
  moderation_status VARCHAR(24) NOT NULL DEFAULT 'active'
    CHECK (moderation_status IN ('active', 'hidden_under_review', 'deleted')),
  report_count INTEGER NOT NULL DEFAULT 0,
  reflection_date DATE NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_reflections_user_created
  ON reflections(user_id, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_reflections_wall_feed
  ON reflections(visibility, moderation_status, created_at DESC);

CREATE TABLE IF NOT EXISTS empathy_reactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reflection_id UUID NOT NULL REFERENCES reflections(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  reaction_type VARCHAR(16) NOT NULL CHECK (reaction_type IN ('relate', 'cheer', 'hug')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(reflection_id, user_id, reaction_type)
);

CREATE TABLE IF NOT EXISTS gardens (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  total_active_days INTEGER NOT NULL DEFAULT 0,
  growth_stage SMALLINT NOT NULL DEFAULT 1,
  health_status VARCHAR(16) NOT NULL DEFAULT 'healthy'
    CHECK (health_status IN ('healthy', 'wilted')),
  last_reflection_date DATE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS reports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reflection_id UUID NOT NULL REFERENCES reflections(id) ON DELETE CASCADE,
  reporter_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  reason VARCHAR(32) NOT NULL CHECK (
    reason IN ('hate_or_profanity', 'pii_or_spam', 'triggering_or_harmful', 'other')
  ),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(reflection_id, reporter_user_id)
);

CREATE TABLE IF NOT EXISTS crisis_resources (
  id VARCHAR(40) PRIMARY KEY,
  title VARCHAR(120) NOT NULL,
  category VARCHAR(32) NOT NULL,
  contact_type VARCHAR(24) NOT NULL,
  contact_value TEXT NOT NULL,
  description TEXT NOT NULL,
  display_order INTEGER NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
