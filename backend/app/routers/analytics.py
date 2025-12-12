from datetime import datetime, timedelta
from fastapi import APIRouter, Depends, Query
from app.services.supabase_client import get_client
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/analytics", tags=["analytics"])


@router.get("/dashboard")
async def get_analytics_dashboard(
    dateFrom: str = Query(None, alias="dateFrom"),
    dateTo: str = Query(None, alias="dateTo"),
    user=Depends(get_current_user)
):
    """Get analytics dashboard data"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    # Parse dates or use defaults
    try:
        if dateFrom:
            # Handle both "YYYY-MM-DD" and ISO format
            if 'T' in dateFrom or '+' in dateFrom:
                start_date = datetime.fromisoformat(dateFrom.replace('Z', '+00:00'))
            else:
                start_date = datetime.strptime(dateFrom, "%Y-%m-%d")
        else:
            start_date = datetime.utcnow() - timedelta(days=30)
        
        if dateTo:
            if 'T' in dateTo or '+' in dateTo:
                end_date = datetime.fromisoformat(dateTo.replace('Z', '+00:00'))
            else:
                end_date = datetime.strptime(dateTo, "%Y-%m-%d")
            # Include the full end date
            end_date = end_date.replace(hour=23, minute=59, second=59)
        else:
            end_date = datetime.utcnow()
    except Exception as e:
        # Fallback to defaults on parse error
        start_date = datetime.utcnow() - timedelta(days=30)
        end_date = datetime.utcnow()
    
    # Format dates for queries (TIMESTAMP fields need ISO format)
    start_iso = start_date.isoformat()
    end_iso = end_date.isoformat()
    start_str = start_date.date().isoformat()
    end_str = end_date.date().isoformat()
    
    # Total members
    members_query = supabase.table("members").select("id", count="exact")
    if location_filter:
        members_query = members_query.eq("location_id", location_filter)
    members_result = members_query.execute()
    total_members = members_result.count if hasattr(members_result, 'count') else len(members_result.data or [])
    
    # Active members
    active_query = supabase.table("members").select("id", count="exact").or_("membership_status.eq.active,status.eq.active")
    if location_filter:
        active_query = active_query.eq("location_id", location_filter)
    active_result = active_query.execute()
    active_members = active_result.count if hasattr(active_result, 'count') else len(active_result.data or [])
    
    # New members in date range (created_at is TIMESTAMP)
    new_members_query = supabase.table("members").select("id", count="exact").gte("created_at", start_iso).lte("created_at", end_iso)
    if location_filter:
        new_members_query = new_members_query.eq("location_id", location_filter)
    new_result = new_members_query.execute()
    new_members = new_result.count if hasattr(new_result, 'count') else len(new_result.data or [])
    
    # Revenue from payments in date range (payment_date is TIMESTAMP WITH TIME ZONE)
    payments_query = supabase.table("payments").select("amount").gte("payment_date", start_iso).lte("payment_date", end_iso)
    if location_filter:
        payments_query = payments_query.eq("location_id", location_filter)
    payments_result = payments_query.execute()
    revenue = sum(float(p.get("amount") or 0) for p in (payments_result.data or []))
    
    # Attendance rate (members with attendance in last 7 days / total active members)
    last_7_days = (datetime.utcnow() - timedelta(days=7)).date().isoformat()
    attendance_query = supabase.table("attendance").select("member_id").gte("check_in", f"{last_7_days} 00:00:00")
    if location_filter:
        attendance_query = attendance_query.eq("location_id", location_filter)
    attendance_result = attendance_query.execute()
    unique_attending = len(set([a.get("member_id") for a in (attendance_result.data or [])]))
    attendance_rate = (unique_attending / active_members * 100) if active_members > 0 else 0
    
    return {
        "totalMembers": total_members,
        "total_members": total_members,
        "activeMembers": active_members,
        "active_members": active_members,
        "newMembers": new_members,
        "new_members": new_members,
        "revenue": revenue,
        "attendanceRate": round(attendance_rate, 2),
        "attendance_rate": round(attendance_rate, 2),
        "dateFrom": start_str,
        "dateTo": end_str
    }


@router.get("/metrics")
async def get_analytics_metrics(
    dateFrom: str = Query(None, alias="dateFrom"),
    dateTo: str = Query(None, alias="dateTo"),
    metric: str = Query(None),
    user=Depends(get_current_user)
):
    """Get specific analytics metrics - returns monthly aggregated data"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    # Parse dates
    try:
        if dateFrom:
            if 'T' in dateFrom or '+' in dateFrom:
                start_date = datetime.fromisoformat(dateFrom.replace('Z', '+00:00'))
            else:
                start_date = datetime.strptime(dateFrom, "%Y-%m-%d")
        else:
            start_date = datetime.utcnow() - timedelta(days=180)  # Default to 6 months
        
        if dateTo:
            if 'T' in dateTo or '+' in dateTo:
                end_date = datetime.fromisoformat(dateTo.replace('Z', '+00:00'))
            else:
                end_date = datetime.strptime(dateTo, "%Y-%m-%d")
            end_date = end_date.replace(hour=23, minute=59, second=59)
        else:
            end_date = datetime.utcnow()
    except Exception as e:
        start_date = datetime.utcnow() - timedelta(days=180)
        end_date = datetime.utcnow()
    
    # Generate list of months in range
    months = []
    current = start_date.replace(day=1)
    while current <= end_date:
        months.append(current)
        # Move to next month
        if current.month == 12:
            current = current.replace(year=current.year + 1, month=1)
        else:
            current = current.replace(month=current.month + 1)
    
    result_data = []
    
    if not metric or metric == "member_growth":
        # Member growth - cumulative count up to each month
        for month in months:
            month_end = (month.replace(day=28) + timedelta(days=4)).replace(day=1) - timedelta(days=1)
            month_end = min(month_end, end_date).replace(hour=23, minute=59, second=59)
            
            query = supabase.table("members").select("id", count="exact").lte("created_at", month_end.isoformat())
            if location_filter:
                query = query.eq("location_id", location_filter)
            
            result = query.execute()
            count = result.count if hasattr(result, 'count') else len(result.data or [])
            
            result_data.append({
                "name": month.strftime("%b %Y"),
                "date": month.isoformat(),
                "members": count
            })
        
        return result_data
    
    elif metric == "revenue_trends" or metric == "revenue":
        # Revenue trends - sum of payments per month
        for month in months:
            month_start = month.replace(day=1, hour=0, minute=0, second=0)
            month_end = (month.replace(day=28) + timedelta(days=4)).replace(day=1) - timedelta(days=1)
            month_end = min(month_end, end_date).replace(hour=23, minute=59, second=59)
            
            query = supabase.table("payments").select("amount").gte("payment_date", month_start.isoformat()).lte("payment_date", month_end.isoformat())
            if location_filter:
                query = query.eq("location_id", location_filter)
            
            result = query.execute()
            total = sum(float(p.get("amount") or 0) for p in (result.data or []))
            
            result_data.append({
                "name": month.strftime("%b %Y"),
                "date": month.isoformat(),
                "revenue": total
            })
        
        return result_data
    
    return []
