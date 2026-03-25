import { z } from 'zod';

export const organizerProfileSchema = z.object({
  businessName: z.string().min(2),
  about: z.string().min(10),
  address: z.string().min(5),
  state: z.string().min(2),
  district: z.string().min(2),
  categories: z.array(z.string()).min(1),
  facilities: z.array(z.string()).default([]),
  gallery: z.array(z.string()).default([]),
  profileImage: z.string().optional().default(''),
  services: z.array(
    z.object({
      title: z.string().min(2),
      description: z.string().min(5),
      fullPrice: z.number().nonnegative(),
      advancePrice: z.number().nonnegative(),
      inclusions: z.array(z.string()).default([])
    })
  ).min(1)
});
