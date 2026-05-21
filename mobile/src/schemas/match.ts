import { z } from 'zod';

/** Zod schemas for API request/response validation (strict input validation). */

export const lifeStageSchema = z.enum([
  'early_career',
  'mid_career',
  'pre_retirement',
  'retirement',
  'legacy_planning',
]);

export const communicationStyleSchema = z.enum([
  'direct_analytical',
  'collaborative_educational',
  'relationship_focused',
  'hands_off_periodic',
]);

export const createMatchRequestSchema = z.object({
  clientId: z.string().uuid(),
  cfpId: z.string().uuid(),
});

export const matchResponseSchema = z.object({
  id: z.string().uuid(),
  clientId: z.string().uuid(),
  cfpId: z.string().uuid(),
  status: z.enum([
    'proposed',
    'client_accepted',
    'cfp_accepted',
    'active',
    'declined',
    'terminated',
  ]),
  preTrustScore: z.number().min(0).max(1),
  lifeStageScore: z.number().min(0).max(1),
  goalsScore: z.number().min(0).max(1),
  communicationScore: z.number().min(0).max(1),
});

export type MatchResponse = z.infer<typeof matchResponseSchema>;
