import { z } from 'zod';

export const disclosureSchema = z.object({
  id: z.string().uuid(),
  cfpId: z.string().uuid(),
  category: z.enum([
    'form_adv_part2',
    'fee_schedule',
    'conflicts_of_interest',
    'fiduciary_status',
    'disciplinary_history',
    'compensation_model',
    'custody_disclosure',
  ]),
  title: z.string().min(1),
  summary: z.string().min(1),
  documentUrl: z.string().url().optional(),
  effectiveDate: z.string().date(),
});

export const acknowledgeDisclosureSchema = z.object({
  disclosureId: z.string().uuid(),
  acknowledgedAt: z.string().datetime(),
});
