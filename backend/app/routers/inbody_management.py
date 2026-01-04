"""
InBody Management API
Endpoints for managing InBody devices, user mappings, and measurements
"""
from fastapi import APIRouter, Depends, HTTPException, Query
from typing import Optional, List
from datetime import datetime
import httpx
from app.services.supabase_client import get_client
from app.services.inbody_service import (
    get_member_inbody_measurements,
    get_inbody_measurement_by_id,
    create_inbody_user_mapping
)
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/inbody", tags=["inbody"])


# Device-specific routes must come before general /devices routes
# Using explicit path to avoid route conflicts
@router.get("/devices/{device_id}/users", name="fetch_device_users")
async def fetch_inbody_device_users(
    device_id: str,
    user=Depends(get_current_user)
):
    """
    Fetch users from InBody device via LookinBody API
    This endpoint attempts to fetch user list from the InBody device
    Returns empty list if credentials not configured (optional sync feature)
    """
    supabase = get_client()
    
    # Get device info
    device_result = supabase.table("inbody_devices").select("*").eq("id", device_id).single().execute()
    
    if not device_result.data:
        raise HTTPException(status_code=404, detail="Device not found")
    
    device = device_result.data
    
    # Check if device has API credentials (optional - return empty if not configured)
    missing_fields = []
    if not device.get("api_endpoint"):
        missing_fields.append("API endpoint")
    if not device.get("account_name"):
        missing_fields.append("account name")
    if not device.get("api_key"):
        missing_fields.append("API key")
    
    if missing_fields:
        # Return empty result instead of error (optional sync feature)
        return {
            "success": False,
            "device_id": device_id,
            "device_name": device.get("device_name"),
            "users": [],
            "count": 0,
            "message": f"LookinBody API credentials not configured. Missing: {', '.join(missing_fields)}. "
                      f"Manual mapping is still available. To enable sync, add credentials via PATCH /inbody/devices/{device_id}",
            "credentials_required": True,
            "missing_fields": missing_fields
        }
    
    try:
        # Attempt to fetch users from LookinBody API
        # Note: This is a placeholder - actual API endpoint may vary based on InBody API documentation
        api_url = f"{device['api_endpoint']}/api/users"  # Adjust endpoint as per InBody API docs
        
        async with httpx.AsyncClient(timeout=30.0) as client:
            response = await client.get(
                api_url,
                headers={
                    "Account": device["account_name"],
                    "API-KEY": device["api_key"],
                    "Content-Type": "application/json"
                }
            )
            
            if response.status_code == 200:
                users_data = response.json()
                
                # Return users list (format may vary based on InBody API response)
                return {
                    "success": True,
                    "device_id": device_id,
                    "device_name": device.get("device_name"),
                    "users": users_data if isinstance(users_data, list) else users_data.get("users", []),
                    "count": len(users_data) if isinstance(users_data, list) else len(users_data.get("users", []))
                }
            else:
                raise HTTPException(
                    status_code=response.status_code,
                    detail=f"InBody API error: {response.text}"
                )
    
    except httpx.TimeoutException:
        raise HTTPException(status_code=504, detail="Request to InBody device timed out")
    except httpx.RequestError as e:
        raise HTTPException(status_code=503, detail=f"Failed to connect to InBody device: {str(e)}")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error fetching users from InBody device: {str(e)}")


@router.post("/devices/{device_id}/sync-users", name="sync_device_users")
async def sync_inbody_device_users(
    device_id: str,
    user=Depends(get_current_user)
):
    """
    Sync users from InBody device and create mappings for existing members
    Matches InBody users to gym members by phone number or name
    Returns gracefully if credentials not configured (optional sync feature)
    """
    supabase = get_client()
    
    # Fetch users from device
    users_response = await fetch_inbody_device_users(device_id, user)
    
    # Check if sync is not available due to missing credentials
    if users_response.get("credentials_required") and not users_response.get("users"):
        return {
            "success": False,
            "message": f"Sync not available: {users_response.get('message', 'LookinBody API credentials not configured')}. "
                      f"Please use manual mapping instead, or configure credentials to enable sync.",
            "mappings_created": 0,
            "mappings_skipped": 0,
            "credentials_required": True,
            "missing_fields": users_response.get("missing_fields", [])
        }
    
    inbody_users = users_response.get("users", [])
    
    if not inbody_users:
        return {
            "success": True,
            "message": "No users found on InBody device",
            "mappings_created": 0,
            "mappings_skipped": 0
        }
    
    # Get all active members
    members_result = supabase.table("members").select("id, first_name, last_name, phone, email").eq("status", "active").execute()
    members = members_result.data if members_result.data else []
    
    mappings_created = 0
    mappings_skipped = 0
    
    for inbody_user in inbody_users:
        # Extract user identifier
        inbody_user_id = inbody_user.get("iD") or inbody_user.get("UserID") or inbody_user.get("user_id")
        inbody_phone = inbody_user.get("Phone") or inbody_user.get("UserToken") or inbody_user.get("phone")
        inbody_name = inbody_user.get("Name") or inbody_user.get("name")
        
        if not inbody_user_id:
            continue
        
        # Check if mapping already exists
        existing_mapping = supabase.table("inbody_user_mapping").select("id").eq("inbody_user_id", inbody_user_id).eq("device_id", device_id).execute()
        
        if existing_mapping.data and len(existing_mapping.data) > 0:
            mappings_skipped += 1
            continue
        
        # Try to match with member by phone
        matched_member = None
        if inbody_phone:
            # Normalize phone numbers (remove spaces, dashes, etc.)
            normalized_phone = inbody_phone.replace(" ", "").replace("-", "").replace("(", "").replace(")", "")
            for member in members:
                member_phone = (member.get("phone") or "").replace(" ", "").replace("-", "").replace("(", "").replace(")", "")
                if normalized_phone in member_phone or member_phone in normalized_phone:
                    matched_member = member
                    break
        
        # If no phone match, try to match by name
        if not matched_member and inbody_name:
            name_parts = inbody_name.split()
            for member in members:
                member_first = (member.get("first_name") or "").lower()
                member_last = (member.get("last_name") or "").lower()
                if len(name_parts) >= 2:
                    if member_first == name_parts[0].lower() and member_last == name_parts[-1].lower():
                        matched_member = member
                        break
        
        # Create mapping if member found
        if matched_member:
            try:
                create_inbody_user_mapping(
                    member_id=matched_member["id"],
                    inbody_user_id=inbody_user_id,
                    inbody_user_token=inbody_phone,
                    device_id=device_id
                )
                mappings_created += 1
            except Exception as e:
                # Skip if mapping creation fails
                mappings_skipped += 1
    
    return {
        "success": True,
        "message": f"Synced {len(inbody_users)} users from InBody device",
        "mappings_created": mappings_created,
        "mappings_skipped": mappings_skipped,
        "total_users": len(inbody_users)
    }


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


@router.patch("/devices/{device_id}")
async def update_inbody_device(
    device_id: str,
    device_data: dict,
    user=Depends(get_current_user)
):
    """Update an InBody device entry (including API credentials)"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    # Check if device exists
    device_result = supabase.table("inbody_devices").select("*").eq("id", device_id).single().execute()
    
    if not device_result.data:
        raise HTTPException(status_code=404, detail="Device not found")
    
    device = device_result.data
    
    # Check location access (location admins can only update their location's devices)
    if location_filter and device.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Not authorized to update this device")
    
    # Update device
    update_data = {**device_data, "updated_at": datetime.utcnow().isoformat()}
    result = supabase.table("inbody_devices").update(update_data).eq("id", device_id).execute()
    
    if result.data and len(result.data) > 0:
        return result.data[0]
    
    raise HTTPException(status_code=400, detail="Failed to update device")


@router.get("/measurements")
async def get_measurements(
    member_id: Optional[str] = Query(None),
    limit: int = Query(200, ge=1, le=1000),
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


@router.get("/measurements/{measurement_id}/raw-data")
async def get_measurement_raw_data(
    measurement_id: str,
    user=Depends(get_current_user)
):
    """Get the complete raw data JSON from an InBody measurement"""
    measurement = get_inbody_measurement_by_id(measurement_id)
    
    if not measurement:
        raise HTTPException(status_code=404, detail="Measurement not found")
    
    raw_data = measurement.get("raw_data", {})
    
    # Return formatted response with all raw data fields
    return {
        "measurement_id": measurement_id,
        "member_id": measurement.get("member_id"),
        "measurement_date": measurement.get("measurement_date"),
        "raw_data": raw_data,
        "all_fields": list(raw_data.keys()) if isinstance(raw_data, dict) else [],
        "field_count": len(raw_data) if isinstance(raw_data, dict) else 0
    }


@router.get("/measurements/raw-data/fields")
async def get_all_raw_data_fields(
    limit: int = Query(100, ge=1, le=1000),
    user=Depends(get_current_user)
):
    """
    Get all unique field names found across InBody measurement raw data
    Useful for discovering what fields are actually being sent by devices
    """
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    # Get measurements with raw_data
    query = supabase.table("inbody_measurements").select("raw_data").limit(limit)
    
    if location_filter:
        # Filter by location through members
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            query = query.in_("member_id", member_ids)
        else:
            return {
                "total_measurements": 0,
                "unique_fields": [],
                "field_frequency": {},
                "sample_raw_data": {}
            }
    
    result = query.execute()
    measurements = result.data if result.data else []
    
    # Collect all unique fields
    all_fields = set()
    field_frequency = {}
    sample_raw_data = {}
    
    for measurement in measurements:
        raw_data = measurement.get("raw_data", {})
        if isinstance(raw_data, dict):
            for field_name, field_value in raw_data.items():
                all_fields.add(field_name)
                field_frequency[field_name] = field_frequency.get(field_name, 0) + 1
                # Store sample value for each field (first occurrence)
                if field_name not in sample_raw_data:
                    sample_raw_data[field_name] = {
                        "sample_value": field_value,
                        "value_type": type(field_value).__name__
                    }
    
    return {
        "total_measurements_analyzed": len(measurements),
        "unique_fields_count": len(all_fields),
        "unique_fields": sorted(list(all_fields)),
        "field_frequency": dict(sorted(field_frequency.items(), key=lambda x: x[1], reverse=True)),
        "sample_raw_data": sample_raw_data,
        "note": "This endpoint analyzes up to the specified limit of measurements. Increase limit to see more fields."
    }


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
