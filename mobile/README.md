# Mobile (React Native + TypeScript)

## Layout

```
src/
  app/                 Navigation shell, providers, theme
  features/
    auth/              Client vs CFP login flows
    marketplace/       Pre-Trust matching & advisor discovery
    disclosures/       Reg BI disclosure viewer + acknowledgements
    bankLink/          Plaid Link (view-only) + disclaimers
    scenarioPlanner/   IRA, 401k, tax-loss harvesting modules
    messaging/         Advisor–client secure messaging
  components/          Shared UI (disclaimers, encrypted display)
  services/            API client, Plaid SDK wrapper
  schemas/             Zod validation (mirrors API contracts)
  types/               Domain TypeScript types
  hooks/               useAuth, useCompliance, usePlaidLink
  constants/           Compliance copy, consent versions
```

## Initialize app (next step)

```bash
cd mobile
npx @react-native-community/cli init PreTrust --directory . --skip-install
npm install zod react-native-plaid-link-sdk @tanstack/react-query
```
