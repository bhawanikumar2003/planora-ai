import mongoose from 'mongoose';

const serviceSchema = new mongoose.Schema(
  {
    title: { type: String, required: true },
    description: { type: String, required: true },
    fullPrice: { type: Number, required: true },
    advancePrice: { type: Number, required: true },
    inclusions: [{ type: String }]
  },
  { _id: true }
);

const organizerProfileSchema = new mongoose.Schema(
  {
    userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true, unique: true },
    businessName: { type: String, required: true },
    about: { type: String, required: true },
    address: { type: String, required: true },
    state: { type: String, required: true },
    district: { type: String, required: true },
    categories: [{ type: String }],
    facilities: [{ type: String }],
    gallery: [{ type: String }],
    profileImage: { type: String, default: '' },
    services: [serviceSchema],
    ratingAverage: { type: Number, default: 0 },
    ratingCount: { type: Number, default: 0 },
    isVerified: { type: Boolean, default: false }
  },
  { timestamps: true }
);

export const OrganizerProfile = mongoose.model('OrganizerProfile', organizerProfileSchema);
