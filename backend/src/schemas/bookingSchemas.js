import { z } from 'zod';

export const bookingCreateSchema = z.object({
  organizerId: z.string().min(2),
  serviceId: z.string().min(2),
  eventType: z.string().min(2),
  eventDate: z.string().datetime(),
  eventAddress: z.string().min(5),
  notes: z.string().optional().default('')
});

export const bookingStatusSchema = z.object({
  bookingStatus: z.enum(['pending', 'confirmed', 'completed', 'cancelled']),
  paymentStatus: z.enum(['pending', 'paid', 'failed', 'refunded']).optional()
});
