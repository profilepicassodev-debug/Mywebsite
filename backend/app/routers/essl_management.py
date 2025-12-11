"""
eSSL Device and User Mapping Management
Admin endpoints for managing eSSL devices and user mappings
"""
from fastapi import APIRouter, Depends, HTTPException
from typing import Optional, List
from pydantic import BaseModel
from datetime import datetime
from app.deps import get_current_user, get_location_filter
from app.services.supabase_client import get_client

router = APIRouter(prefix="/essl", tags=["essl-management"])


class ESSLDeviceCreate(BaseModel):
    serial_number: str
    location_id: Optional[str] = None
    device_name: Optional[str] = None
    device_type: str = "biometric"
    installation_date: Optional[str] = None
    notes: Optional[str] = None


class ESSLUserMappingCreate(BaseModel):
    essl_user_id: str
    member_id: Optional[str] = None
    staff_id: Optional[str] = None
    user_type: str  # "member" or "staff"
    device_serial_number: str


@router.post("/devices")
async def create_device(device: ESSLDeviceCreate, user=Depends(get_current_user)):
    """Register a new eSSL device"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    device_data = device.model_dump()
    if location_filter and not device_data.get("location_id"):
        device_data["location_id"] = location_filter
    
    result = supabase.table("essl_devices").insert(device_data).execute()
    return result.data[0] if result.data else None


@router.get("/devices")
async def list_devices(location_id: Optional[str] = None, user=Depends(get_current_user)):
    """List all eSSL devices"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    query = supabase.table("essl_devices").select("*, locations(name, city)")
    
    if location_filter:
        query = query.eq("location_id", location_filter)
    elif location_id:
        query = query.eq("location_id", location_id)
    
    result = query.execute()
    return result.data if result.data else []


@router.post("/user-mapping")
async def create_user_mapping(mapping: ESSLUserMappingCreate, user=Depends(get_current_user)):
    """Map eSSL UserId to member or staff"""
    supabase = get_client()
    
    if mapping.user_type not in ["member", "staff"]:
        raise HTTPException(status_code=400, detail="user_type must be 'member' or 'staff'")
    
    if mapping.user_type == "member" and not mapping.member_id:
        raise HTTPException(status_code=400, detail="member_id required for member type")
    
    if mapping.user_type == "staff" and not mapping.staff_id:
        raise HTTPException(status_code=400, detail="staff_id required for staff type")
    
    mapping_data = {
        "essl_user_id": mapping.essl_user_id,
        "member_id": mapping.member_id,
        "staff_id": mapping.staff_id,
        "user_type": mapping.user_type,
        "device_serial_number": mapping.device_serial_number,
        "is_active": True
    }
    
    result = supabase.table("essl_user_mapping").insert(mapping_data).execute()
    return result.data[0] if result.data else None


@router.get("/user-mapping")
async def list_user_mappings(device_serial: Optional[str] = None, user=Depends(get_current_user)):
    """List all user mappings"""
    supabase = get_client()
    
    query = supabase.table("essl_user_mapping").select(
        "*, members(first_name, last_name, email), users(name, email)"
    ).eq("is_active", True)
    
    if device_serial:
        query = query.eq("device_serial_number", device_serial)
    
    result = query.execute()
    return result.data if result.data else []


@router.get("/transactions")
async def list_transactions(
    limit: int = 100,
    processed: Optional[bool] = None,
    user=Depends(get_current_user)
):
    """List eSSL transactions"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    query = supabase.table("essl_transactions").select(
        "*, essl_user_mapping(*, members(first_name, last_name), users(name))"
    ).order("log_date_time", desc=True).limit(limit)
    
    if processed is not None:
        query = query.eq("processed", processed)
    
    result = query.execute()
    return result.data if result.data else []


@router.get("/stats")
async def get_essl_stats(user=Depends(get_current_user)):
    """Get eSSL statistics for dashboard"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    # Total devices
    devices_query = supabase.table("essl_devices").select("id", count="exact").eq("is_active", True)
    if location_filter:
        devices_query = devices_query.eq("location_id", location_filter)
    devices_result = devices_query.execute()
    total_devices = devices_result.count if hasattr(devices_result, 'count') else len(devices_result.data or [])
    
    # Total mappings
    mappings_result = supabase.table("essl_user_mapping").select("id", count="exact").eq("is_active", True).execute()
    total_mappings = mappings_result.count if hasattr(mappings_result, 'count') else len(mappings_result.data or [])
    
    # Today's transactions
    today = datetime.utcnow().date().isoformat()
    today_start = f"{today} 00:00:00"
    today_end = f"{today} 23:59:59"
    
    transactions_query = supabase.table("essl_transactions").select("id", count="exact").gte("log_date_time", today_start).lte("log_date_time", today_end)
    if location_filter:
        # Join with devices to filter by location
        transactions_query = transactions_query  # Note: This would need a join, simplified for now
    transactions_result = transactions_query.execute()
    today_transactions = transactions_result.count if hasattr(transactions_result, 'count') else len(transactions_result.data or [])
    
    # Unprocessed transactions
    unprocessed_query = supabase.table("essl_transactions").select("id", count="exact").eq("processed", False)
    unprocessed_result = unprocessed_query.execute()
    unprocessed_count = unprocessed_result.count if hasattr(unprocessed_result, 'count') else len(unprocessed_result.data or [])
    
    return {
        "total_devices": total_devices,
        "total_mappings": total_mappings,
        "today_transactions": today_transactions,
        "unprocessed_transactions": unprocessed_count
    }
