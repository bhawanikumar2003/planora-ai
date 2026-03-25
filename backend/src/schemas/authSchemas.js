import { z } from 'zod';

export const signupSchema = z.object({
  role: z.enum(['user', 'organizer']),
  name: z.string().min(2),
  email: z.string().email(),
  phone: z.string().min(10),
  password: z.string().min(6),
  state: z.string().min(2),
  district: z.string().min(2)
});

export const loginSchema = z.object({
  role: z.enum(['user', 'organizer']),
  email: z.string().email(),
  password: z.string().min(6)
});

export const ownerLoginSchema = z.object({
  passcode: z.string().min(4)
});
