PRAGMA foreign_keys = ON;

CREATE TABLE providers (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  website_url TEXT,
  api_base_url TEXT,
  terms_url TEXT,
  sharing_status TEXT NOT NULL DEFAULT 'unreviewed'
    CHECK (sharing_status IN ('unreviewed', 'allowed', 'restricted', 'prohibited')),
  terms_reviewed_at TEXT,
  terms_notes TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE models (
  id TEXT PRIMARY KEY,
  provider_id TEXT NOT NULL REFERENCES providers(id),
  display_name TEXT NOT NULL,
  context_length INTEGER,
  input_modalities TEXT NOT NULL DEFAULT '["text"]',
  output_modalities TEXT NOT NULL DEFAULT '["text"]',
  enabled INTEGER NOT NULL DEFAULT 0 CHECK (enabled IN (0, 1)),
  catalogue_source TEXT,
  catalogue_checked_at TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX idx_models_provider ON models(provider_id);
CREATE INDEX idx_models_enabled ON models(enabled);

CREATE TABLE users (
  id TEXT PRIMARY KEY,
  email_normalized TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'member' CHECK (role IN ('member', 'admin')),
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'active', 'suspended', 'deleted')),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE contributed_keys (
  id TEXT PRIMARY KEY,
  owner_user_id TEXT NOT NULL REFERENCES users(id),
  provider_id TEXT NOT NULL REFERENCES providers(id),
  encrypted_secret TEXT NOT NULL,
  encryption_key_version TEXT NOT NULL,
  protection_mode TEXT NOT NULL CHECK (protection_mode IN ('free_quota', 'bounded_paid')),
  declared_rpm INTEGER,
  declared_tpm INTEGER,
  declared_tph INTEGER,
  declared_tpd INTEGER,
  verified_hard_spend_limit_minor INTEGER,
  currency TEXT,
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'active', 'paused', 'revoked', 'rejected')),
  last_verified_at TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  CHECK (declared_rpm IS NULL OR declared_rpm > 0),
  CHECK (declared_tpm IS NULL OR declared_tpm > 0),
  CHECK (declared_tph IS NULL OR declared_tph > 0),
  CHECK (declared_tpd IS NULL OR declared_tpd > 0)
);

CREATE INDEX idx_keys_owner ON contributed_keys(owner_user_id);
CREATE INDEX idx_keys_provider_status ON contributed_keys(provider_id, status);

CREATE TABLE key_model_access (
  key_id TEXT NOT NULL REFERENCES contributed_keys(id),
  model_id TEXT NOT NULL REFERENCES models(id),
  enabled INTEGER NOT NULL DEFAULT 0 CHECK (enabled IN (0, 1)),
  PRIMARY KEY (key_id, model_id)
);

CREATE TABLE usage_events (
  id TEXT PRIMARY KEY,
  user_id TEXT REFERENCES users(id),
  model_id TEXT NOT NULL REFERENCES models(id),
  key_id TEXT REFERENCES contributed_keys(id),
  request_id TEXT NOT NULL UNIQUE,
  input_tokens INTEGER NOT NULL DEFAULT 0,
  output_tokens INTEGER NOT NULL DEFAULT 0,
  latency_ms INTEGER,
  status TEXT NOT NULL,
  estimated_cost_minor INTEGER,
  currency TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX idx_usage_model_time ON usage_events(model_id, created_at);
CREATE INDEX idx_usage_user_time ON usage_events(user_id, created_at);

CREATE TABLE credit_accounts (
  user_id TEXT PRIMARY KEY REFERENCES users(id),
  balance INTEGER NOT NULL DEFAULT 0 CHECK (balance >= 0),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE credit_ledger (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id),
  amount INTEGER NOT NULL CHECK (amount <> 0),
  reason TEXT NOT NULL,
  reference_id TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX idx_ledger_user_time ON credit_ledger(user_id, created_at);

CREATE TABLE audit_events (
  id TEXT PRIMARY KEY,
  actor_user_id TEXT REFERENCES users(id),
  action TEXT NOT NULL,
  target_type TEXT,
  target_id TEXT,
  metadata_json TEXT NOT NULL DEFAULT '{}',
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX idx_audit_time ON audit_events(created_at);
