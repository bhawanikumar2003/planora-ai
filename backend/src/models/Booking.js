import mongoose from 'mongoose';

const bookingSchema = new mongoose.Schema(
  {
    userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    organizerId: { type: mongoose.Schema.Types.ObjectId, ref: 'OrganizerProfile', required: true },
    serviceId: { type: mongoose.Schema.Types.ObjectId, required: true },
    eventType: { type: String, required: true },
    eventDate: { type: Date, required: true },
    eventAddress: { type: String, required: true },
    notes: { type: String, default: '' },
    advancePaid: { type: Number, required: true },
    totalPrice: { type: Number, required: true },
    paymentStatus: {
      type: String,
      enum: ['pending', 'paid', 'failed', 'refunded'],
      default: 'pending'
    },
    bookingStatus: {
      type: String,
      enum: ['pending', 'confirmed', 'completed', 'cancelled'],
      default: 'pending'
    }
  },
  { timestamps: true }
);

export const Booking = mongoose.model('Booking', bookingSchema);
