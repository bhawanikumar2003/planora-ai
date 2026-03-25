import { Router } from 'express';

import { createBooking, listMyBookings, listOrganizerBookings, updateBookingStatus } from '../controllers/bookingController.js';
import { requireAuth, requireRole } from '../middleware/auth.js';
import { validate } from '../middleware/validate.js';
import { bookingCreateSchema, bookingStatusSchema } from '../schemas/bookingSchemas.js';

const router = Router();

router.use(requireAuth);
router.post('/', requireRole('user'), validate(bookingCreateSchema), createBooking);
router.get('/me', requireRole('user'), listMyBookings);
router.get('/organizer', requireRole('organizer'), listOrganizerBookings);
router.patch('/:bookingId/status', requireRole('organizer', 'owner'), validate(bookingStatusSchema), updateBookingStatus);

export default router;
