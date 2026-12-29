-- =============================================================================
-- Inicialización de PostgreSQL para Prototipo Bot WhatsApp — CETPRO CREAR
-- Se ejecuta automáticamente al crear el volumen por primera vez.
-- =============================================================================

-- 1. Bases de datos separadas para evitar colisiones de esquemas/migraciones
CREATE DATABASE evolution;
CREATE DATABASE n8n;

-- 2. Tablas de auditoría QA y control de derivaciones en la DB principal (cetpro_bot)
--    (La tabla `n8n_chat_histories` la crea automáticamente el nodo Postgres Chat Memory)

CREATE TABLE IF NOT EXISTS human_handoffs (
    id              BIGSERIAL PRIMARY KEY,
    phone           VARCHAR(32) NOT NULL,
    prospect_name   VARCHAR(120),
    reason          VARCHAR(120) NOT NULL,
    summary         TEXT,
    activated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at      TIMESTAMPTZ NOT NULL DEFAULT (NOW() + INTERVAL '12 hours'),
    resolved        BOOLEAN NOT NULL DEFAULT FALSE,
    resolved_at     TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_human_handoffs_phone_active
    ON human_handoffs (phone, resolved, expires_at DESC);

CREATE TABLE IF NOT EXISTS qa_event_logs (
    id              BIGSERIAL PRIMARY KEY,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    phone           VARCHAR(32),
    message_type    VARCHAR(32),          -- text, audio, image, ignored
    decision        VARCHAR(64) NOT NULL, -- allowed, blocked_whitelist, blocked_group, bot_echo_ignored, human_mode_activated, human_mode_active, audio_too_long, ai_replied, handoff_triggered
    details         JSONB DEFAULT '{}'::jsonb
);

CREATE INDEX IF NOT EXISTS idx_qa_event_logs_created
    ON qa_event_logs (created_at DESC);
