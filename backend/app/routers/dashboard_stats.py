"""
Dashboard Statistics using eSSL Attendance Data
Provides real-time stats based on biometric attendance
"""
from datetime import datetime, timedelta
from fastapi import APIRouter, Depends
from app.services.supabase_client import get_client
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/dashboard", tags=["dashboard"])


@router.get("/stats")
async def get_dashboard_stats(user=Depends(get_current_user)):
    """Get comprehensive dashboard statistics using eSSL attendance data"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    today = datetime.utcnow().date().isoformat()
    today_start = f"{today} 00:00:00"
    today_end = f"{today} 23:59:59"
    
    # Today's member check-ins (from eSSL)
    member_attendance_query = supabase.table("attendance").select("id", count="exact").gte("check_in", today_start).lte("check_in", today_end)
    if location_filter:
        member_attendance_query = member_attendance_query.eq("location_id", location_filter)
    member_result = member_attendance_query.execute()
    today_member_checkins = member_result.count if hasattr(member_result, 'count') else len(member_result.data or [])
    
    # Today's staff check-ins (from eSSL)
    staff_attendance_query = supabase.table("staff_attendance").select("id", count="exact").eq("date", today).not_.is_("check_in", "null")
    if location_filter:
        staff_attendance_query = staff_attendance_query.eq("location_id", location_filter)
    staff_result = staff_attendance_query.execute()
    today_staff_checkins = staff_result.count if hasattr(staff_result, 'count') else len(staff_result.data or [])
    
    # Active members (with recent eSSL attendance)
    last_7_days = (datetime.utcnow() - timedelta(days=7)).date().isoformat()
    active_members_query = supabase.table("attendance").select("member_id", count="exact").gte("check_in", f"{last_7_days} 00:00:00")
    if location_filter:
        active_members_query = active_members_query.eq("location_id", location_filter)
    active_result = active_members_query.execute()
    active_members_count = active_result.count if hasattr(active_result, 'count') else len(set([r.get("member_id") for r in (active_result.data or [])]))
    
    # Absent members (no attendance in last 3 days)
    absent_threshold = (datetime.utcnow() - timedelta(days=3)).isoformat()
    # This would need a more complex query - simplified for now
    absent_count = 0  # TODO: Implement proper absent member count
    
    # Total eSSL transactions today
    essl_transactions_query = supabase.table("essl_transactions").select("id", count="exact").gte("log_date_time", today_start).lte("log_date_time", today_end)
    essl_result = essl_transactions_query.execute()
    today_essl_transactions = essl_result.count if hasattr(essl_result, 'count') else len(essl_result.data or [])
    
    # Pending follow-ups (based on attendance patterns)
    followups_query = supabase.table("followups").select("id", count="exact").eq("status", "pending")
    if location_filter:
        followups_query = followups_query.eq("location_id", location_filter)
    followups_result = followups_query.execute()
    pending_followups = followups_result.count if hasattr(followups_result, 'count') else len(followups_result.data or [])
    
    return {
        "today_member_checkins": today_member_checkins,
        "today_staff_checkins": today_staff_checkins,
        "active_members_7days": active_members_count,
        "absent_members_3days": absent_count,
        "today_essl_transactions": today_essl_transactions,
        "pending_followups": pending_followups,
        "last_updated": datetime.utcnow().isoformat()
    }


@router.get("/attendance-trends")
async def get_attendance_trends(days: int = 7, user=Depends(get_current_user)):
    """Get attendance trends over time using eSSL data"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    trends = []
    for i in range(days):
        date = (datetime.utcnow() - timedelta(days=i)).date()
        date_start = f"{date.isoformat()} 00:00:00"
        date_end = f"{date.isoformat()} 23:59:59"
        
        query = supabase.table("attendance").select("id", count="exact").gte("check_in", date_start).lte("check_in", date_end)
        if location_filter:
            query = query.eq("location_id", location_filter)
        
        result = query.execute()
        count = result.count if hasattr(result, 'count') else len(result.data or [])
        
        trends.append({
            "date": date.isoformat(),
            "checkins": count
        })
    
    return {"trends": list(reversed(trends))}
