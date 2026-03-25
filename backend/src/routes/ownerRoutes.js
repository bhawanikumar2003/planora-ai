import { Router } from 'express';

import { dashboard, listBookings, listOrganizers, listUsers, toggleUserBlock } from '../controllers/ownerController.js';
import { requireAuth, requireRole } from '../middleware/auth.js';

const router = Router();

router.use(requireAuth, requireRole('owner'));
router.get('/dashboard', dashboard);
router.get('/users', listUsers);
router.get('/organizers', listOrganizers);
router.get('/bookings', listBookings);
router.patch('/users/:userId/block', toggleUserBlock);

export default router;
