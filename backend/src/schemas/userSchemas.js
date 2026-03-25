import { z } from 'zod';

export const updateMeSchema = z.object({
  name: z.string().min(2).optional(),
  phone: z.string().min(10).optional(),
  state: z.string().min(2).optional(),
  district: z.string().min(2).optional(),
  profileImage: z.string().optional()
}).refine((value) => Object.keys(value).length > 0, {
  message: 'At least one field is required'
});
