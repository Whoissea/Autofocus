/** Reg BI / planning disclaimer — shown on bank link and balance views */
export const COMPLIANCE_BANNER =
  'View-only access for financial planning. Not for payments or trading. Not FDIC insured.';

export const BANK_LINK_CONSENT_VERSION = 'bank_link_view_only_v1';

export const BANK_LINK_DISCLAIMER = [
  'You authorize read-only access to account balances and holdings for planning purposes.',
  'We never store your bank login credentials—only a secure API token from our linking partner.',
  'You may revoke access at any time from Settings → Linked Accounts.',
].join('\n\n');
