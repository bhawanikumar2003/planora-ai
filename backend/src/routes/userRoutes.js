import { Router } from 'express';

import { me, updateMe } from '../controllers/userController.js';
import { requireAuth } from '../middleware/auth.js';
import { validate } from '../middleware/validate.js';
import { updateMeSchema } from '../schemas/userSchemas.js';

const router = Router();

router.use(requireAuth);
router.get('/me', me);
router.patch('/me', validate(updateMeSchema), updateMe);

export default router;
