from datetime import datetime, timedelta
from fastapi import APIRouter, Depends, HTTPException
from app.models.schemas import AttendanceEvent, FollowUpCreate
from app.services.supabase import create_doc, list_docs, update_doc
from app.services.supabase_client import get_client
from app.deps import get_current_user, get_location_filter


router = APIRouter(prefix="/attendance", tags=["attendance"])


@router.post("/event")
async def post_event(evt: AttendanceEvent, user=Depends(get_current_user)):
    data = evt.model_dump()
    
    # Set location_id from user context if not provided
    if not data.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            data["location_id"] = location_id
        elif user.get("role") != "superadmin":
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    
    create_doc("attendance", data)
    # keep last_attended on member
    update_doc("members", evt.member_id, {"last_attended": evt.ts.isoformat()})
    return {"ok": True}


@router.get("/")
async def get_attendance(
    dateFrom: str = None,
    dateTo: str = None,
    memberId: str = None,
    user=Depends(get_current_user)
):
    """Get attendance records (includes eSSL transaction data)"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    query = supabase.table("attendance").select(
        "*, members(first_name, last_name, email, phone), essl_transactions(log_date_time, transaction_mode, serial_number, direction)"
    ).order("check_in", desc=True)
    
    if location_filter:
        query = query.eq("location_id", location_filter)
    
    if memberId:
        query = query.eq("member_id", memberId)
    
    if dateFrom:
        query = query.gte("check_in", f"{dateFrom} 00:00:00")
    
    if dateTo:
        query = query.lte("check_in", f"{dateTo} 23:59:59")
    
    result = query.execute()
    return result.data if result.data else []


@router.get("/absent")
async def list_absent(days: int = 3, limit: int = 200, user=Depends(get_current_user)):
    """Get absent members using eSSL attendance data"""
    from app.services.followup_triggers import check_absent_members
    
    # Use eSSL-based attendance check
    absent = await check_absent_members(days=days)
    return absent[:limit] if len(absent) > limit else absent


@router.post("/followups")
async def create_followup(f: FollowUpCreate, user=Depends(get_current_user)):
    data = f.model_dump()
    data.update({"status": "pending", "created_by": user.get("uid")})
    fid = create_doc("followups", data)
    return {"id": fid}


