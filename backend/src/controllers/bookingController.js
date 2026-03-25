import mongoose from 'mongoose';

import { Booking } from '../models/Booking.js';
import { OrganizerProfile } from '../models/OrganizerProfile.js';
import { User } from '../models/User.js';

function bookingDto(booking, user = null, organizer = null, serviceTitle = '') {
  return {
    id: booking._id.toString(),
    userId: user?._id?.toString() || booking.userId.toString(),
    userName: user?.name || '',
    userPhone: user?.phone || '',
    organizerId: organizer?._id?.toString() || booking.organizerId.toString(),
    organizerName: organizer?.businessName || '',
    serviceTitle,
    eventType: booking.eventType,
    eventDate: booking.eventDate,
    eventAddress: booking.eventAddress,
    advancePaid: booking.advancePaid,
    fullBudget: booking.totalPrice,
    notes: booking.notes,
    createdAt: booking.createdAt,
    status: booking.bookingStatus
  };
}

export async function createBooking(req, res, next) {
  try {
    const user = await User.findById(req.auth.sub);
    if (!user || user.role !== 'user') {
      return res.status(403).json({ message: 'User access required' });
    }

    const { organizerId, serviceId, eventType, eventDate, eventAddress, notes } = req.validatedBody;
    const organizer = await OrganizerProfile.findById(organizerId);
    if (!organizer) {
      return res.status(404).json({ message: 'Organizer not found' });
    }

    const service = organizer.services.id(serviceId);
    if (!service) {
      return res.status(404).json({ message: 'Service not found' });
    }

    const booking = await Booking.create({
      userId: user._id,
      organizerId: organizer._id,
      serviceId: new mongoose.Types.ObjectId(serviceId),
      eventType,
      eventDate: new Date(eventDate),
      eventAddress,
      notes,
      advancePaid: service.advancePrice,
      totalPrice: service.fullPrice,
      paymentStatus: 'paid',
      bookingStatus: 'confirmed'
    });

    return res.status(201).json(bookingDto(booking, user.toObject(), organizer.toObject(), service.title));
  } catch (error) {
    return next(error);
  }
}

async function hydrateBookings(bookings) {
  const userIds = [...new Set(bookings.map((item) => item.userId.toString()))];
  const organizerIds = [...new Set(bookings.map((item) => item.organizerId.toString()))];
  const users = await User.find({ _id: { $in: userIds } }).lean();
  const organizers = await OrganizerProfile.find({ _id: { $in: organizerIds } }).lean();
  const userMap = new Map(users.map((item) => [item._id.toString(), item]));
  const organizerMap = new Map(organizers.map((item) => [item._id.toString(), item]));
  return bookings.map((booking) => {
    const organizer = organizerMap.get(booking.organizerId.toString());
    const service = organizer?.services?.find((item) => item._id.toString() === booking.serviceId.toString());
    return bookingDto(booking, userMap.get(booking.userId.toString()), organizer, service?.title || 'Service');
  });
}

export async function listMyBookings(req, res, next) {
  try {
    const bookings = await Booking.find({ userId: req.auth.sub }).sort({ createdAt: -1 });
    return res.json(await hydrateBookings(bookings));
  } catch (error) {
    return next(error);
  }
}

export async function listOrganizerBookings(req, res, next) {
  try {
    const profile = await OrganizerProfile.findOne({ userId: req.auth.sub });
    if (!profile) {
      return res.json([]);
    }
    const bookings = await Booking.find({ organizerId: profile._id }).sort({ createdAt: -1 });
    return res.json(await hydrateBookings(bookings));
  } catch (error) {
    return next(error);
  }
}

export async function updateBookingStatus(req, res, next) {
  try {
    const booking = await Booking.findById(req.params.bookingId);
    if (!booking) {
      return res.status(404).json({ message: 'Booking not found' });
    }

    const profile = req.auth.role === 'organizer'
      ? await OrganizerProfile.findOne({ userId: req.auth.sub })
      : null;

    if (req.auth.role === 'organizer' && (!profile || profile._id.toString() !== booking.organizerId.toString())) {
      return res.status(403).json({ message: 'Forbidden' });
    }

    booking.bookingStatus = req.validatedBody.bookingStatus;
    if (req.validatedBody.paymentStatus) {
      booking.paymentStatus = req.validatedBody.paymentStatus;
    }
    await booking.save();

    const [user, organizer] = await Promise.all([
      User.findById(booking.userId).lean(),
      OrganizerProfile.findById(booking.organizerId).lean()
    ]);
    const service = organizer?.services?.find((item) => item._id.toString() === booking.serviceId.toString());
    return res.json(bookingDto(booking, user, organizer, service?.title || 'Service'));
  } catch (error) {
    return next(error);
  }
}
