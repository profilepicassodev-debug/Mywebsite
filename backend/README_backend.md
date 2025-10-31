Warp Vision Backend (Python + FastAPI + Firebase)

Overview
- Python FastAPI backend deployed behind Firebase Hosting (rewrites) or directly on Cloud Run.
- Firebase Auth for sign-in; backend verifies ID tokens using Firebase Admin SDK.
- Firestore as primary database; Cloud Storage for media; Cloud Scheduler/Tasks for jobs.

Local Development
1) Python 3.11+
2) Create a virtualenv and install deps:
   pip install -r requirements.txt
3) Set env vars (copy .env.example to .env) and provide GOOGLE_APPLICATION_CREDENTIALS path if needed.
4) Run:
   uvicorn app.main:app --reload --port 8080
5) Optional: seed data
   python scripts/seed.py

Deployment
- Option A: Cloud Run
  - Build and deploy a service; configure Firebase Hosting rewrite to the service.
- Option B: Compute environment of your choice; ensure service account has Firestore and Storage access.

Architecture
- app/main.py: FastAPI app, global middleware
- app/config.py: configuration
- app/deps.py: Firebase Auth verification dependency
- app/services/firestore.py: Firestore client helpers
- app/models/: Pydantic models
- app/routers/: Feature routers (members, bookings, attendance, referrals, freeze, reports, notifications, enquiries)

Auth
- Clients obtain Firebase ID tokens via Firebase Auth SDK.
- Send Authorization: Bearer <idToken> to protected routes.
- Backend verifies and enriches request with user info and role claims.

Notes
- Firestore collections used: users, members, bookings, attendance, referrals, freezes, enquiries, notifications.
- Indexes: Add composite indexes in Firebase console as usage grows.


