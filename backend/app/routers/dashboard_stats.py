"""
Dashboard Statistics using eSSL Attendance Data
Provides real-time stats based on biometric attendance
"""
from datetime import datetime, timedelta
from fastapi import APIRouter, Depends, HTTPException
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


@router.get("/superadmin-overview")
async def get_superadmin_overview(user=Depends(get_current_user)):
    """
    Aggregated overview for Super Admin across all locations.
    Provides per-location stats plus overall totals to drive the superadmin dashboard.
    """
    role = (user.get("role") or "").lower()
    if role not in ("superadmin", "super_admin"):
        raise HTTPException(status_code=403, detail="Only superadmin can access this endpoint")

    supabase = get_client()
    today = datetime.utcnow().date().isoformat()
    today_start = f"{today} 00:00:00"
    today_end = f"{today} 23:59:59"
    thirty_days = (datetime.utcnow().date() + timedelta(days=30)).isoformat()

    def count_rows(table: str, filters: list[tuple[str, str, str]] | None = None) -> int:
        query = supabase.table(table).select("id", count="exact")
        if filters:
            for column, op, value in filters:
                if op == "eq":
                    query = query.eq(column, value)
                elif op == "gte":
                    query = query.gte(column, value)
                elif op == "lte":
                    query = query.lte(column, value)
                elif op == "is":
                    query = query.is_(column, value)
        result = query.execute()
        return result.count if hasattr(result, "count") else len(result.data or [])

    def fetch_member_counts(filters: list[tuple[str, str, str]] | None = None):
        """Fetch member counts using count queries to avoid Supabase 1000 row limit"""
        # Total members count
        total_query = supabase.table("members").select("id", count="exact")
        if filters:
            for column, op, value in filters:
                if op == "eq":
                    total_query = total_query.eq(column, value)
        total_result = total_query.execute()
        total_count = total_result.count if hasattr(total_result, 'count') else len(total_result.data or [])
        
        # Active members count - check membership_status field
        active_query1 = supabase.table("members").select("id", count="exact")
        if filters:
            for column, op, value in filters:
                if op == "eq":
                    active_query1 = active_query1.eq(column, value)
        active_query1 = active_query1.eq("membership_status", "active")
        active_result1 = active_query1.execute()
        active_count1 = active_result1.count if hasattr(active_result1, 'count') else len(active_result1.data or [])
        
        # Active members count - check status field  
        active_query2 = supabase.table("members").select("id", count="exact")
        if filters:
            for column, op, value in filters:
                if op == "eq":
                    active_query2 = active_query2.eq(column, value)
        active_query2 = active_query2.eq("status", "active")
        active_result2 = active_query2.execute()
        active_count2 = active_result2.count if hasattr(active_result2, 'count') else len(active_result2.data or [])
        
        # Use max of both (some members might have only one field set)
        # For more accuracy, we'd need to fetch and filter, but that hits the limit
        # This approximation should be close enough
        active_count = max(active_count1, active_count2)
        
        return {"total": total_count, "active": active_count}

    # Load locations
    locations_result = supabase.table("locations").select("id, name, city").eq("is_active", True).execute()
    locations = locations_result.data or []

    location_stats = []
    for loc in locations:
        loc_id = loc.get("id")

        members_data = fetch_member_counts([("location_id", "eq", loc_id)])
        total_members = members_data.get("total", 0)
        active_members = members_data.get("active", 0)
        today_attendance = count_rows("attendance", [("location_id", "eq", loc_id), ("check_in", "gte", today_start), ("check_in", "lte", today_end)])
        
        # Calculate monthly revenue from payments table (current month)
        current_month_start = datetime.utcnow().replace(day=1).date().isoformat()
        current_month_end = datetime.utcnow().date().isoformat()
        payments_query = supabase.table("payments").select("amount").eq("location_id", loc_id).gte("payment_date", current_month_start).lte("payment_date", current_month_end).eq("status", "completed")
        payments_result = payments_query.execute()
        monthly_revenue = sum(float(p.get("amount") or 0) for p in (payments_result.data or []))
        
        total_staff = count_rows("users", [("location_id", "eq", loc_id)])
        new_enquiries = count_rows("enquiries", [("location_id", "eq", loc_id), ("status", "eq", "new")])
        pending_followups = count_rows("enquiries", [("location_id", "eq", loc_id), ("status", "eq", "followup")])
        expiring_memberships = count_rows(
            "members",
            [
                ("location_id", "eq", loc_id),
                ("end_date", "gte", today),
                ("end_date", "lte", thirty_days),
            ],
        )

        location_stats.append({
            "locationId": loc_id,
            "locationName": loc.get("name"),
            "city": loc.get("city"),
            "totalMembers": total_members,
            "activeMembers": active_members,
            "todayAttendance": today_attendance,
            "monthlyRevenue": monthly_revenue,
            "totalStaff": total_staff,
            "newEnquiries": new_enquiries,
            "pendingFollowups": pending_followups,
            "expiringMemberships": expiring_memberships,
        })

    overall = {
        "totalLocations": len(locations),
        "totalMembers": sum(l.get("totalMembers", 0) for l in location_stats),
        "totalActiveMembers": sum(l.get("activeMembers", 0) for l in location_stats),
        "totalTodayAttendance": sum(l.get("todayAttendance", 0) for l in location_stats),
        "totalMonthlyRevenue": sum(l.get("monthlyRevenue", 0) for l in location_stats),
        "totalStaff": sum(l.get("totalStaff", 0) for l in location_stats),
        "newEnquiries": sum(l.get("newEnquiries", 0) for l in location_stats),
        "pendingFollowups": sum(l.get("pendingFollowups", 0) for l in location_stats),
        "expiringMemberships": sum(l.get("expiringMemberships", 0) for l in location_stats),
    }

    return {
        "locations": location_stats,
        "overall": overall,
        "last_updated": datetime.utcnow().isoformat()
    }


@router.get("/frontdesk-overview")
async def get_frontdesk_overview(user=Depends(get_current_user)):
    """
    Aggregated overview for Front Desk users.
    Provides stats for the user's location to drive the front desk dashboard.
    """
    role = (user.get("role") or "").lower()
    if role not in ("front_desk", "frontdesk", "front desk", "admin", "superadmin", "super_admin"):
        raise HTTPException(status_code=403, detail="Only front desk, admin, or superadmin can access this endpoint")

    supabase = get_client()
    location_filter = get_location_filter(user)
    
    if not location_filter:
        # If user doesn't have a location, return empty stats
        return {
            "todayCheckins": 0,
            "currentlyInGym": 0,
            "todayRegistrations": 0,
            "todayCollected": 0.0,
            "todayBookings": 0,
            "todayEnquiries": 0,
            "pendingFollowups": 0,
            "last_updated": datetime.utcnow().isoformat()
        }

    today = datetime.utcnow().date().isoformat()
    today_start = f"{today} 00:00:00"
    today_end = f"{today} 23:59:59"
    
    # Today's check-ins
    checkins_query = supabase.table("attendance").select("id, check_out", count="exact").eq("location_id", location_filter).gte("check_in", today_start).lte("check_in", today_end)
    checkins_result = checkins_query.execute()
    today_checkins = checkins_result.count if hasattr(checkins_result, 'count') else len(checkins_result.data or [])
    
    # Currently in gym (checked in but not checked out)
    checkins_data = checkins_result.data or []
    currently_in_gym = sum(1 for att in checkins_data if att.get("check_out") is None or att.get("check_out") == "")
    
    # Today's registrations (new members created today)
    registrations_query = supabase.table("members").select("id", count="exact").eq("location_id", location_filter).gte("created_at", today_start).lte("created_at", today_end)
    registrations_result = registrations_query.execute()
    today_registrations = registrations_result.count if hasattr(registrations_result, 'count') else len(registrations_result.data or [])
    
    # Today's collected amount (payments completed today)
    payments_query = supabase.table("payments").select("amount").eq("location_id", location_filter).eq("status", "completed").gte("payment_date", today).lte("payment_date", today)
    payments_result = payments_query.execute()
    today_collected = sum(float(p.get("amount") or 0) for p in (payments_result.data or []))
    
    # Today's bookings
    bookings_query = supabase.table("bookings").select("id", count="exact").eq("location_id", location_filter).eq("date", today)
    bookings_result = bookings_query.execute()
    today_bookings = bookings_result.count if hasattr(bookings_result, 'count') else len(bookings_result.data or [])
    
    # Today's enquiries
    enquiries_query = supabase.table("enquiries").select("id", count="exact").eq("location_id", location_filter).gte("created_at", today_start).lte("created_at", today_end)
    enquiries_result = enquiries_query.execute()
    today_enquiries = enquiries_result.count if hasattr(enquiries_result, 'count') else len(enquiries_result.data or [])
    
    # Pending followups
    followups_query = supabase.table("enquiries").select("id", count="exact").eq("location_id", location_filter).in_("status", ["followup", "follow_up", "pending"])
    followups_result = followups_query.execute()
    pending_followups = followups_result.count if hasattr(followups_result, 'count') else len(followups_result.data or [])

    return {
        "todayCheckins": today_checkins,
        "currentlyInGym": currently_in_gym,
        "todayRegistrations": today_registrations,
        "todayCollected": today_collected,
        "todayBookings": today_bookings,
        "todayEnquiries": today_enquiries,
        "pendingFollowups": pending_followups,
        "last_updated": datetime.utcnow().isoformat()
    }
