import mongoose from 'mongoose';

const userSchema = new mongoose.Schema(
  {
    role: {
      type: String,
      enum: ['user', 'organizer', 'owner'],
      required: true
    },
    name: { type: String, required: true, trim: true },
    email: { type: String, required: true, unique: true, lowercase: true, trim: true },
    phone: { type: String, required: true, trim: true },
    passwordHash: { type: String },
    googleId: { type: String },
    profileImage: { type: String },
    state: { type: String, required: true },
    district: { type: String, required: true },
    uniqueCode: { type: String, required: true, unique: true },
    isBlocked: { type: Boolean, default: false }
  },
  { timestamps: true }
);

export const User = mongoose.model('User', userSchema);
