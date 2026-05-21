# Backend (Go)

Clean architecture: domain logic is independent of HTTP, PostgreSQL, and Plaid adapters.

## Layout

```
cmd/api/              Entry point
internal/
  domain/             Entities, value objects, repository interfaces
  usecase/            Application services (matching, compliance, plaid)
  adapter/
    http/             Chi/Gin handlers, Zod-validated request DTOs
    postgres/         Repository implementations
    plaid/            View-only bank linking (tokens only)
    crypto/           Envelope encryption (KMS)
  config/             Environment configuration
pkg/                  Shared utilities (validation helpers, errors)
migrations/           Symlink or copy of ../../database/migrations
```

## Run locally

```bash
cd backend
cp .env.example .env
go run ./cmd/api
```
