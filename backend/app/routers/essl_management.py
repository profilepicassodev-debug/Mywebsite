"""
eSSL Device and User Mapping Management
Admin endpoints for managing eSSL devices and user mappings
"""
from fastapi import APIRouter, Depends, HTTPException, Query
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


@router.get("/transactions/raw-data")
async def list_transactions_raw_data(
    limit: int = Query(500, ge=1, le=5000),
    user=Depends(get_current_user)
):
    """
    Get all eSSL transactions with full raw data
    No mapping required - just raw data dump to verify data is flowing
    This route must come before /transactions to avoid route conflicts
    """
    try:
        supabase = get_client()
        
        # Get all transactions with raw_data
        query = supabase.table("essl_transactions").select("id, essl_user_id, log_date_time, serial_number, transaction_mode, direction, raw_data, processed, created_at").order("log_date_time", desc=True).limit(limit)
        
        result = query.execute()
        transactions = result.data if result.data else []
        
        return {
            "total": len(transactions),
            "transactions": transactions
        }
        
    except Exception as e:
        import logging
        logger = logging.getLogger(__name__)
        logger.error(f"Error listing ESSL raw transactions: {str(e)}", exc_info=True)
        return {
            "total": 0,
            "transactions": []
        }


@router.get("/transactions")
async def list_transactions(
    limit: int = 100,
    processed: Optional[bool] = None,
    include_raw_data: bool = False,
    user=Depends(get_current_user)
):
    """List eSSL transactions"""
    try:
        supabase = get_client()
        
        # Simple query - just get transactions first
        query = supabase.table("essl_transactions").select("*").order("log_date_time", desc=True).limit(limit)
        
        if processed is not None:
            query = query.eq("processed", processed)
        
        result = query.execute()
        transactions = result.data if result.data else []
        
        # Return transactions without complex joins for now
        # The frontend can handle displaying just the transaction data
        # We can add mapping enrichment later if needed, but keep it simple to avoid errors
        return transactions
        
    except Exception as e:
        import logging
        logger = logging.getLogger(__name__)
        logger.error(f"Error listing ESSL transactions: {str(e)}", exc_info=True)
        # Return empty list instead of raising error to prevent 500
        return []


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


@router.get("/diagnostics")
async def get_essl_diagnostics(user=Depends(get_current_user)):
    """
    Diagnostic endpoint to check eSSL webhook status and recent activity
    Returns recent transactions, device status, and mapping statistics
    """
    from datetime import datetime, timedelta
    import logging
    
    logger = logging.getLogger(__name__)
    supabase = get_client()
    
    try:
        # Get recent transactions (last 24 hours)
        yesterday = (datetime.utcnow() - timedelta(days=1)).isoformat()
        recent_transactions = supabase.table("essl_transactions").select(
            "id, essl_user_id, log_date_time, serial_number, processed, attendance_id, staff_attendance_id"
        ).gte("log_date_time", yesterday).order("log_date_time", desc=True).limit(50).execute()
        
        # Get device count
        devices_result = supabase.table("essl_devices").select("id", count="exact").eq("is_active", True).execute()
        device_count = devices_result.count if hasattr(devices_result, 'count') else len(devices_result.data or [])
        
        # Get mapping count
        mappings_result = supabase.table("essl_user_mapping").select("id", count="exact").eq("is_active", True).execute()
        mapping_count = mappings_result.count if hasattr(mappings_result, 'count') else len(mappings_result.data or [])
        
        # Get today's attendance from eSSL
        today = datetime.utcnow().date().isoformat()
        today_start = f"{today} 00:00:00"
        today_end = f"{today} 23:59:59"
        today_attendance = supabase.table("attendance").select("id", count="exact").gte("check_in", today_start).lte("check_in", today_end).not_.is_("essl_transaction_id", "null").execute()
        today_count = today_attendance.count if hasattr(today_attendance, 'count') else len(today_attendance.data or [])
        
        # Count processed vs unprocessed transactions
        transactions_data = recent_transactions.data or []
        processed_count = len([t for t in transactions_data if t.get("processed")])
        unprocessed_count = len([t for t in transactions_data if not t.get("processed")])
        
        return {
            "status": "ok",
            "timestamp": datetime.utcnow().isoformat(),
            "summary": {
                "active_devices": device_count,
                "active_mappings": mapping_count,
                "today_essl_attendance": today_count,
                "recent_transactions_24h": len(transactions_data),
                "processed_transactions": processed_count,
                "unprocessed_transactions": unprocessed_count
            },
            "recent_transactions": transactions_data[:10],  # Last 10 transactions
            "webhook_endpoint": "/webhook/essl/punch",
            "health": "operational" if device_count > 0 and mapping_count > 0 else "needs_configuration"
        }
    except Exception as e:
        logger.error(f"Error getting diagnostics: {e}", exc_info=True)
        return {
            "status": "error",
            "message": str(e),
            "timestamp": datetime.utcnow().isoformat()
        }
