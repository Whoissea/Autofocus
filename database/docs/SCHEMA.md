# Pre-Trust Platform — Database Schema

PostgreSQL 15+ with `pgcrypto` and `uuid-ossp`. Apply via `database/migrations/001_initial_schema.sql`.

## Entity Relationship Overview

```mermaid
erDiagram
    users ||--o| clients : "role=client"
    users ||--o| cfps : "role=cfp"
    clients ||--o{ client_financial_goals : has
    clients ||--|| client_communication_preferences : has
    cfps ||--o{ advisor_disclosures : publishes
    clients ||--o{ matches : participates
    cfps ||--o{ matches : participates
    matches ||--|| match_score_snapshots : snapshots
    matches ||--o{ communications : contains
    clients ||--o{ linked_accounts : owns
    linked_accounts ||--o{ linked_account_balances : caches
    clients ||--o{ scenario_plans : owns
    scenario_plans ||--o{ scenario_strategies : contains
    compliance_logs }o--o| users : actor
    compliance_logs }o--o| matches : references
```

## Core Tables

| Table | Purpose | Compliance notes |
|-------|---------|------------------|
| `users` | Auth identity + RBAC role | Never store plaintext passwords; `email_hash` for lookup |
| `clients` | Retail client profile | PII in `*_enc` BYTEA columns (AES-256-GCM via KMS) |
| `cfps` | Advisor profile + CRD | `crd_number_enc`; fiduciary flag for Reg BI |
| `advisor_disclosures` | Disclosure Module | Form ADV Part 2, fees, conflicts; versioned |
| `matches` | Pre-Trust marketplace matches | Weighted scores: life_stage, goals, communication |
| `match_score_snapshots` | Immutable factor replay | JSONB frozen at match creation |
| `communications` | Advisor–client messages | `body_enc`; every send/read → `compliance_logs` |
| `compliance_logs` | Immutable audit archive | DB triggers block UPDATE/DELETE (FINRA 4511) |
| `linked_accounts` | Plaid view-only linking | **Only** `access_token_enc`; never bank credentials |
| `linked_account_balances` | Encrypted balance snapshots | Planning-only cache from Plaid |
| `scenario_plans` / `scenario_strategies` | Tax-advantaged modeling | IRA, 401k, tax-loss harvesting modules |

## RBAC

Roles on `users.role`: `client`, `cfp`, `admin`, `compliance_officer`. Row-level security is enabled on sensitive tables; application policies land in migration `002_rls_policies.sql` (next iteration).

## Encryption

- **At rest**: Application encrypts before INSERT into `*_enc` BYTEA columns; `encryption_key_id` on `linked_accounts` tracks KMS key version.
- **In transit**: TLS 1.2+ between mobile, API, and PostgreSQL.
- **Tokens**: Plaid `access_token` stored only in `access_token_enc`; `plaid_item_id` is the non-secret correlation id.

## ComplianceLogs

Append-only. Each advisor–client data exchange (messages, disclosures, bank link events, scenario shares) must insert a row with `event_type`, redacted `payload_json`, and `log_hash` (optional `prev_log_hash` chain).

## Pre-Trust Matching

`matches.pre_trust_score` = weighted composite of:

- `life_stage_score` — client `life_stage` vs CFP experience bands
- `goals_score` — overlap of `client_financial_goals` vs `cfps.specialties`
- `communication_score` — `client_communication_preferences.preferred_style` vs `cfps.communication_style`

`match_score_snapshots.factors_json` preserves inputs for regulatory replay.
