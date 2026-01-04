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
    # ('hrm', 'hrm'),  # HRM disabled
    ('pt_manager', 'pt_manager'),
    ('trainer', 'trainer'),
    ('front_desk_enhanced', 'front_desk_enhanced'),
    ('transportation', 'transportation'),
    ('vendors', 'vendors'),
    ('merchandise', 'merchandise'),
    ('registration', 'registration'),
    ('operations', 'operations'),
    ('locations', 'locations'),
    ('payments', 'payments'),
    ('essl_webhook', 'essl_webhook'),
    ('essl_management', 'essl_management'),
    ('essl_database', 'essl_database'),
    ('dashboard_stats', 'dashboard_stats'),
    ('analytics', 'analytics'),
    ('inbody_webhook', 'inbody_webhook'),
    ('inbody_management', 'inbody_management'),
    ('inbody_reports', 'inbody_reports'),
    ('inbody_diagnostic', 'inbody_diagnostic'),
    ('staff', 'staff'),
    ('settings', 'settings'),
    ('announcements', 'announcements'),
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
        # {"name": "hrm", "description": "Human resource management"},  # HRM disabled
        {"name": "pt_manager", "description": "PT and massage management"},
        {"name": "trainer", "description": "Trainer operations"},
        {"name": "front_desk", "description": "Front desk operations"},
        {"name": "transportation", "description": "Transportation management"},
        {"name": "vendors", "description": "Vendor management"},
        {"name": "merchandise", "description": "Merchandise sales"},
        {"name": "registrations", "description": "Member registration and onboarding"},
        {"name": "locations", "description": "Gym location management"},
        {"name": "inbody", "description": "InBody BC machine integration"},
        {"name": "announcements", "description": "Announcements and in-app notifications"},
    ]
    app = FastAPI(title="Warp Vision Gym API", version="1.0.0", openapi_tags=tags_metadata)
    
    # CORS Configuration - Simplified and robust
    # Always include localhost for local development and production frontend
    default_origins = [
        "http://localhost:3000",
        "http://localhost:3001",
        "https://localhost:3000",
        "https://localhost:3001",
        "https://thexlgym-frontend.vercel.app",  # Production frontend
    ]
    
    # Get configured origins from settings
    configured_origins = settings.allow_origins
    allow_origins = []
    
    if isinstance(configured_origins, str):
        if configured_origins == "*":
            # Can't use "*" with credentials=True, so use explicit origins
            allow_origins = default_origins.copy()
        else:
            # Parse comma-separated list
            allow_origins = [o.strip() for o in configured_origins.split(",") if o.strip()]
    elif isinstance(configured_origins, list):
        allow_origins = [o for o in configured_origins if o != "*"]  # Remove "*" if present
    
    # Always add default origins if not already present
    for default_origin in default_origins:
        if default_origin not in allow_origins:
            allow_origins.append(default_origin)
    
    # Remove duplicates
    allow_origins = list(dict.fromkeys(allow_origins))  # Preserves order while removing duplicates
    
    logger.info(f"CORS configured with {len(allow_origins)} origins, including: {', '.join(allow_origins[:3])}{'...' if len(allow_origins) > 3 else ''}")
    
    # Add CORS middleware - MUST be added before routers
    app.add_middleware(
        CORSMiddleware,
        allow_origins=allow_origins,
        allow_credentials=True,
        allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS", "HEAD"],
        allow_headers=["*"],
        expose_headers=["*"],
        max_age=3600,
    )
    
    # Store allow_origins in app state for OPTIONS handler and exception handler
    app.state.cors_origins = allow_origins
    
    @app.options("/{full_path:path}")
    async def options_handler(request: Request):
        """Handle CORS preflight requests - ensures headers are sent for all OPTIONS requests"""
        from fastapi.responses import Response
        origin = request.headers.get("origin")
        cors_origins = getattr(request.app.state, "cors_origins", allow_origins)
        if origin in cors_origins:
            return Response(
                status_code=200,
                headers={
                    "Access-Control-Allow-Origin": origin,
                    "Access-Control-Allow-Methods": "GET, POST, PUT, PATCH, DELETE, OPTIONS, HEAD",
                    "Access-Control-Allow-Headers": "*",
                    "Access-Control-Allow-Credentials": "true",
                    "Access-Control-Max-Age": "3600",
                }
            )
        return Response(status_code=403)
    
    # Add exception handler to ensure CORS headers are added to error responses (401, 500, etc.)
    @app.exception_handler(Exception)
    async def global_exception_handler(request: Request, exc: Exception):
        """Ensure CORS headers are added to all error responses"""
        from fastapi import HTTPException
        from fastapi.responses import JSONResponse
        
        origin = request.headers.get("origin")
        cors_origins = getattr(request.app.state, "cors_origins", allow_origins)
        
        # Build CORS headers
        cors_headers = {}
        if origin in cors_origins:
            cors_headers = {
                "Access-Control-Allow-Origin": origin,
                "Access-Control-Allow-Credentials": "true",
            }
        
        # Handle HTTPException (401, 403, 404, etc.)
        if isinstance(exc, HTTPException):
            return JSONResponse(
                status_code=exc.status_code,
                content={"detail": exc.detail},
                headers=cors_headers
            )
        
        # Handle other exceptions
        logger.error(f"Unhandled exception: {str(exc)}", exc_info=True)
        return JSONResponse(
            status_code=500,
            content={"detail": "Internal server error"},
            headers=cors_headers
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
                "inbody": {
                    "data": "/webhook/inbody/setinbodydata",
                    "user_info": "/webhook/inbody/getuserinfo"
                }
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
    
    # InBody webhook endpoints (also available at root level for compatibility)
    @app.post("/setinbodydata")
    async def setinbodydata_root(request: Request):
        """InBody webhook endpoint (root level for compatibility with device config - receives data at /setinbodydata)"""
        from app.routers.inbody_webhook import receive_inbody_data
        return await receive_inbody_data(request)
    
    @app.get("/getuserinfo")
    @app.post("/getuserinfo")
    async def getuserinfo_root(request: Request):
        """InBody member information endpoint (root level for compatibility with device config)"""
        from app.routers.inbody_webhook import get_user_info
        return await get_user_info(request)
    
    @app.post("/api/BCMachineRecords")
    async def bcmachinerecords_root(request: Request):
        """InBody ResultsSheet endpoint (root level for compatibility with device config)"""
        from app.routers.inbody_webhook import receive_inbody_result_sheet
        return await receive_inbody_result_sheet(request)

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


