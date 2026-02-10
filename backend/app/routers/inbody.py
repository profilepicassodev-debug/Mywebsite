"""
InBody WebAPI Integration Router
Handles webhooks, device management, and measurement data
"""
from fastapi import APIRouter, Depends, HTTPException, Request, Header, Query
from typing import Optional, Dict, Any
from pydantic import BaseModel
from datetime import datetime, timedelta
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
        
        # Filter by location through device (measurements are always linked to devices)
        # This is more reliable than filtering by member location since not all measurements have members
        if location_filter:
            # First get device IDs for this location
            devices_result = supabase.table("inbody_devices")\
                .select("id")\
                .eq("location_id", location_filter)\
                .eq("is_active", True)\
                .execute()
            device_ids = [d.get("id") for d in (devices_result.data or [])]
            if device_ids:
                query = query.in_("device_id", device_ids)
            else:
                # No devices in this location, return empty
                return {
                    "data": [],
                    "pagination": {
                        "page": page,
                        "limit": limit,
                        "total": 0,
                        "total_pages": 0
                    }
                }
        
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
        
        # Apply location filter to count query
        if location_filter:
            # Filter by device location (measurements are linked to devices)
            # We need to join with devices table for location filter
            # For count, we'll use a subquery approach
            devices_result = supabase.table("inbody_devices")\
                .select("id")\
                .eq("location_id", location_filter)\
                .eq("is_active", True)\
                .execute()
            device_ids = [d.get("id") for d in (devices_result.data or [])]
            if device_ids:
                count_query = count_query.in_("device_id", device_ids)
            else:
                # No devices in this location, return 0
                return {
                    "data": [],
                    "pagination": {
                        "page": page,
                        "limit": limit,
                        "total": 0,
                        "total_pages": 0
                    }
                }
        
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


# IMPORTANT: More specific routes must come before generic routes
# /measurements/{measurement_id}/refresh must come before /measurements/{measurement_id}
@router.post("/measurements/{measurement_id}/refresh")
async def refresh_measurement_details(
    measurement_id: str,
    user=Depends(require_roles("admin", "superadmin", "nutritionist"))
):
    """
    Refresh detailed measurement data from InBody API
    
    This endpoint fetches the complete result sheet data for an existing measurement
    that may have been stored with only webhook data.
    """
    try:
        supabase = get_client()
        
        # Get measurement
        measurement = get_doc("inbody_measurements", measurement_id)
        if not measurement:
            raise HTTPException(status_code=404, detail="Measurement not found")
        
        # Check location access
        location_filter = get_location_filter(user)
        if location_filter:
            device = get_doc("inbody_devices", measurement.get("device_id"))
            member = get_doc("members", measurement.get("member_id"))
            device_location = device.get("location_id") if device else None
            member_location = member.get("location_id") if member else None
            if device_location != location_filter and member_location != location_filter:
                raise HTTPException(status_code=403, detail="Access denied")
        
        # Get device configuration
        device_id = measurement.get("device_id")
        if not device_id:
            raise HTTPException(status_code=400, detail="Measurement has no device_id")
        
        device = get_doc("inbody_devices", device_id)
        if not device:
            raise HTTPException(status_code=404, detail="Device not found")
        
        # Get measurement datetime from measurement_date or raw_data
        measurement_date = measurement.get("measurement_date")
        test_datetime = None
        
        if measurement_date:
            try:
                dt = datetime.fromisoformat(str(measurement_date).replace('Z', '+00:00'))
                test_datetime = dt.strftime("%Y%m%d%H%M%S")
            except:
                pass
        
        # Try to get from raw_data if available
        raw_data = measurement.get("raw_data", {})
        if not test_datetime and raw_data.get("TestDatetimes"):
            test_datetime = raw_data.get("TestDatetimes")
        
        if not test_datetime:
            raise HTTPException(status_code=400, detail="Could not determine test datetime from measurement")
        
        # Get user identifiers
        user_id = measurement.get("inbody_user_id") or raw_data.get("UserID")
        user_token = raw_data.get("TelHP") or raw_data.get("UserToken")
        
        if not user_id and not user_token:
            raise HTTPException(status_code=400, detail="Measurement has no UserID or UserToken")
        
        # Fetch detailed data from InBody API
        detailed_data = await InBodyService.fetch_measurement_details(
            device=device,
            user_id=user_id,
            user_token=user_token,
            test_datetime=test_datetime
        )
        
        if not detailed_data:
            raise HTTPException(status_code=404, detail="Could not fetch detailed data from InBody API. Check API credentials and IP whitelist.")
        
        # Extract metrics from detailed data
        extracted_metrics = InBodyService.extract_metrics(detailed_data)
        
        # Update measurement with detailed data
        update_data = {
            "raw_data": {
                **detailed_data,  # Full result sheet data
                **raw_data,  # Keep original webhook data
                "webhook_data": raw_data,  # Preserve original
                "refreshed_at": datetime.utcnow().isoformat()
            },
            **extracted_metrics  # Update extracted columns
        }
        
        # Update in database
        update_doc("inbody_measurements", measurement_id, update_data)
        
        logger.info(f"Refreshed detailed data for measurement {measurement_id}")
        
        return {
            "success": True,
            "message": "Measurement data refreshed successfully",
            "measurement_id": measurement_id,
            "has_detailed_data": bool(detailed_data),
            "data_keys": list(detailed_data.keys())[:20] if detailed_data else []
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error refreshing measurement details: {str(e)}", exc_info=True)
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
            # Check both member location and device location
            device = get_doc("inbody_devices", measurement.get("device_id"))
            member = get_doc("members", measurement.get("member_id"))
            device_location = device.get("location_id") if device else None
            member_location = member.get("location_id") if member else None
            if device_location != location_filter and member_location != location_filter:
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


# =====================================================
# SYNC FROM INBODY API (Direct API Integration)
# =====================================================

@router.post("/sync")
async def sync_from_api(
    device_id: Optional[str] = Query(None),
    date: Optional[str] = Query(None, description="Date to sync in format YYYYMMDD (e.g., 20250101). If not provided, syncs today."),
    date_from: Optional[str] = Query(None, description="Start date for range sync (format: YYYYMMDDHHmmss)"),
    date_to: Optional[str] = Query(None, description="End date for range sync (format: YYYYMMDDHHmmss)"),
    sync_mode: str = Query("auto", description="Sync mode: 'auto' (use GetTodayMeasurements if date provided, else sync by user), 'date' (sync by date), 'user' (sync by user mappings)"),
    sync_historical: bool = Query(False, description="If True, sync all historical data for all user mappings (ignores date filters)"),
    days_back: Optional[int] = Query(None, ge=1, le=365, description="Number of days back to sync (for historical data)"),
    user=Depends(require_roles("admin", "superadmin", "nutritionist"))
):
    """
    Sync measurements directly from InBody API
    
    This endpoint fetches data directly from InBody API dashboard and syncs it to the database.
    Supports multiple sync strategies:
    - Date-based sync: Uses GetTodayMeasurements to fetch all measurements for a specific date (most efficient)
    - User-based sync: Syncs measurements for each mapped user using GetDatetimes/GetDatetimesByID
    
    Query Parameters:
        - device_id: Optional device ID to sync (if not provided, syncs all active devices)
        - date: Date to sync in format YYYYMMDD (e.g., 20250101). Uses GetTodayMeasurements (most efficient)
        - date_from: Optional start date for range sync (format: YYYYMMDDHHmmss)
        - date_to: Optional end date for range sync (format: YYYYMMDDHHmmss)
        - sync_mode: 'auto', 'date', or 'user' (default: 'auto')
    """
    try:
        supabase = get_client()
        location_filter = get_location_filter(user)
        
        # Get devices to sync
        query = supabase.table("inbody_devices").select("*").eq("is_active", True)
        
        if device_id:
            query = query.eq("id", device_id)
        if location_filter:
            query = query.eq("location_id", location_filter)
        
        devices_result = query.execute()
        devices = devices_result.data or []
        
        if not devices:
            return {
                "success": False,
                "message": "No active devices found to sync",
                "synced": 0
            }
        
        # Handle historical sync mode
        if sync_historical:
            # Sync all historical data for all user mappings
            total_synced = 0
            total_errors = 0
            results = []
            
            for device in devices:
                try:
                    # Get all user mappings for this device
                    mappings_result = supabase.table("inbody_user_mapping")\
                        .select("*")\
                        .eq("device_id", device.get("id"))\
                        .eq("is_active", True)\
                        .execute()
                    
                    mappings = mappings_result.data or []
                    
                    if not mappings:
                        logger.info(f"No user mappings found for device {device.get('device_serial')}, skipping")
                        continue
                    
                    device_synced = 0
                    device_errors = 0
                    
                    # Sync measurements for each mapped user (all historical data)
                    for mapping in mappings:
                        user_id = mapping.get("inbody_user_id")
                        user_token = mapping.get("inbody_user_token")
                        member_id = mapping.get("member_id")
                        
                        if not user_id and not user_token:
                            continue
                        
                        try:
                            sync_result = await InBodyService.sync_user_measurements(
                                device=device,
                                user_id=user_id,
                                user_token=user_token,
                                member_id=member_id,
                                date_from=None,  # No date filter = all historical data
                                date_to=None
                            )
                            
                            if sync_result.get("success"):
                                device_synced += sync_result.get("synced_count", 0)
                            else:
                                device_errors += 1
                                logger.warning(f"Failed to sync historical data for user {user_id or user_token}: {sync_result.get('message')}")
                        
                        except Exception as sync_error:
                            device_errors += 1
                            logger.error(f"Error syncing historical data for user {user_id or user_token}: {str(sync_error)}")
                    
                    total_synced += device_synced
                    total_errors += device_errors
                    
                    results.append({
                        "device_id": device.get("id"),
                        "device_name": device.get("device_name"),
                        "device_serial": device.get("device_serial"),
                        "synced": device_synced,
                        "errors": device_errors,
                        "sync_type": "historical_user_based"
                    })
                    
                    # Update device last_sync timestamp
                    supabase.table("inbody_devices")\
                        .update({"last_sync": datetime.utcnow().isoformat()})\
                        .eq("id", device.get("id"))\
                        .execute()
                
                except Exception as device_error:
                    total_errors += 1
                    logger.error(f"Error syncing device {device.get('device_serial')}: {str(device_error)}")
                    results.append({
                        "device_id": device.get("id"),
                        "device_name": device.get("device_name"),
                        "device_serial": device.get("device_serial"),
                        "synced": 0,
                        "errors": 1,
                        "error": str(device_error),
                        "sync_type": "historical_user_based"
                    })
            
            return {
                "success": True,
                "message": f"Historical sync completed. Synced {total_synced} measurements with {total_errors} errors.",
                "total_synced": total_synced,
                "total_errors": total_errors,
                "sync_mode": "historical",
                "devices": results
            }
        
        # Normalize date format
        sync_date = None
        if date:
            # Convert YYYY-MM-DD to YYYYMMDD if needed
            if len(date) == 10 and '-' in date:
                sync_date = date.replace('-', '')
            elif len(date) == 8:
                sync_date = date
            else:
                # Try to parse and convert
                try:
                    parsed_date = datetime.strptime(date, "%Y-%m-%d")
                    sync_date = parsed_date.strftime("%Y%m%d")
                except:
                    sync_date = date
        elif days_back:
            # If days_back is provided, calculate the date range
            today = datetime.utcnow()
            sync_date = (today - timedelta(days=days_back - 1)).strftime("%Y%m%d")
        
        # Determine sync mode
        use_date_sync = False
        if sync_mode == "date" or (sync_mode == "auto" and sync_date):
            use_date_sync = True
        
        total_synced = 0
        total_errors = 0
        results = []
        
        for device in devices:
            try:
                device_synced = 0
                device_errors = 0
                device_errors_list = []
                
                if use_date_sync:
                    # Use GetTodayMeasurements for efficient date-based sync
                    # If days_back is provided, sync multiple days
                    if days_back and days_back > 1:
                        for day_offset in range(days_back):
                            day_sync_date = (datetime.utcnow() - timedelta(days=day_offset)).strftime("%Y%m%d")
                            sync_result = await InBodyService.sync_all_measurements(
                                device=device,
                                date=day_sync_date
                            )
                            
                            if sync_result.get("success"):
                                device_synced += sync_result.get("synced_count", 0)
                                if sync_result.get("errors"):
                                    device_errors_list.extend(sync_result.get("errors", []))
                                    device_errors = len(device_errors_list)
                            else:
                                device_errors += 1
                                device_errors_list.append(f"Date {day_sync_date}: {sync_result.get('message', 'Unknown error')}")
                                logger.warning(f"Failed to sync device {device.get('device_serial')} for date {day_sync_date}: {sync_result.get('message')}")
                    else:
                        sync_result = await InBodyService.sync_all_measurements(
                            device=device,
                            date=sync_date
                        )
                        
                        if sync_result.get("success"):
                            device_synced = sync_result.get("synced_count", 0)
                            if sync_result.get("errors"):
                                device_errors_list.extend(sync_result.get("errors", []))
                                device_errors = len(device_errors_list)
                        else:
                            device_errors += 1
                            device_errors_list.append(sync_result.get("message", "Unknown error"))
                            logger.warning(f"Failed to sync device {device.get('device_serial')}: {sync_result.get('message')}")
                
                else:
                    # Use user-based sync (for historical data or when date not specified)
                    mappings_result = supabase.table("inbody_user_mapping")\
                        .select("*")\
                        .eq("device_id", device.get("id"))\
                        .eq("is_active", True)\
                        .execute()
                    
                    mappings = mappings_result.data or []
                    
                    if not mappings:
                        logger.info(f"No user mappings found for device {device.get('device_serial')}, skipping user-based sync")
                    else:
                        # Sync measurements for each mapped user
                        for mapping in mappings:
                            user_id = mapping.get("inbody_user_id")
                            user_token = mapping.get("inbody_user_token")
                            member_id = mapping.get("member_id")
                            
                            if not user_id and not user_token:
                                continue
                            
                            try:
                                sync_result = await InBodyService.sync_user_measurements(
                                    device=device,
                                    user_id=user_id,
                                    user_token=user_token,
                                    member_id=member_id,
                                    date_from=date_from,
                                    date_to=date_to
                                )
                                
                                if sync_result.get("success"):
                                    device_synced += sync_result.get("synced_count", 0)
                                    if sync_result.get("errors"):
                                        device_errors_list.extend(sync_result.get("errors", []))
                                else:
                                    device_errors += 1
                                    device_errors_list.append(f"User {user_id or user_token}: {sync_result.get('message', 'Unknown error')}")
                                    logger.warning(f"Failed to sync for user {user_id or user_token}: {sync_result.get('message')}")
                            
                            except Exception as sync_error:
                                device_errors += 1
                                device_errors_list.append(f"User {user_id or user_token}: {str(sync_error)}")
                                logger.error(f"Error syncing user {user_id or user_token}: {str(sync_error)}")
                
                total_synced += device_synced
                total_errors += device_errors
                
                results.append({
                    "device_id": device.get("id"),
                    "device_name": device.get("device_name"),
                    "device_serial": device.get("device_serial"),
                    "synced": device_synced,
                    "errors": device_errors,
                    "error_details": device_errors_list if device_errors_list else None
                })
                
                # Update device last_sync timestamp
                supabase.table("inbody_devices")\
                    .update({"last_sync": datetime.utcnow().isoformat()})\
                    .eq("id", device.get("id"))\
                    .execute()
            
            except Exception as device_error:
                total_errors += 1
                logger.error(f"Error syncing device {device.get('device_serial')}: {str(device_error)}")
                results.append({
                    "device_id": device.get("id"),
                    "device_name": device.get("device_name"),
                    "device_serial": device.get("device_serial"),
                    "synced": 0,
                    "errors": 1,
                    "error": str(device_error)
                })
        
        return {
            "success": True,
            "message": f"Sync completed. Synced {total_synced} measurements with {total_errors} errors.",
            "total_synced": total_synced,
            "total_errors": total_errors,
            "sync_mode": "date" if use_date_sync else "user",
            "sync_date": sync_date,
            "devices": results
        }
        
    except Exception as e:
        logger.error(f"Error syncing from InBody API: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# GET OUTBOUND IP (For IP Whitelisting)
# =====================================================

@router.get("/get-ip")
async def get_outbound_ip(
    user=Depends(require_roles("admin", "superadmin"))
):
    """
    Get the outbound IP address of this server
    
    This endpoint makes a test call to InBody API to determine
    what IP address InBody sees when your backend makes requests.
    
    Use this IP address to whitelist in InBody dashboard.
    """
    """
    Get the outbound IP address of this server
    
    This endpoint makes a test call to InBody API to determine
    what IP address InBody sees when your backend makes requests.
    
    Use this IP address to whitelist in InBody dashboard.
    """
    try:
        import httpx
        
        # Make a test request to a service that returns your IP
        async with httpx.AsyncClient(timeout=10.0) as client:
            # Try multiple IP detection services
            ip_services = [
                "https://api.ipify.org?format=json",
                "https://ifconfig.me/ip",
                "https://icanhazip.com",
            ]
            
            detected_ips = []
            for service_url in ip_services:
                try:
                    response = await client.get(service_url)
                    if response.status_code == 200:
                        ip = response.text.strip()
                        # Handle JSON response
                        if ip.startswith('{'):
                            import json
                            ip = json.loads(ip).get('ip', ip)
                        if ip and ip not in detected_ips:
                            detected_ips.append(ip)
                except:
                    continue
            
            if detected_ips:
                return {
                    "success": True,
                    "outbound_ips": detected_ips,
                    "primary_ip": detected_ips[0],
                    "message": f"Whitelist this IP in InBody dashboard: {detected_ips[0]}",
                    "note": "Vercel may use multiple IPs. If one doesn't work, try the others."
                }
            else:
                return {
                    "success": False,
                    "message": "Could not detect outbound IP. Check Vercel logs or contact support."
                }
                
    except Exception as e:
        logger.error(f"Error getting outbound IP: {str(e)}", exc_info=True)
        return {
            "success": False,
            "message": f"Error: {str(e)}",
            "note": "You may need to check Vercel deployment logs or contact InBody support for IP whitelisting"
        }


@router.get("/get-ip-public")
async def get_outbound_ip_public():
    """
    PUBLIC endpoint to get the outbound IP address (no auth required)
    """
    try:
        import httpx
        
        async with httpx.AsyncClient(timeout=10.0) as client:
            ip_services = [
                "https://api.ipify.org?format=json",
                "https://ifconfig.me/ip",
                "https://icanhazip.com",
            ]
            
            detected_ips = []
            for service_url in ip_services:
                try:
                    response = await client.get(service_url)
                    if response.status_code == 200:
                        ip = response.text.strip()
                        if ip.startswith('{'):
                            import json
                            ip = json.loads(ip).get('ip', ip)
                        if ip and ip not in detected_ips:
                            detected_ips.append(ip)
                except:
                    continue
            
            if detected_ips:
                return {
                    "success": True,
                    "outbound_ips": detected_ips,
                    "primary_ip": detected_ips[0],
                    "message": f"Whitelist this IP in InBody dashboard: {detected_ips[0]}"
                }
            else:
                return {
                    "success": False,
                    "message": "Could not detect outbound IP"
                }
                
    except Exception as e:
        logger.error(f"Error getting outbound IP: {str(e)}", exc_info=True)
        return {
            "success": False,
            "message": f"Error: {str(e)}"
        }


# =====================================================
# AUTOMATIC SYNC ENDPOINT (For Cron Jobs)
# =====================================================

@router.post("/auto-sync")
@router.get("/auto-sync")  # Support both GET and POST for cron jobs
async def auto_sync_measurements(
    secret: Optional[str] = Query(None, description="Secret key for cron job authentication"),
    days_back: int = Query(1, ge=1, le=30, description="Number of days back to sync (default: 1, max: 30 for historical data)"),
    sync_historical: bool = Query(False, description="If True, also sync all user mappings for historical data")
):
    """
    Automatic sync endpoint for cron jobs/scheduled tasks
    
    This endpoint syncs measurements automatically without requiring authentication.
    It's designed to be called by Vercel Cron Jobs or similar scheduled task services.
    
    Syncs:
    1. Date-based sync: Uses GetTodayMeasurements for last N days (fast, efficient)
    2. Historical sync: If sync_historical=True, also syncs all user mappings for complete historical data
    
    Query Parameters:
        - secret: Secret key for authentication (set in env: INBODY_AUTO_SYNC_SECRET)
        - days_back: Number of days back to sync (default: 1, max: 30)
        - sync_historical: If True, also sync all user mappings for complete historical data
    
    Returns:
        dict: Sync results for all active devices
    """
    try:
        # Verify secret key
        expected_secret = os.getenv("INBODY_AUTO_SYNC_SECRET")
        if expected_secret and secret != expected_secret:
            raise HTTPException(status_code=401, detail="Invalid secret key")
        
        supabase = get_client()
        
        # Get all active devices
        devices_result = supabase.table("inbody_devices").select("*").eq("is_active", True).execute()
        devices = devices_result.data or []
        
        if not devices:
            return {
                "success": True,
                "message": "No active devices found",
                "total_synced": 0,
                "devices": []
            }
        
        total_synced = 0
        results = []
        today = datetime.utcnow()
        
        # Phase 1: Date-based sync (fast, efficient) - sync last N days
        for day_offset in range(days_back):
            sync_date = (today - timedelta(days=day_offset)).strftime("%Y%m%d")
            
            for device in devices:
                try:
                    sync_result = await InBodyService.sync_all_measurements(
                        device=device,
                        date=sync_date
                    )
                    
                    if sync_result.get("success"):
                        device_synced = sync_result.get("synced_count", 0)
                        total_synced += device_synced
                        
                        results.append({
                            "device_id": device.get("id"),
                            "device_name": device.get("device_name"),
                            "device_serial": device.get("device_serial"),
                            "date": sync_date,
                            "synced": device_synced,
                            "sync_type": "date_based",
                            "success": True
                        })
                    else:
                        results.append({
                            "device_id": device.get("id"),
                            "device_name": device.get("device_name"),
                            "device_serial": device.get("device_serial"),
                            "date": sync_date,
                            "synced": 0,
                            "sync_type": "date_based",
                            "success": False,
                            "error": sync_result.get("message")
                        })
                        
                except Exception as device_error:
                    logger.error(f"Error syncing device {device.get('device_serial')} for date {sync_date}: {str(device_error)}")
                    results.append({
                        "device_id": device.get("id"),
                        "device_name": device.get("device_name"),
                        "device_serial": device.get("device_serial"),
                        "date": sync_date,
                        "synced": 0,
                        "sync_type": "date_based",
                        "success": False,
                        "error": str(device_error)
                    })
        
        # Phase 2: Historical sync via user mappings (if enabled)
        if sync_historical:
            logger.info("Starting historical sync via user mappings...")
            for device in devices:
                try:
                    # Get all user mappings for this device
                    mappings_result = supabase.table("inbody_user_mapping")\
                        .select("*")\
                        .eq("device_id", device.get("id"))\
                        .eq("is_active", True)\
                        .execute()
                    
                    mappings = mappings_result.data or []
                    
                    if not mappings:
                        continue
                    
                    device_historical_synced = 0
                    for mapping in mappings:
                        user_id = mapping.get("inbody_user_id")
                        user_token = mapping.get("inbody_user_token")
                        member_id = mapping.get("member_id")
                        
                        if not user_id and not user_token:
                            continue
                        
                        try:
                            # Sync all historical data for this user (no date filter)
                            sync_result = await InBodyService.sync_user_measurements(
                                device=device,
                                user_id=user_id,
                                user_token=user_token,
                                member_id=member_id,
                                date_from=None,  # No date filter = all historical data
                                date_to=None
                            )
                            
                            if sync_result.get("success"):
                                device_historical_synced += sync_result.get("synced_count", 0)
                                total_synced += sync_result.get("synced_count", 0)
                                
                        except Exception as user_sync_error:
                            logger.warning(f"Error syncing historical data for user {user_id or user_token}: {str(user_sync_error)}")
                    
                    if device_historical_synced > 0:
                        results.append({
                            "device_id": device.get("id"),
                            "device_name": device.get("device_name"),
                            "device_serial": device.get("device_serial"),
                            "synced": device_historical_synced,
                            "sync_type": "historical_user_based",
                            "success": True
                        })
                        
                except Exception as device_error:
                    logger.error(f"Error in historical sync for device {device.get('device_serial')}: {str(device_error)}")
        
        return {
            "success": True,
            "message": f"Auto-sync completed. Synced {total_synced} measurements across {len(devices)} device(s) for last {days_back} day(s)" + (" + historical data" if sync_historical else ""),
            "total_synced": total_synced,
            "days_synced": days_back,
            "historical_sync": sync_historical,
            "devices": results
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error in auto-sync: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=str(e))
