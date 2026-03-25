import { z } from 'zod';

export const reviewCreateSchema = z.object({
  bookingId: z.string().min(2),
  organizerId: z.string().min(2),
  rating: z.number().int().min(1).max(5),
  comment: z.string().optional().default('')
});
