import { Booking } from '../models/Booking.js';
import { OrganizerProfile } from '../models/OrganizerProfile.js';
import { Review } from '../models/Review.js';
import { User } from '../models/User.js';

export async function createReview(req, res, next) {
  try {
    const { bookingId, organizerId, rating, comment } = req.validatedBody;
    const booking = await Booking.findById(bookingId);
    if (!booking || booking.userId.toString() !== req.auth.sub || booking.bookingStatus !== 'completed') {
      return res.status(400).json({ message: 'Completed booking required for review' });
    }

    const user = await User.findById(req.auth.sub);
    const existing = await Review.findOne({ bookingId });
    if (existing) {
      return res.status(409).json({ message: 'Review already submitted' });
    }

    const review = await Review.create({
      bookingId,
      userId: req.auth.sub,
      organizerId,
      rating,
      comment,
      userName: user?.name || 'User'
    });

    const ratings = await Review.find({ organizerId });
    const average = ratings.reduce((sum, item) => sum + item.rating, 0) / ratings.length;
    await OrganizerProfile.findByIdAndUpdate(organizerId, {
      ratingAverage: average,
      ratingCount: ratings.length
    });

    return res.status(201).json({
      userName: review.userName,
      rating: review.rating,
      comment: review.comment
    });
  } catch (error) {
    return next(error);
  }
}
