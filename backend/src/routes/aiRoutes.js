import { Router } from 'express';

import { chat } from '../controllers/aiController.js';
import { requireAuth, requireRole } from '../middleware/auth.js';
import { validate } from '../middleware/validate.js';
import { aiChatSchema } from '../schemas/aiSchemas.js';

const router = Router();

router.use(requireAuth, requireRole('user', 'organizer'));
router.post('/chat', validate(aiChatSchema), chat);

export default router;



