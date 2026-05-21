# Architecture — Pre-Trust Platform

## Layered backend (Go)

```
HTTP (Zod-validated DTOs via JSON) → Use Cases → Domain ← Repositories (Postgres, Plaid)
```

- **Domain** (`internal/domain/`): entities and repository interfaces; no SQL or HTTP imports.
- **Use cases** (`internal/usecase/`): Pre-Trust matching, compliance logging, scenario sharing.
- **Adapters** (`internal/adapter/`): postgres, plaid, crypto envelope, HTTP middleware (RBAC + compliance).

## Security & compliance matrix

| Requirement | Implementation |
|-------------|----------------|
| RBAC | `users.role`; middleware `RequireRole`; RLS enabled (policies in migration 002) |
| Encrypt at rest | `*_enc` BYTEA + `Envelope` (KMS key id on `linked_accounts`) |
| Encrypt in transit | TLS termination at API gateway / load balancer |
| Immutable logs | `compliance_logs` + DB triggers denying UPDATE/DELETE |
| Bank credentials | Never stored; Plaid `access_token_enc` only |
| View-only banking | `linked_accounts.view_only = TRUE` + mobile disclaimers |
| Reg BI disclosures | `advisor_disclosures` versioned table + acknowledgement events in logs |

## Pre-Trust matching flow

1. Client completes profile (life stage, goals, communication preference).
2. API scores eligible CFPs via `usecase/matching/pre_trust.go`.
3. Top matches persisted to `matches` + `match_score_snapshots`.
4. `compliance_logs` records `match_created` with redacted `payload_json`.

## Next iterative builds

1. `backend/internal/adapter/plaid/` — link token, exchange, revoke
2. Postgres repositories + compliance logger implementation
3. OpenAPI + shared Zod package for Go handler validation
4. React Navigation wiring for feature modules
