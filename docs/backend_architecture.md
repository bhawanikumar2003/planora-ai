# Planora Backend Architecture

## Goal

Backend ka target ye hai ki user, organizer, owner sab ka full control ho, auth secure ho, bookings persist ho, payments track ho, aur admin/owner ko app ke andar hi controlled data mile.

## Recommended Stack

- API: Node.js + Express ya NestJS
- Database: MongoDB
- Cache: Redis
- Auth: JWT access token + refresh token
- OTP: MSG91 / Twilio / Firebase Auth
- Google login: OAuth 2.0
- Media: Cloudinary ya AWS S3
- Payments: Razorpay
- Notifications: Firebase Cloud Messaging
- Deployment: Render / Railway / AWS / DigitalOcean

## Roles

- `user`
- `organizer`
- `owner`

## Core Collections / Tables

### users
- `_id`
- `role`
- `name`
- `email`
- `phone`
- `passwordHash`
- `googleId`
- `profileImage`
- `state`
- `district`
- `uniqueCode`
- `isBlocked`
- `createdAt`
- `updatedAt`

### organizer_profiles
- `_id`
- `userId`
- `businessName`
- `about`
- `address`
- `state`
- `district`
- `categories[]`
- `facilities[]`
- `gallery[]`
- `services[]`
- `ratingAverage`
- `ratingCount`
- `isVerified`
- `createdAt`
- `updatedAt`

### services
Embedded under organizer or separate collection:
- `_id`
- `organizerId`
- `title`
- `description`
- `fullPrice`
- `advancePrice`
- `inclusions[]`

### bookings
- `_id`
- `userId`
- `organizerId`
- `serviceId`
- `eventType`
- `eventDate`
- `eventAddress`
- `notes`
- `advancePaid`
- `totalPrice`
- `paymentStatus`
- `bookingStatus`
- `createdAt`
- `updatedAt`

### reviews
- `_id`
- `bookingId`
- `userId`
- `organizerId`
- `rating`
- `comment`
- `createdAt`

### owner_actions
- `_id`
- `ownerId`
- `actionType`
- `targetId`
- `meta`
- `createdAt`

## Auth Flow

### Email/password
1. Signup request
2. Password hash with bcrypt/argon2
3. Save user
4. Issue JWT access + refresh token

### Phone OTP
1. User enters phone
2. OTP generate and Redis me save
3. SMS provider send kare
4. OTP verify hone par JWT issue ho

### Google login
1. Frontend Google token bheje
2. Backend verify kare
3. Existing user find kare ya new create kare
4. JWT issue ho

### Owner access
- Owner normal public signup se create nahi hoga
- Owner passcode ya secure owner credential backend env variable me store hoga
- Owner endpoints role-based middleware se protected honge

## Authorization Rules

- User organizer profile edit nahi kar sakta
- Organizer sirf apna profile aur apni bookings manage karega
- Owner verify/remove/block kar sakta hai
- Review tabhi allowed ho jab booking completed ho
- Booking create karne se pehle organizer active hona chahiye

## Suggested API Endpoints

### Auth
- `POST /auth/signup`
- `POST /auth/login`
- `POST /auth/google`
- `POST /auth/send-otp`
- `POST /auth/verify-otp`
- `POST /auth/refresh`
- `POST /auth/logout`

### Users
- `GET /users/me`
- `PATCH /users/me`
- `PATCH /users/me/profile-image`

### Organizers
- `GET /organizers`
- `GET /organizers/:id`
- `POST /organizers`
- `PATCH /organizers/:id`
- `PATCH /organizers/:id/gallery`
- `PATCH /organizers/:id/verify`
- `DELETE /organizers/:id`

### Bookings
- `POST /bookings`
- `GET /bookings/me`
- `GET /organizer/bookings`
- `PATCH /bookings/:id/status`

### Reviews
- `POST /reviews`
- `GET /organizers/:id/reviews`

### Owner/Admin
- `GET /owner/dashboard`
- `GET /owner/users`
- `PATCH /owner/users/:id/block`
- `DELETE /owner/users/:id`
- `GET /owner/bookings`

## Security

- Password hashed only
- JWT short expiry + refresh rotation
- Rate limit on login and OTP routes
- Owner routes role middleware se secure
- Payment webhook signature verify
- File upload mime/type/size validate
- Input validation with zod/joi/class-validator

## Payment Flow

1. User organizer package select kare
2. Backend booking create kare in `pending-payment`
3. Razorpay order generate ho
4. User payment kare
5. Webhook verify hone ke baad booking `confirmed`
6. Organizer aur user dono ko notification mile

## Media Flow

1. Frontend image pick kare
2. Secure signed upload URL ya multipart endpoint use ho
3. Cloudinary/S3 URL DB me save ho

## Recommended Next Implementation Order

1. Auth module
2. User/Organizer schemas
3. Organizer listing CRUD
4. Search/filter APIs
5. Booking + payment
6. Reviews
7. Owner dashboard APIs
8. Push notifications
