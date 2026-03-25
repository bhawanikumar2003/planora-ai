import mongoose from 'mongoose';

const ownerActionSchema = new mongoose.Schema(
  {
    ownerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    actionType: { type: String, required: true },
    targetId: { type: String, required: true },
    meta: { type: mongoose.Schema.Types.Mixed, default: {} }
  },
  { timestamps: true }
);

export const OwnerAction = mongoose.model('OwnerAction', ownerActionSchema);
