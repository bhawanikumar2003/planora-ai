import { OrganizerProfile } from '../models/OrganizerProfile.js';
import { Review } from '../models/Review.js';
import { User } from '../models/User.js';

function organizerDto(profile, user = null, reviews = []) {
  return {
    id: profile.id || profile._id?.toString() || '',
    ownerUserId: user?.id || profile.userId?.toString() || '',
    businessName: profile.businessName,
    ownerName: user?.name || '',
    phone: user?.phone || '',
    email: user?.email || '',
    state: profile.state,
    district: profile.district,
    address: profile.address,
    categories: profile.categories,
    about: profile.about,
    services: (profile.services || []).map((service) => ({
      id: service._id.toString(),
      title: service.title,
      description: service.description,
      fullPrice: service.fullPrice,
      advancePrice: service.advancePrice,
      inclusions: service.inclusions
    })),
    facilities: profile.facilities,
    gallery: profile.gallery,
    profileImage: profile.profileImage || user?.profileImage || '',
    rating: profile.ratingAverage,
    completedEvents: profile.ratingCount,
    isVerified: profile.isVerified,
    uniqueCode: user?.uniqueCode || '',
    reviews: reviews.map((review) => ({
      userName: review.userName,
      rating: review.rating,
      comment: review.comment
    }))
  };
}

export async function listOrganizers(req, res, next) {
  try {
    const { q, category, state, district } = req.query;
    const filter = {};
    if (category && category !== 'All') filter.categories = category;
    if (state && state !== 'All States') filter.state = state;
    if (district && district !== 'All Districts') filter.district = district;
    if (q) {
      filter.$or = [
        { businessName: { $regex: q, $options: 'i' } },
        { about: { $regex: q, $options: 'i' } },
        { categories: { $elemMatch: { $regex: q, $options: 'i' } } },
        { facilities: { $elemMatch: { $regex: q, $options: 'i' } } }
      ];
    }

    const profiles = await OrganizerProfile.find(filter).sort({ ratingAverage: -1, createdAt: -1 }).lean();
    const userIds = profiles.map((item) => item.userId);
    const users = await User.find({ _id: { $in: userIds } }).lean();
    const userMap = new Map(users.map((item) => [item._id.toString(), item]));
    const reviews = await Review.find({ organizerId: { $in: profiles.map((item) => item._id) } }).lean();
    const grouped = new Map();
    for (const item of reviews) {
      const key = item.organizerId.toString();
      const bucket = grouped.get(key) || [];
      bucket.push(item);
      grouped.set(key, bucket);
    }

    return res.json(
      profiles.map((profile) => organizerDto(profile, userMap.get(profile.userId.toString()), grouped.get(profile._id.toString()) || []))
    );
  } catch (error) {
    return next(error);
  }
}

export async function getOrganizer(req, res, next) {
  try {
    const profile = await OrganizerProfile.findById(req.params.organizerId).lean();
    if (!profile) {
      return res.status(404).json({ message: 'Organizer not found' });
    }
    const user = await User.findById(profile.userId).lean();
    const reviews = await Review.find({ organizerId: profile._id }).lean();
    return res.json(organizerDto(profile, user, reviews));
  } catch (error) {
    return next(error);
  }
}

export async function createOrUpdateOrganizer(req, res, next) {
  try {
    const profileData = req.validatedBody;
    const user = await User.findById(req.auth.sub);
    if (!user || user.role !== 'organizer') {
      return res.status(403).json({ message: 'Organizer access required' });
    }

    const update = {
      businessName: profileData.businessName,
      about: profileData.about,
      address: profileData.address,
      state: profileData.state,
      district: profileData.district,
      categories: profileData.categories,
      facilities: profileData.facilities,
      gallery: profileData.gallery,
      profileImage: profileData.profileImage || '',
      services: profileData.services
    };

    const profile = await OrganizerProfile.findOneAndUpdate(
      { userId: user._id },
      update,
      { new: true, upsert: true, setDefaultsOnInsert: true }
    ).lean();

    return res.json(organizerDto(profile, user.toObject(), []));
  } catch (error) {
    return next(error);
  }
}

export async function verifyOrganizer(req, res, next) {
  try {
    const profile = await OrganizerProfile.findByIdAndUpdate(
      req.params.organizerId,
      [{ $set: { isVerified: { $not: '$isVerified' } } }],
      { new: true }
    );
    if (!profile) {
      return res.status(404).json({ message: 'Organizer not found' });
    }
    const user = await User.findById(profile.userId).lean();
    const reviews = await Review.find({ organizerId: profile._id }).lean();
    return res.json(organizerDto(profile.toObject(), user, reviews));
  } catch (error) {
    return next(error);
  }
}

export async function deleteOrganizer(req, res, next) {
  try {
    const profile = await OrganizerProfile.findByIdAndDelete(req.params.organizerId);
    if (!profile) {
      return res.status(404).json({ message: 'Organizer not found' });
    }
    return res.json({ message: 'Organizer removed' });
  } catch (error) {
    return next(error);
  }
}
