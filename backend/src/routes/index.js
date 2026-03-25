import { Router } from 'express';

import aiRoutes from './aiRoutes.js';
import authRoutes from './authRoutes.js';
import bookingRoutes from './bookingRoutes.js';
import organizerRoutes from './organizerRoutes.js';
import ownerRoutes from './ownerRoutes.js';
import reviewRoutes from './reviewRoutes.js';
import userRoutes from './userRoutes.js';


const router = Router();

router.get('/health', (req, res) => {
  res.json({ ok: true, service: 'planora-backend' });
});

router.use('/auth', authRoutes);
router.use('/users', userRoutes);
router.use('/organizers', organizerRoutes);
router.use('/bookings', bookingRoutes);
router.use('/reviews', reviewRoutes);
router.use('/owner', ownerRoutes);
router.use('/ai', aiRoutes);

export default router;

