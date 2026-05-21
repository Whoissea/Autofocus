import { z } from 'zod';

export const scenarioStrategyTypeSchema = z.enum([
  'traditional_ira',
  'roth_ira',
  '401k',
  'tax_loss_harvesting',
  'hsa',
  '529_plan',
]);

export const createScenarioSchema = z.object({
  name: z.string().min(1).max(120),
  description: z.string().max(2000).optional(),
  strategies: z.array(
    z.object({
      strategyType: scenarioStrategyTypeSchema,
      parameters: z.record(z.union([z.number(), z.string(), z.boolean()])),
    }),
  ),
});
