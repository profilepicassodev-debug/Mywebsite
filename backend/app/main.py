from __future__ import annotations

import os
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import firebase_admin
from firebase_admin import credentials

from app.config import settings
from app.routers import members, bookings, attendance, referrals, freeze, reports, notifications, enquiries, users


def init_firebase():
    if not getattr(firebase_admin, "_apps", None):
        cred_path = settings.google_application_credentials or os.getenv("GOOGLE_APPLICATION_CREDENTIALS")
        if cred_path and os.path.exists(cred_path):
            cred = credentials.Certificate(cred_path)
            firebase_admin.initialize_app(cred)
        else:
            firebase_admin.initialize_app()


def create_app() -> FastAPI:
    init_firebase()
    tags_metadata = [
        {"name": "members", "description": "Member management"},
        {"name": "bookings", "description": "Service booking management"},
        {"name": "attendance", "description": "Attendance events and absentees"},
        {"name": "enquiries", "description": "Lead management and exports"},
        {"name": "referrals", "description": "Referral tracking and rewards"},
        {"name": "freeze", "description": "Membership freeze workflows"},
        {"name": "reports", "description": "Analytics and CSV exports"},
        {"name": "notifications", "description": "Notification queue and channels"},
        {"name": "users", "description": "Admin-only user role controls"},
    ]
    app = FastAPI(title="Warp Vision Gym API", version="1.0.0", openapi_tags=tags_metadata)
    app.add_middleware(
        CORSMiddleware,
        allow_origins=[o.strip() for o in settings.allow_origins.split(",") if o],
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"]
    )

    @app.get("/health")
    async def health():
        return {"status": "ok"}

    app.include_router(members.router)
    app.include_router(bookings.router)
    app.include_router(attendance.router)
    app.include_router(referrals.router)
    app.include_router(freeze.router)
    app.include_router(reports.router)
    app.include_router(notifications.router)
    app.include_router(enquiries.router)
    app.include_router(users.router)
    return app


app = create_app()


