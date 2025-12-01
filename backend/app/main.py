from __future__ import annotations

import os
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.config import settings
from app.routers import (
    auth, members, bookings, attendance, referrals, freeze, reports, notifications, enquiries, users,
    back_office, cafe, nutrition, accountant, hrm, pt_manager, trainer, maintenance,
    front_desk_enhanced, transportation, vendors, merchandise, registration, floor_supervisor, locations
)


def create_app() -> FastAPI:
    # Firebase initialization removed - using JWT auth instead
    # Firestore will still work if GOOGLE_APPLICATION_CREDENTIALS is set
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
        {"name": "back_office", "description": "Back office operations"},
        {"name": "cafe", "description": "Cafe management"},
        {"name": "nutrition", "description": "Nutrition and diet plans"},
        {"name": "accountant", "description": "Accounting and finance"},
        {"name": "hrm", "description": "Human resource management"},
        {"name": "pt_manager", "description": "PT and massage management"},
        {"name": "trainer", "description": "Trainer operations"},
        {"name": "floor_supervisor", "description": "Floor supervisor operations"},
        {"name": "maintenance", "description": "Maintenance department"},
        {"name": "front_desk", "description": "Front desk operations"},
        {"name": "transportation", "description": "Transportation management"},
        {"name": "vendors", "description": "Vendor management"},
        {"name": "merchandise", "description": "Merchandise sales"},
        {"name": "registrations", "description": "Member registration and onboarding"},
        {"name": "locations", "description": "Gym location management"},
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

    app.include_router(auth.router)
    app.include_router(members.router)
    app.include_router(bookings.router)
    app.include_router(attendance.router)
    app.include_router(referrals.router)
    app.include_router(freeze.router)
    app.include_router(reports.router)
    app.include_router(notifications.router)
    app.include_router(enquiries.router)
    app.include_router(users.router)
    app.include_router(back_office.router)
    app.include_router(cafe.router)
    app.include_router(nutrition.router)
    app.include_router(accountant.router)
    app.include_router(hrm.router)
    app.include_router(pt_manager.router)
    app.include_router(trainer.router)
    app.include_router(floor_supervisor.router)
    app.include_router(maintenance.router)
    app.include_router(front_desk_enhanced.router)
    app.include_router(transportation.router)
    app.include_router(vendors.router)
    app.include_router(merchandise.router)
    app.include_router(registration.router)
    app.include_router(locations.router)
    return app


app = create_app()


