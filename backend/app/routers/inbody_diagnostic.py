"""
InBody Diagnostic Endpoint
Helps diagnose InBody device connection issues
"""
from fastapi import APIRouter, Depends
from app.deps import get_current_user
from app.services.supabase_client import get_client
from datetime import datetime, timedelta
import logging

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/inbody", tags=["inbody"])


@router.get("/diagnostic")
async def get_inbody_diagnostic(user=Depends(get_current_user)):
    """
    Get diagnostic information about InBody integration
    Returns device status, mappings, recent measurements, and endpoint URLs
    """
    supabase = get_client()
    
    try:
        # Get all devices
        devices_result = supabase.table("inbody_devices").select("*").execute()
        devices = devices_result.data if devices_result.data else []
        
        # Get user mappings count
        mappings_result = supabase.table("inbody_user_mapping").select("id", count="exact").eq("is_active", True).execute()
        mappings_count = mappings_result.count if hasattr(mappings_result, 'count') else len(mappings_result.data or [])
        
        # Get recent measurements (last 7 days)
        week_ago = (datetime.utcnow() - timedelta(days=7)).isoformat()
        recent_measurements_result = supabase.table("inbody_measurements").select("id, measurement_date, member_id").gte("measurement_date", week_ago).execute()
        recent_measurements = recent_measurements_result.data if recent_measurements_result.data else []
        
        # Get total measurements
        total_measurements_result = supabase.table("inbody_measurements").select("id", count="exact").execute()
        total_measurements = total_measurements_result.count if hasattr(total_measurements_result, 'count') else len(total_measurements_result.data or [])
        
        # Get backend URL (from environment or default)
        import os
        backend_url = os.getenv("BACKEND_URL", "https://xlgym-backend.vercel.app")
        
        return {
            "status": "ok",
            "backend_url": backend_url,
            "endpoints": {
                "data": f"{backend_url}/setinbodydata",
                "user_info": f"{backend_url}/getuserinfo",
                "results_sheet": f"{backend_url}/api/BCMachineRecords",
                "alternative_paths": {
                    "data": f"{backend_url}/webhook/inbody/setinbodydata",
                    "user_info": f"{backend_url}/webhook/inbody/getuserinfo",
                    "results_sheet": f"{backend_url}/webhook/inbody/bcmachinerecords"
                }
            },
            "devices": {
                "total": len(devices),
                "active": len([d for d in devices if d.get("is_active", False)]),
                "list": devices
            },
            "user_mappings": {
                "total": mappings_count
            },
            "measurements": {
                "total": total_measurements,
                "last_7_days": len(recent_measurements),
                "recent": recent_measurements[:10]  # Last 10
            },
            "notes": [
                "Ensure InBody devices are configured with the correct Server URL and API paths",
                "Member information API: Use /getuserinfo endpoint",
                "Measurement data API: Use /setinbodydata endpoint",
                "Results sheet API: Use /api/BCMachineRecords endpoint",
                "User mappings must be created in admin panel before measurements can be received"
            ]
        }
    except Exception as e:
        logger.error(f"Error generating diagnostic: {e}", exc_info=True)
        return {
            "status": "error",
            "error": str(e)
        }

