import { Booking } from '../models/Booking.js';
import { OrganizerProfile } from '../models/OrganizerProfile.js';
import { User } from '../models/User.js';

function publicUser(user) {
  return {
    id: user.id,
    role: user.role,
    name: user.name,
    email: user.email,
    phone: user.phone,
    state: user.state,
    district: user.district,
    uniqueCode: user.uniqueCode,
    profileImage: user.profileImage || '',
    isBlocked: Boolean(user.isBlocked),
    createdAt: user.createdAt
  };
}

export async function dashboard(req, res, next) {
  try {
    const [users, organizers, bookings, verifiedOrganizers] = await Promise.all([
      User.countDocuments({ role: 'user' }),
      OrganizerProfile.countDocuments(),
      Booking.countDocuments(),
      OrganizerProfile.countDocuments({ isVerified: true })
    ]);

    return res.json({
      metrics: { users, organizers, bookings, verifiedOrganizers }
    });
  } catch (error) {
    return next(error);
  }
}

export async function listUsers(req, res, next) {
  try {
    const users = await User.find().select('-passwordHash').sort({ createdAt: -1 });
    return res.json(users.map(publicUser));
  } catch (error) {
    return next(error);
  }
}

export async function listOrganizers(req, res, next) {
  try {
    const organizers = await OrganizerProfile.find().sort({ createdAt: -1 });
    return res.json(organizers);
  } catch (error) {
    return next(error);
  }
}

export async function listBookings(req, res, next) {
  try {
    const bookings = await Booking.find().sort({ createdAt: -1 }).lean();
    const [users, organizers] = await Promise.all([
      User.find({ _id: { $in: bookings.map((item) => item.userId) } }).select('-passwordHash').lean(),
      OrganizerProfile.find({ _id: { $in: bookings.map((item) => item.organizerId) } }).lean()
    ]);

    const userMap = new Map(users.map((item) => [item._id.toString(), item]));
    const organizerMap = new Map(organizers.map((item) => [item._id.toString(), item]));

    return res.json(
      bookings.map((booking) => ({
        ...booking,
        id: booking._id.toString(),
        userName: userMap.get(booking.userId.toString())?.name || '',
        organizerName: organizerMap.get(booking.organizerId.toString())?.businessName || ''
      }))
    );
  } catch (error) {
    return next(error);
  }
}

export async function toggleUserBlock(req, res, next) {
  try {
    const user = await User.findById(req.params.userId);
    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }
    user.isBlocked = !user.isBlocked;
    await user.save();
    return res.json(publicUser(user));
  } catch (error) {
    return next(error);
  }
}
