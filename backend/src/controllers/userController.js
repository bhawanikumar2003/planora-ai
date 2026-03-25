import { User } from '../models/User.js';

function userDto(user) {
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
    isBlocked: Boolean(user.isBlocked)
  };
}

export async function me(req, res, next) {
  try {
    const user = await User.findById(req.auth.sub).select('-passwordHash');
    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }
    return res.json(userDto(user));
  } catch (error) {
    return next(error);
  }
}

export async function updateMe(req, res, next) {
  try {
    const user = await User.findByIdAndUpdate(
      req.auth.sub,
      req.validatedBody,
      { new: true, runValidators: true }
    ).select('-passwordHash');

    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }

    return res.json(userDto(user));
  } catch (error) {
    return next(error);
  }
}
