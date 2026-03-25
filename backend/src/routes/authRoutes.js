import { Router } from 'express';

import { login, ownerLogin, refreshToken, signup } from '../controllers/authController.js';
import { validate } from '../middleware/validate.js';
import { loginSchema, ownerLoginSchema, signupSchema } from '../schemas/authSchemas.js';

const router = Router();

router.post('/signup', validate(signupSchema), signup);
router.post('/login', validate(loginSchema), login);
router.post('/owner-login', validate(ownerLoginSchema), ownerLogin);
router.post('/refresh', refreshToken);

export default router;
