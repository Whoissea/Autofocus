import { z } from 'zod';

export const plaidLinkTokenRequestSchema = z.object({
  clientId: z.string().uuid(),
});

export const plaidLinkCompleteSchema = z.object({
  publicToken: z.string().min(1),
  consentVersion: z.literal('bank_link_view_only_v1'),
  metadata: z.object({
    institutionId: z.string().optional(),
    institutionName: z.string().optional(),
  }),
});

export const linkedAccountResponseSchema = z.object({
  id: z.string().uuid(),
  institutionName: z.string(),
  status: z.enum(['pending', 'linked', 'error', 'revoked', 'expired']),
  viewOnly: z.literal(true),
});
