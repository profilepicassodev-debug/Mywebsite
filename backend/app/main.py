from __future__ import annotations

import os
import logging
from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware

from app.config import settings

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Import routers with error handling
routers_to_load = [
    ('auth', 'auth'),
    ('members', 'members'),
    ('bookings', 'bookings'),
    ('attendance', 'attendance'),
    ('referrals', 'referrals'),
    ('freeze', 'freeze'),
    ('reports', 'reports'),
    ('notifications', 'notifications'),
    ('enquiries', 'enquiries'),
    ('users', 'users'),
    ('back_office', 'back_office'),
    ('cafe', 'cafe'),
    ('nutrition', 'nutrition'),
    ('accountant', 'accountant'),
    ('hrm', 'hrm'),
    ('pt_manager', 'pt_manager'),
    ('trainer', 'trainer'),
    ('maintenance', 'maintenance'),
    ('front_desk_enhanced', 'front_desk_enhanced'),
    ('transportation', 'transportation'),
    ('vendors', 'vendors'),
    ('merchandise', 'merchandise'),
    ('registration', 'registration'),
    ('floor_supervisor', 'floor_supervisor'),
    ('operations', 'operations'),
    ('locations', 'locations'),
    ('payments', 'payments'),
    ('crossfit_studio', 'crossfit_studio'),
    ('essl_webhook', 'essl_webhook'),
    ('essl_management', 'essl_management'),
    ('dashboard_stats', 'dashboard_stats'),
    ('analytics', 'analytics'),
    ('inbody_webhook', 'inbody_webhook'),
    ('inbody_management', 'inbody_management'),
    ('inbody_reports', 'inbody_reports'),
    ('staff', 'staff'),
    ('settings', 'settings'),
]

loaded_routers = []
for router_name, module_name in routers_to_load:
    try:
        router_module = __import__(f'app.routers.{module_name}', fromlist=[module_name])
        loaded_routers.append((router_name, getattr(router_module, 'router')))
        logger.info(f"✓ Loaded router: {router_name}")
    except Exception as e:
        logger.warning(f"✗ Failed to load router {router_name}: {e}")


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
        {"name": "analytics", "description": "Analytics dashboard and metrics"},
        {"name": "settings", "description": "Application settings and configuration"},
        {"name": "notifications", "description": "Notification queue and channels"},
        {"name": "users", "description": "Admin-only user role controls"},
        {"name": "staff", "description": "Staff management"},
        {"name": "back_office", "description": "Back office operations"},
        {"name": "cafe", "description": "Cafe management"},
        {"name": "nutrition", "description": "Nutrition and diet plans"},
        {"name": "accountant", "description": "Accounting and finance"},
        {"name": "hrm", "description": "Human resource management"},
        {"name": "pt_manager", "description": "PT and massage management"},
        {"name": "trainer", "description": "Trainer operations"},
        {"name": "floor_supervisor", "description": "Floor supervisor operations (deprecated - merged into operations)"},
        {"name": "maintenance", "description": "Maintenance department"},
        {"name": "front_desk", "description": "Front desk operations"},
        {"name": "transportation", "description": "Transportation management"},
        {"name": "vendors", "description": "Vendor management"},
        {"name": "merchandise", "description": "Merchandise sales"},
        {"name": "registrations", "description": "Member registration and onboarding"},
        {"name": "locations", "description": "Gym location management"},
        {"name": "crossfit_studio", "description": "CrossFit & Spinning Studio management"},
        {"name": "inbody", "description": "InBody BC machine integration"},
    ]
    app = FastAPI(title="Warp Vision Gym API", version="1.0.0", openapi_tags=tags_metadata)
    
    # Handle CORS origins - support both string and list formats
    origins = settings.allow_origins
    if isinstance(origins, str):
        if origins == "*":
            allow_origins = ["*"]
        else:
            allow_origins = [o.strip() for o in origins.split(",") if o.strip()]
            # Always add localhost for development
            if "http://localhost:3000" not in allow_origins:
                allow_origins.append("http://localhost:3000")
    else:
        allow_origins = origins if origins else ["*"]
        if isinstance(allow_origins, list) and "http://localhost:3000" not in allow_origins:
            allow_origins.append("http://localhost:3000")
    
    app.add_middleware(
        CORSMiddleware,
        allow_origins=allow_origins,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"]
    )

    @app.get("/")
    async def root():
        """Root endpoint."""
        return {
            "message": "Warp Vision Gym API",
            "version": "1.0.0",
            "docs": "/docs",
            "health": "/health",
            "webhooks": {
                "essl": "/webhook/essl/punch",
                "inbody": "/webhook/inbody/setinbodydata"
            }
        }

    @app.get("/health")
    async def health():
        """Health check endpoint that doesn't require database connection."""
        try:
            # Check if critical env vars are set (but don't connect to DB)
            has_supabase = bool(settings.supabase_url and settings.supabase_anon_key)
            return {
                "status": "ok",
                "supabase_configured": has_supabase,
                "environment": settings.environment,
                "loaded_routers": len(loaded_routers)
            }
        except Exception as e:
            return {
                "status": "error",
                "message": str(e)
            }

    @app.get("/favicon.ico")
    async def favicon():
        """Handle favicon requests to prevent 404 errors."""
        from fastapi.responses import Response
        return Response(status_code=204)  # No Content
    
    # InBody webhook endpoint (also available at root level for compatibility)
    @app.post("/setinbodydata")
    async def setinbodydata_root(request: Request):
        """InBody webhook endpoint (root level for compatibility with device config at https://thexlgymapi.agsapplications.com/setinbodydata)"""
        from app.routers.inbody_webhook import receive_inbody_data
        account = request.headers.get("Account")
        api_key = request.headers.get("API-KEY")
        return await receive_inbody_data(request, account=account, api_key=api_key)

    # Include all successfully loaded routers
    for router_name, router in loaded_routers:
        try:
            app.include_router(router)
            logger.info(f"✓ Registered router: {router_name}")
        except Exception as e:
            logger.error(f"✗ Failed to register router {router_name}: {e}")
    return app


# Create app with error handling
try:
    app = create_app()
    logger.info("✓ FastAPI app created successfully")
except Exception as e:
    logger.error(f"✗ Failed to create app: {e}", exc_info=True)
    # Create a minimal app that at least responds to health checks
    app = FastAPI(title="Warp Vision Gym API (Error Mode)")
    @app.get("/")
    async def root_error():
        return {"error": "App failed to initialize. Check logs."}
    @app.get("/health")
    async def health_error():
        return {
            "status": "error",
            "message": f"App initialization failed: {str(e)}",
            "error_type": type(e).__name__
        }
    @app.get("/favicon.ico")
    async def favicon_error():
        from fastapi.responses import Response
        return Response(status_code=204)


