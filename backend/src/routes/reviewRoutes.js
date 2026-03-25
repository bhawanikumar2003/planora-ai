import { Router } from 'express';

import { createReview } from '../controllers/reviewController.js';
import { requireAuth, requireRole } from '../middleware/auth.js';
import { validate } from '../middleware/validate.js';
import { reviewCreateSchema } from '../schemas/reviewSchemas.js';

const router = Router();

router.post('/', requireAuth, requireRole('user'), validate(reviewCreateSchema), createReview);

export default router;
