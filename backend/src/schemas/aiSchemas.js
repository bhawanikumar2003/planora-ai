import { z } from 'zod';

export const aiChatSchema = z.object({
  role: z.enum(['user', 'organizer']).optional(),
  profile: z.object({
    assistantName: z.string().min(1).max(40).optional(),
    tone: z.string().optional(),
    style: z.string().optional(),
    primaryGoal: z.string().optional(),
    likesShortReplies: z.boolean().optional(),
    feedbackScore: z.number().optional(),
  }).optional(),
  messages: z.array(
    z.object({
      role: z.enum(['user', 'assistant']),
      content: z.string().min(1).max(4000)
    })
  ).min(1).max(24)
});
