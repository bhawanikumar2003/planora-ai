import { Router } from 'express';

import { createOrUpdateOrganizer, deleteOrganizer, getOrganizer, listOrganizers, verifyOrganizer } from '../controllers/organizerController.js';
import { requireAuth, requireRole } from '../middleware/auth.js';
import { validate } from '../middleware/validate.js';
import { organizerProfileSchema } from '../schemas/organizerSchemas.js';

const router = Router();

router.get('/', listOrganizers);
router.get('/:organizerId', getOrganizer);
router.post('/', requireAuth, requireRole('organizer'), validate(organizerProfileSchema), createOrUpdateOrganizer);
router.patch('/:organizerId/verify', requireAuth, requireRole('owner'), verifyOrganizer);
router.delete('/:organizerId', requireAuth, requireRole('owner'), deleteOrganizer);

export default router;
