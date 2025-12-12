"""
InBody Management API
Endpoints for managing InBody devices, user mappings, and measurements
"""
from fastapi import APIRouter, Depends, HTTPException, Query
from typing import Optional, List
from datetime import datetime
from app.services.supabase_client import get_client
from app.services.inbody_service import (
    get_member_inbody_measurements,
    get_inbody_measurement_by_id,
    create_inbody_user_mapping
)
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/inbody", tags=["inbody"])


@router.get("/devices")
async def get_inbody_devices(user=Depends(get_current_user)):
    """Get all InBody devices"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    query = supabase.table("inbody_devices").select("*").order("device_name")
    
    if location_filter:
        query = query.eq("location_id", location_filter)
    
    result = query.execute()
    return result.data if result.data else []


@router.post("/devices")
async def create_inbody_device(
    device_data: dict,
    user=Depends(get_current_user)
):
    """Create a new InBody device entry"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    # Set location if not provided
    if not device_data.get("location_id") and location_filter:
        device_data["location_id"] = location_filter
    
    result = supabase.table("inbody_devices").insert(device_data).execute()
    
    if result.data and len(result.data) > 0:
        return result.data[0]
    
    raise HTTPException(status_code=400, detail="Failed to create device")


@router.get("/measurements")
async def get_measurements(
    member_id: Optional[str] = Query(None),
    limit: int = Query(50, ge=1, le=200),
    user=Depends(get_current_user)
):
    """Get InBody measurements (optionally filtered by member)"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    query = supabase.table("inbody_measurements").select(
        "*, members(first_name, last_name, email, phone, location_id), inbody_devices(device_name, device_model), inbody_reports(*)"
    ).order("measurement_date", desc=True).limit(limit)
    
    if member_id:
        query = query.eq("member_id", member_id)
    elif location_filter:
        # Filter by location through members
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            query = query.in_("member_id", member_ids)
        else:
            return []  # No members in this location
    
    result = query.execute()
    return result.data if result.data else []


@router.get("/measurements/{measurement_id}")
async def get_measurement(
    measurement_id: str,
    user=Depends(get_current_user)
):
    """Get a specific InBody measurement with full details"""
    measurement = get_inbody_measurement_by_id(measurement_id)
    
    if not measurement:
        raise HTTPException(status_code=404, detail="Measurement not found")
    
    return measurement


@router.get("/members/{member_id}/measurements")
async def get_member_measurements(
    member_id: str,
    limit: int = Query(50, ge=1, le=200),
    user=Depends(get_current_user)
):
    """Get all InBody measurements for a specific member"""
    measurements = get_member_inbody_measurements(member_id, limit)
    return measurements


@router.post("/user-mapping")
async def create_user_mapping(
    mapping_data: dict,
    user=Depends(get_current_user)
):
    """Create mapping between InBody user and member"""
    try:
        mapping_id = create_inbody_user_mapping(
            member_id=mapping_data.get("member_id"),
            inbody_user_id=mapping_data.get("inbody_user_id"),
            inbody_user_token=mapping_data.get("inbody_user_token"),
            device_id=mapping_data.get("device_id")
        )
        return {"id": mapping_id, "message": "Mapping created successfully"}
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.get("/user-mapping")
async def get_user_mappings(
    member_id: Optional[str] = Query(None),
    user=Depends(get_current_user)
):
    """Get InBody user mappings"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    query = supabase.table("inbody_user_mapping").select(
        "*, members(first_name, last_name, email, phone), inbody_devices(device_name)"
    ).eq("is_active", True)
    
    if member_id:
        query = query.eq("member_id", member_id)
    elif location_filter:
        # Filter by location through members
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            query = query.in_("member_id", member_ids)
        else:
            return []
    
    result = query.execute()
    return result.data if result.data else []


@router.get("/stats")
async def get_inbody_stats(user=Depends(get_current_user)):
    """Get InBody statistics"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    today = datetime.utcnow().date().isoformat()
    today_start = f"{today} 00:00:00"
    today_end = f"{today} 23:59:59"
    
    # Today's measurements
    today_query = supabase.table("inbody_measurements").select("id", count="exact").gte("measurement_date", today_start).lte("measurement_date", today_end)
    if location_filter:
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            today_query = today_query.in_("member_id", member_ids)
        else:
            return {
                "today_measurements": 0,
                "total_measurements": 0,
                "total_members_with_measurements": 0
            }
    
    today_result = today_query.execute()
    today_count = today_result.count if hasattr(today_result, 'count') else len(today_result.data or [])
    
    # Total measurements
    total_query = supabase.table("inbody_measurements").select("id", count="exact")
    if location_filter and member_ids:
        total_query = total_query.in_("member_id", member_ids)
    total_result = total_query.execute()
    total_count = total_result.count if hasattr(total_result, 'count') else len(total_result.data or [])
    
    # Members with measurements
    members_with_measurements_query = supabase.table("inbody_measurements").select("member_id", count="exact")
    if location_filter and member_ids:
        members_with_measurements_query = members_with_measurements_query.in_("member_id", member_ids)
    members_result = members_with_measurements_query.execute()
    members_count = len(set([m.get("member_id") for m in (members_result.data or [])])) if members_result.data else 0
    
    return {
        "today_measurements": today_count,
        "total_measurements": total_count,
        "total_members_with_measurements": members_count,
        "last_updated": datetime.utcnow().isoformat()
    }
