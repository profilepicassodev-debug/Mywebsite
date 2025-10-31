Warp Vision Admin (Next.js + Firebase Auth)

Setup
- Create .env.local with:
  NEXT_PUBLIC_FIREBASE_API_KEY=
  NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=
  NEXT_PUBLIC_FIREBASE_PROJECT_ID=
  NEXT_PUBLIC_API_BASE=http://localhost:8080

Run
- npm i
- npm run dev

Pages
- / (login + test fetch)
- /members (list)
- /freezes (approve/reject)
- /enquiries (filter + CSV export)

Extend this by adding pages for bookings, attendance, referrals, notifications, reports, users.

