# Planora

Planora ek premium Flutter marketplace app hai jahan user event organizer search karta hai, organizer apni listing aur price manage karta hai, aur owner hidden passcode se app ke andar hi management panel access karta hai.

## Abhi App Me Kya Hai

- User and Organizer ke alag login/signup flows
- Hidden owner login via `Abhi@9525`
- Persistent local session: same email se dubara login karoge to saved profile wapas milega
- Full India states + UT selection with district picker
- Search by organizer name, service, facility, category, state, aur district
- Organizer public profile with photos, facilities, packages, booking amount, reviews, and rating
- User booking flow with advance payment placeholder and booking status tracking
- Profile picture selection from gallery
- Premium gradients, sharper cards, and entry animations

## Flutter App

1. `flutter pub get`
2. `flutter run`

## Backend

`backend/` folder me production-style Node.js + Express scaffold add hai:

1. `cd backend`
2. `.env.example` ko copy karke `.env` banao
3. `npm install`
4. `npm run dev`

Available modules:
- auth
- users
- organizers
- bookings
- reviews
- owner control

Detailed structure: `docs/backend_architecture.md`

## Play Store Readiness

Checklist aur rollout notes: `docs/playstore_release_checklist.md`
