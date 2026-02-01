"""
InBody WebAPI Integration Router
Handles webhooks, device management, and measurement data
"""
from fastapi import APIRouter, Depends, HTTPException, Request, Header, Query
from typing import Optional, Dict, Any
from pydantic import BaseModel
from datetime import datetime
import logging
import os

from app.deps import get_current_user, require_roles, get_location_filter
from app.services.supabase_client import get_client
from app.services.supabase import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.services.inbody_service import InBodyService

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/inbody", tags=["inbody"])


# =====================================================
# WEBHOOK ENDPOINT (Public - no auth required)
# =====================================================

@router.post("/webhook")
async def inbody_webhook(
    request: Request,
    x_webhook_secret: Optional[str] = Header(None, alias="X-Webhook-Secret"),
    inbody_webhook_secret: Optional[str] = Header(None, alias="INBODY_WEBHOOK_SECRET")
):
    """
    Webhook endpoint to receive InBody test data
    
    This endpoint receives POST requests from InBody API when a test is completed.
    It processes the data and stores it in the database.
    
    Headers:
        - X-Webhook-Secret: Optional webhook secret for verification (if configured)
        - INBODY_WEBHOOK_SECRET: Alternative header name for webhook secret
        - Custom headers from InBody webhook configuration
    
    Body:
        {
            "EquipSerial": "CC71700163",
            "TelHP": "01012344733",
            "UserID": "1234",
            "TestDatetimes": "20190811120103",
            "Account": "thexlgym2",
            "Equip": "InBody770",
            "Type": "InBody",
            "IsTempData": "false"
        }
    """
    try:
        # Get request body - handle both JSON and form data
        try:
            webhook_data = await request.json()
        except Exception:
            # Fallback: try to parse as form data or raw text
            body = await request.body()
            try:
                import json
                webhook_data = json.loads(body.decode('utf-8'))
            except Exception:
                logger.warning(f"Could not parse webhook body as JSON: {body}")
                webhook_data = {}
        
        # Log incoming webhook (sanitize sensitive data)
        log_data = {k: v for k, v in webhook_data.items() if k not in ['api_key', 'password']}
        logger.info(f"InBody webhook received: {log_data}")
        
        # Verify webhook secret if configured
        # Accept either X-Webhook-Secret or INBODY_WEBHOOK_SECRET header
        received_secret = x_webhook_secret or inbody_webhook_secret
        webhook_secret = os.getenv("INBODY_WEBHOOK_SECRET")
        if webhook_secret and received_secret != webhook_secret:
            logger.warning(f"Invalid webhook secret: {received_secret}")
            raise HTTPException(status_code=401, detail="Invalid webhook secret")
        
        # Process webhook data
        result = await InBodyService.process_webhook_data(webhook_data)
        
        if result.get("success"):
            response = {
                "success": True,
                "message": result.get("message", "Webhook processed successfully"),
            }
            if result.get("measurement_id"):
                response["measurement_id"] = result.get("measurement_id")
            if result.get("needs_review"):
                response["needs_review"] = True
                response["is_temp_data"] = result.get("is_temp_data", False)
            return response
        else:
            # Log error but return 200 to prevent InBody from retrying
            logger.error(f"Webhook processing failed: {result.get('message')}")
            return {
                "success": False,
                "message": result.get("message", "Failed to process webhook"),
                "error": result.get("error")
            }
            
    except Exception as e:
        logger.error(f"Error processing InBody webhook: {str(e)}", exc_info=True)
        # Return 200 to prevent InBody from retrying on errors
        return {
            "success": False,
            "message": f"Error processing webhook: {str(e)}"
        }


# =====================================================
# DEVICE MANAGEMENT
# =====================================================

@router.get("/devices")
async def list_devices(
    location_id: Optional[str] = Query(None),
    user=Depends(require_roles("admin", "superadmin", "nutritionist"))
):
    """List InBody devices"""
    try:
        supabase = get_client()
        location_filter = get_location_filter(user)
        
        query = supabase.table("inbody_devices").select("*")
        
        # Apply location filter
        if location_id:
            query = query.eq("location_id", location_id)
        elif location_filter:
            query = query.eq("location_id", location_filter)
        
        query = query.eq("is_active", True).order("device_name")
        
        result = query.execute()
        return {"data": result.data or []}
        
    except Exception as e:
        logger.error(f"Error listing InBody devices: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/devices")
async def create_device(
    device_data: Dict[str, Any],
    user=Depends(require_roles("admin", "superadmin"))
):
    """Create a new InBody device"""
    try:
        location_filter = get_location_filter(user)
        
        if not device_data.get("location_id") and location_filter:
            device_data["location_id"] = location_filter
        
        device_id = create_doc("inbody_devices", device_data)
        return {"id": device_id, **device_data}
        
    except Exception as e:
        logger.error(f"Error creating InBody device: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# USER MAPPING
# =====================================================

@router.get("/user-mappings")
async def list_user_mappings(
    member_id: Optional[str] = Query(None),
    device_id: Optional[str] = Query(None),
    user=Depends(require_roles("admin", "superadmin", "nutritionist", "front_desk"))
):
    """List InBody user mappings"""
    try:
        supabase = get_client()
        location_filter = get_location_filter(user)
        
        query = supabase.table("inbody_user_mapping").select("*, members(*), inbody_devices(*)")
        
        if member_id:
            query = query.eq("member_id", member_id)
        if device_id:
            query = query.eq("device_id", device_id)
        if location_filter:
            # Filter by device location
            query = query.eq("inbody_devices.location_id", location_filter)
        
        query = query.eq("is_active", True)
        
        result = query.execute()
        return {"data": result.data or []}
        
    except Exception as e:
        logger.error(f"Error listing user mappings: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/user-mappings")
async def create_user_mapping(
    mapping_data: Dict[str, Any],
    user=Depends(require_roles("admin", "superadmin", "front_desk"))
):
    """Create InBody user mapping (link member to InBody UserID/UserToken)"""
    try:
        location_filter = get_location_filter(user)
        
        # Verify member exists and is accessible
        member = get_doc("members", mapping_data.get("member_id"))
        if not member:
            raise HTTPException(status_code=404, detail="Member not found")
        
        if location_filter and member.get("location_id") != location_filter:
            raise HTTPException(status_code=403, detail="Access denied")
        
        mapping_id = create_doc("inbody_user_mapping", mapping_data)
        return {"id": mapping_id, **mapping_data}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error creating user mapping: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# MEASUREMENTS
# =====================================================

@router.get("/measurements")
async def list_measurements(
    member_id: Optional[str] = Query(None),
    device_id: Optional[str] = Query(None),
    date_from: Optional[str] = Query(None),
    date_to: Optional[str] = Query(None),
    limit: int = Query(100, ge=1, le=1000),
    page: int = Query(1, ge=1),
    user=Depends(require_roles("admin", "superadmin", "nutritionist", "front_desk"))
):
    """List InBody measurements"""
    try:
        supabase = get_client()
        location_filter = get_location_filter(user)
        
        query = supabase.table("inbody_measurements")\
            .select("*, members(*), inbody_devices(*)")
        
        if member_id:
            query = query.eq("member_id", member_id)
        if device_id:
            query = query.eq("device_id", device_id)
        if date_from:
            query = query.gte("measurement_date", date_from)
        if date_to:
            query = query.lte("measurement_date", date_to)
        
        # Filter by location through member
        if location_filter:
            query = query.eq("members.location_id", location_filter)
        
        # Pagination
        offset = (page - 1) * limit
        query = query.order("measurement_date", desc=True)\
            .range(offset, offset + limit - 1)
        
        result = query.execute()
        
        # Get total count
        count_query = supabase.table("inbody_measurements").select("id", count="exact")
        if member_id:
            count_query = count_query.eq("member_id", member_id)
        if device_id:
            count_query = count_query.eq("device_id", device_id)
        if date_from:
            count_query = count_query.gte("measurement_date", date_from)
        if date_to:
            count_query = count_query.lte("measurement_date", date_to)
        
        count_result = count_query.execute()
        total = count_result.count if hasattr(count_result, 'count') else len(count_result.data or [])
        
        return {
            "data": result.data or [],
            "pagination": {
                "page": page,
                "limit": limit,
                "total": total,
                "total_pages": (total + limit - 1) // limit if total > 0 else 0
            }
        }
        
    except Exception as e:
        logger.error(f"Error listing measurements: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/measurements/{measurement_id}")
async def get_measurement(
    measurement_id: str,
    user=Depends(require_roles("admin", "superadmin", "nutritionist", "front_desk"))
):
    """Get a specific InBody measurement"""
    try:
        measurement = get_doc("inbody_measurements", measurement_id)
        if not measurement:
            raise HTTPException(status_code=404, detail="Measurement not found")
        
        # Check location access
        location_filter = get_location_filter(user)
        if location_filter:
            member = get_doc("members", measurement.get("member_id"))
            if member and member.get("location_id") != location_filter:
                raise HTTPException(status_code=403, detail="Access denied")
        
        return measurement
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error getting measurement: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/measurements/member/{member_id}")
async def get_member_measurements(
    member_id: str,
    limit: int = Query(50, ge=1, le=100),
    user=Depends(require_roles("admin", "superadmin", "nutritionist", "front_desk", "member"))
):
    """Get all measurements for a specific member"""
    try:
        # Check if user is member accessing their own data
        if user.get("role") == "member":
            user_member_id = user.get("member_id")
            if user_member_id != member_id:
                raise HTTPException(status_code=403, detail="Access denied")
        
        # Check location access for staff
        location_filter = get_location_filter(user)
        if location_filter:
            member = get_doc("members", member_id)
            if member and member.get("location_id") != location_filter:
                raise HTTPException(status_code=403, detail="Access denied")
        
        supabase = get_client()
        result = supabase.table("inbody_measurements")\
            .select("*, inbody_devices(*)")\
            .eq("member_id", member_id)\
            .order("measurement_date", desc=True)\
            .limit(limit)\
            .execute()
        
        return {"data": result.data or []}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error getting member measurements: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=str(e))


@router.delete("/measurements/{measurement_id}")
async def delete_measurement(
    measurement_id: str,
    user=Depends(require_roles("admin", "superadmin"))
):
    """Delete an InBody measurement"""
    try:
        measurement = get_doc("inbody_measurements", measurement_id)
        if not measurement:
            raise HTTPException(status_code=404, detail="Measurement not found")
        
        delete_doc("inbody_measurements", measurement_id)
        return {"ok": True, "message": "Measurement deleted successfully"}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error deleting measurement: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=str(e))
