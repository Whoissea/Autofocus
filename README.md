# Pre-Trust Platform

High-compliance fintech marketplace connecting retail clients with CFP professionals.

## Stack

| Layer | Technology |
|-------|------------|
| Mobile | React Native + TypeScript |
| API | Go 1.22+ |
| Database | PostgreSQL 15+ |
| Bank linking | Plaid (view-only, planning) |
| API validation | Zod schemas shared via OpenAPI/codegen |

## Repository layout

```
pre-trust-platform/
├── .cursorrules          # Cursor compliance guardrails
├── backend/              # Go clean architecture
├── mobile/               # React Native app
├── database/
│   ├── migrations/       # SQL migrations
│   └── docs/             # Schema documentation
└── docs/                 # Architecture & compliance runbooks
```

## Getting started

1. Apply schema: `psql $DATABASE_URL -f database/migrations/001_initial_schema.sql`
2. Backend: see `backend/README.md`
3. Mobile: see `mobile/README.md`

## Iterative build order

1. Schema + directory structure (this commit)
2. Plaid integration service (`backend/internal/adapter/plaid/`)
3. Compliance logging middleware
4. Pre-Trust matching use case
5. Disclosure module API
6. Scenario Planner UI
