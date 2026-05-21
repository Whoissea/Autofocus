-- Pre-Trust Platform — Initial PostgreSQL Schema
-- Compliance: FINRA Rule 4511 (books/records), SEC Reg S-P (privacy), Reg BI (disclosures)
-- All financial PII stored as application-layer ciphertext (AES-256-GCM); TLS required in transit.

BEGIN;

-- ---------------------------------------------------------------------------
-- Extensions & enums
-- ---------------------------------------------------------------------------

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TYPE user_role AS ENUM ('client', 'cfp', 'admin', 'compliance_officer');
CREATE TYPE account_status AS ENUM ('pending_verification', 'active', 'suspended', 'closed');
CREATE TYPE life_stage AS ENUM (
  'early_career',
  'mid_career',
  'pre_retirement',
  'retirement',
  'legacy_planning'
);
CREATE TYPE communication_style AS ENUM (
  'direct_analytical',
  'collaborative_educational',
  'relationship_focused',
  'hands_off_periodic'
);
CREATE TYPE financial_goal AS ENUM (
  'retirement',
  'tax_optimization',
  'education_funding',
  'estate_planning',
  'debt_reduction',
  'wealth_preservation',
  'business_succession'
);
CREATE TYPE match_status AS ENUM (
  'proposed',
  'client_accepted',
  'cfp_accepted',
  'active',
  'declined',
  'terminated'
);
CREATE TYPE compliance_event_type AS ENUM (
  'match_created',
  'match_status_changed',
  'message_sent',
  'message_read',
  'disclosure_viewed',
  'disclosure_acknowledged',
  'bank_link_initiated',
  'bank_link_completed',
  'bank_link_revoked',
  'scenario_created',
  'scenario_shared',
  'profile_updated',
  'login',
  'logout',
  'data_export_requested'
);
CREATE TYPE linked_account_provider AS ENUM ('plaid');
CREATE TYPE linked_account_status AS ENUM (
  'pending',
  'linked',
  'error',
  'revoked',
  'expired'
);
CREATE TYPE disclosure_category AS ENUM (
  'form_adv_part2',
  'fee_schedule',
  'conflicts_of_interest',
  'fiduciary_status',
  'disciplinary_history',
  'compensation_model',
  'custody_disclosure'
);
CREATE TYPE scenario_strategy_type AS ENUM (
  'traditional_ira',
  'roth_ira',
  '401k',
  'tax_loss_harvesting',
  'hsa',
  '529_plan'
);

-- ---------------------------------------------------------------------------
-- Identity & RBAC (Clients vs CFPs share users; role enforced at app + RLS)
-- ---------------------------------------------------------------------------

CREATE TABLE users (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  email           TEXT NOT NULL,
  email_hash      BYTEA NOT NULL, -- SHA-256 for lookup without storing plaintext email in indexes
  password_hash   TEXT,             -- nullable when SSO-only; never store plaintext passwords
  role            user_role NOT NULL,
  status          account_status NOT NULL DEFAULT 'pending_verification',
  mfa_enabled     BOOLEAN NOT NULL DEFAULT FALSE,
  last_login_at   TIMESTAMPTZ,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT users_email_hash_unique UNIQUE (email_hash),
  CONSTRAINT users_role_check CHECK (role IN ('client', 'cfp', 'admin', 'compliance_officer'))
);

CREATE INDEX idx_users_role ON users (role);
CREATE INDEX idx_users_status ON users (status);

-- Retail clients seeking CFP matching
CREATE TABLE clients (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id         UUID NOT NULL UNIQUE REFERENCES users (id) ON DELETE RESTRICT,
  display_name_enc BYTEA NOT NULL,  -- AES-256-GCM ciphertext; key from KMS
  date_of_birth_enc BYTEA,          -- optional; encrypted DOB for life-stage validation
  life_stage      life_stage NOT NULL,
  risk_tolerance  SMALLINT CHECK (risk_tolerance BETWEEN 1 AND 10),
  annual_income_range_enc BYTEA,    -- encrypted bracket, not exact income
  net_worth_range_enc BYTEA,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_clients_life_stage ON clients (life_stage);

-- Client financial goals (many-to-many for matching weights)
CREATE TABLE client_financial_goals (
  client_id       UUID NOT NULL REFERENCES clients (id) ON DELETE CASCADE,
  goal            financial_goal NOT NULL,
  priority        SMALLINT NOT NULL DEFAULT 1 CHECK (priority BETWEEN 1 AND 5),
  PRIMARY KEY (client_id, goal)
);

CREATE TABLE client_communication_preferences (
  client_id           UUID PRIMARY KEY REFERENCES clients (id) ON DELETE CASCADE,
  preferred_style     communication_style NOT NULL,
  meeting_frequency     TEXT, -- e.g. 'monthly', 'quarterly'
  digital_only          BOOLEAN NOT NULL DEFAULT TRUE
);

-- Certified Financial Planner professionals
CREATE TABLE cfps (
  id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id             UUID NOT NULL UNIQUE REFERENCES users (id) ON DELETE RESTRICT,
  crd_number_enc      BYTEA NOT NULL,       -- FINRA CRD; encrypted at rest
  display_name_enc    BYTEA NOT NULL,
  firm_name_enc       BYTEA,
  years_experience    SMALLINT NOT NULL CHECK (years_experience >= 0),
  communication_style communication_style NOT NULL,
  specialties         financial_goal[] NOT NULL DEFAULT '{}',
  aum_range_enc       BYTEA,                -- encrypted AUM bracket for matching
  is_fiduciary        BOOLEAN NOT NULL DEFAULT TRUE,
  verification_status account_status NOT NULL DEFAULT 'pending_verification',
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_cfps_verification ON cfps (verification_status);
CREATE INDEX idx_cfps_communication_style ON cfps (communication_style);

-- Disclosure Module — transparent advisor profiles (Reg BI / Form ADV)
CREATE TABLE advisor_disclosures (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  cfp_id          UUID NOT NULL REFERENCES cfps (id) ON DELETE RESTRICT,
  category        disclosure_category NOT NULL,
  title           TEXT NOT NULL,
  summary         TEXT NOT NULL,
  document_url    TEXT,           -- signed URL to ADV Part 2 PDF in object storage
  document_hash   TEXT,           -- SHA-256 of published document for integrity
  effective_date  DATE NOT NULL,
  superseded_at   TIMESTAMPTZ,
  version         INTEGER NOT NULL DEFAULT 1,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT advisor_disclosures_cfp_category_version UNIQUE (cfp_id, category, version)
);

CREATE INDEX idx_advisor_disclosures_cfp ON advisor_disclosures (cfp_id) WHERE superseded_at IS NULL;

-- ---------------------------------------------------------------------------
-- Pre-Trust weighted matching
-- ---------------------------------------------------------------------------

CREATE TABLE matches (
  id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  client_id           UUID NOT NULL REFERENCES clients (id) ON DELETE RESTRICT,
  cfp_id              UUID NOT NULL REFERENCES cfps (id) ON DELETE RESTRICT,
  status              match_status NOT NULL DEFAULT 'proposed',
  pre_trust_score     NUMERIC(5, 4) NOT NULL CHECK (pre_trust_score BETWEEN 0 AND 1),
  life_stage_score    NUMERIC(5, 4) NOT NULL,
  goals_score         NUMERIC(5, 4) NOT NULL,
  communication_score NUMERIC(5, 4) NOT NULL,
  algorithm_version   TEXT NOT NULL DEFAULT 'pre_trust_v1',
  client_accepted_at  TIMESTAMPTZ,
  cfp_accepted_at     TIMESTAMPTZ,
  terminated_at       TIMESTAMPTZ,
  termination_reason  TEXT,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT matches_client_cfp_unique UNIQUE (client_id, cfp_id)
);

CREATE INDEX idx_matches_client_status ON matches (client_id, status);
CREATE INDEX idx_matches_cfp_status ON matches (cfp_id, status);
CREATE INDEX idx_matches_pre_trust_score ON matches (pre_trust_score DESC);

-- Immutable audit trail factor breakdown at match creation time
CREATE TABLE match_score_snapshots (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  match_id        UUID NOT NULL UNIQUE REFERENCES matches (id) ON DELETE RESTRICT,
  factors_json    JSONB NOT NULL,  -- frozen weights & inputs for regulatory replay
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ---------------------------------------------------------------------------
-- Advisor–client communications (content encrypted; logged to ComplianceLogs)
-- ---------------------------------------------------------------------------

CREATE TABLE communications (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  match_id        UUID NOT NULL REFERENCES matches (id) ON DELETE RESTRICT,
  sender_user_id  UUID NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
  body_enc        BYTEA NOT NULL,
  content_hash    TEXT NOT NULL,   -- integrity check on ciphertext
  sent_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  read_at         TIMESTAMPTZ
);

CREATE INDEX idx_communications_match ON communications (match_id, sent_at);

-- ---------------------------------------------------------------------------
-- ComplianceLogs — immutable archive (FINRA 4511 / SEC books-and-records)
-- ---------------------------------------------------------------------------

CREATE TABLE compliance_logs (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  event_type      compliance_event_type NOT NULL,
  actor_user_id   UUID REFERENCES users (id) ON DELETE SET NULL,
  client_id       UUID REFERENCES clients (id) ON DELETE SET NULL,
  cfp_id          UUID REFERENCES cfps (id) ON DELETE SET NULL,
  match_id        UUID REFERENCES matches (id) ON DELETE SET NULL,
  resource_type   TEXT,            -- e.g. 'communication', 'linked_account', 'disclosure'
  resource_id     UUID,
  ip_address_hash BYTEA,           -- hashed IP; never store raw IP in plaintext
  user_agent_hash BYTEA,
  payload_json    JSONB NOT NULL DEFAULT '{}', -- redacted metadata only; no raw financial data
  prev_log_hash   TEXT,            -- optional hash-chain for tamper evidence
  log_hash        TEXT NOT NULL,   -- SHA-256(canonical row) computed by application
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_compliance_logs_event_type ON compliance_logs (event_type, created_at DESC);
CREATE INDEX idx_compliance_logs_match ON compliance_logs (match_id, created_at DESC);
CREATE INDEX idx_compliance_logs_client ON compliance_logs (client_id, created_at DESC);
CREATE INDEX idx_compliance_logs_cfp ON compliance_logs (cfp_id, created_at DESC);

-- Immutability: prohibit UPDATE and DELETE on compliance_logs
CREATE OR REPLACE FUNCTION compliance_logs_deny_mutation()
RETURNS TRIGGER AS $$
BEGIN
  RAISE EXCEPTION 'compliance_logs is immutable per FINRA 4511 recordkeeping requirements';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_compliance_logs_no_update
  BEFORE UPDATE ON compliance_logs
  FOR EACH ROW EXECUTE FUNCTION compliance_logs_deny_mutation();

CREATE TRIGGER trg_compliance_logs_no_delete
  BEFORE DELETE ON compliance_logs
  FOR EACH ROW EXECUTE FUNCTION compliance_logs_deny_mutation();

-- ---------------------------------------------------------------------------
-- Bank linking — Plaid view-only; store access tokens only (never credentials)
-- ---------------------------------------------------------------------------

CREATE TABLE linked_accounts (
  id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  client_id           UUID NOT NULL REFERENCES clients (id) ON DELETE RESTRICT,
  provider            linked_account_provider NOT NULL DEFAULT 'plaid',
  plaid_item_id       TEXT NOT NULL,           -- Plaid item_id (non-secret identifier)
  access_token_enc    BYTEA NOT NULL,          -- AES-256-GCM encrypted Plaid access_token
  encryption_key_id   TEXT NOT NULL,           -- KMS key version used for envelope encryption
  institution_name    TEXT,
  institution_id      TEXT,
  status              linked_account_status NOT NULL DEFAULT 'pending',
  view_only           BOOLEAN NOT NULL DEFAULT TRUE, -- planning-only; no payment initiation
  consent_given_at    TIMESTAMPTZ NOT NULL,
  consent_version     TEXT NOT NULL,           -- UI disclaimer version acknowledged
  last_synced_at      TIMESTAMPTZ,
  revoked_at          TIMESTAMPTZ,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT linked_accounts_plaid_item_unique UNIQUE (plaid_item_id)
);

CREATE INDEX idx_linked_accounts_client ON linked_accounts (client_id) WHERE revoked_at IS NULL;

-- Cached account metadata from Plaid (balances encrypted; no credentials)
CREATE TABLE linked_account_balances (
  id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  linked_account_id   UUID NOT NULL REFERENCES linked_accounts (id) ON DELETE CASCADE,
  plaid_account_id    TEXT NOT NULL,
  account_name_enc    BYTEA,
  account_type        TEXT NOT NULL,           -- depository, investment, etc.
  balance_enc         BYTEA NOT NULL,          -- encrypted current balance
  currency_code       CHAR(3) NOT NULL DEFAULT 'USD',
  as_of               TIMESTAMPTZ NOT NULL,
  created_at          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT linked_account_balances_unique_snapshot UNIQUE (linked_account_id, plaid_account_id, as_of)
);

-- ---------------------------------------------------------------------------
-- Scenario Planner — modular tax-advantaged strategy modeling
-- ---------------------------------------------------------------------------

CREATE TABLE scenario_plans (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  client_id       UUID NOT NULL REFERENCES clients (id) ON DELETE RESTRICT,
  match_id        UUID REFERENCES matches (id) ON DELETE SET NULL,
  name            TEXT NOT NULL,
  description     TEXT,
  created_by_user_id UUID NOT NULL REFERENCES users (id) ON DELETE RESTRICT,
  is_shared_with_cfp BOOLEAN NOT NULL DEFAULT FALSE,
  assumptions_enc BYTEA,           -- encrypted JSON assumptions (income, tax bracket)
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE scenario_strategies (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  scenario_id     UUID NOT NULL REFERENCES scenario_plans (id) ON DELETE CASCADE,
  strategy_type   scenario_strategy_type NOT NULL,
  parameters_enc  BYTEA NOT NULL,  -- encrypted strategy inputs (contribution limits, etc.)
  projected_outcome_enc BYTEA,       -- encrypted model output
  sort_order      SMALLINT NOT NULL DEFAULT 0,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_scenario_plans_client ON scenario_plans (client_id);

-- ---------------------------------------------------------------------------
-- Row-level security stubs (enable per-role policies in migration 002)
-- ---------------------------------------------------------------------------

ALTER TABLE clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE cfps ENABLE ROW LEVEL SECURITY;
ALTER TABLE matches ENABLE ROW LEVEL SECURITY;
ALTER TABLE communications ENABLE ROW LEVEL SECURITY;
ALTER TABLE linked_accounts ENABLE ROW LEVEL SECURITY;
ALTER TABLE compliance_logs ENABLE ROW LEVEL SECURITY;

-- ---------------------------------------------------------------------------
-- updated_at triggers
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated_at BEFORE UPDATE ON users
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_clients_updated_at BEFORE UPDATE ON clients
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_cfps_updated_at BEFORE UPDATE ON cfps
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_matches_updated_at BEFORE UPDATE ON matches
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_linked_accounts_updated_at BEFORE UPDATE ON linked_accounts
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER trg_scenario_plans_updated_at BEFORE UPDATE ON scenario_plans
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

COMMIT;
