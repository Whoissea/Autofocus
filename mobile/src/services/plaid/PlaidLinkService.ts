import { BANK_LINK_CONSENT_VERSION, BANK_LINK_DISCLAIMER } from '../../constants/compliance';
import { plaidLinkCompleteSchema } from '../../schemas/bankLink';
import { apiFetch } from '../api/client';

/**
 * View-only Plaid Link flow — stores access token server-side only.
 * SEC Reg S-P: never persist bank credentials on device or backend.
 */
export class PlaidLinkService {
  async getLinkToken(clientId: string): Promise<{ linkToken: string }> {
    return apiFetch('/v1/plaid/link-token', {
      method: 'POST',
      body: JSON.stringify({ clientId }),
    });
  }

  async completeLink(publicToken: string, metadata: { institutionId?: string; institutionName?: string }) {
    const payload = plaidLinkCompleteSchema.parse({
      publicToken,
      consentVersion: BANK_LINK_CONSENT_VERSION,
      metadata,
    });
    return apiFetch('/v1/plaid/exchange', {
      method: 'POST',
      body: JSON.stringify(payload),
    });
  }

  static disclaimer(): string {
    return BANK_LINK_DISCLAIMER;
  }
}
