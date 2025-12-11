"""
Follow-up System Triggers based on eSSL Attendance Data
Automatically creates follow-ups for attendance patterns
"""
from datetime import datetime, timedelta
from typing import Dict, Any, Optional
from app.services.supabase_client import get_client
from app.services.supabase import get_client as get_supabase_client


async def check_absent_members(days: int = 3) -> list:
    """
    Check for members who haven't attended in X days
    Creates follow-up tasks for back office
    """
    supabase = get_client()
    
    threshold = (datetime.utcnow() - timedelta(days=days)).isoformat()
    
    # Get members with no attendance in last X days
    # Using a subquery to find members without recent attendance
    result = supabase.rpc(
        "get_absent_members",
        {"threshold_date": threshold}
    ).execute()
    
    # Fallback: Get all members and filter
    members_result = supabase.table("members").select("id, first_name, last_name, email, phone, location_id, membership_status").eq("membership_status", "active").execute()
    
    absent_members = []
    for member in members_result.data:
        # Check last attendance
        attendance_result = supabase.table("attendance").select("check_in").eq("member_id", member["id"]).order("check_in", desc=True).limit(1).execute()
        
        if not attendance_result.data or attendance_result.data[0]["check_in"] < threshold:
            absent_members.append(member)
    
    return absent_members


async def create_absence_followup(member_id: str, days_absent: int, location_id: Optional[str] = None):
    """
    Create follow-up task for absent member
    """
    supabase = get_client()
    
    followup_data = {
        "member_id": member_id,
        "followup_type": "absence",
        "notes": f"Member has been absent for {days_absent} days. Follow up required.",
        "status": "pending",
        "next_followup_date": (datetime.utcnow() + timedelta(days=1)).date().isoformat(),
        "location_id": location_id
    }
    
    result = supabase.table("followups").insert(followup_data).execute()
    return result.data[0]["id"] if result.data else None


async def check_late_arrivals(threshold_minutes: int = 30):
    """
    Check for staff/members arriving late (after threshold)
    Creates notifications or follow-ups
    """
    supabase = get_client()
    
    # Get today's date
    today = datetime.utcnow().date().isoformat()
    
    # Check staff attendance for late arrivals
    staff_result = supabase.table("staff_attendance").select(
        "id, staff_id, check_in, location_id"
    ).eq("date", today).not_.is_("check_in", "null").execute()
    
    late_arrivals = []
    for record in staff_result.data:
        check_in_time = datetime.fromisoformat(record["check_in"].replace("Z", "+00:00"))
        # Assuming standard start time is 9:00 AM
        expected_start = check_in_time.replace(hour=9, minute=0, second=0, microsecond=0)
        
        if check_in_time > expected_start + timedelta(minutes=threshold_minutes):
            late_arrivals.append({
                "type": "staff",
                "id": record["staff_id"],
                "check_in": record["check_in"],
                "location_id": record.get("location_id")
            })
    
    return late_arrivals


async def check_membership_expiry_followups(days_before: int = 7):
    """
    Check for members whose membership is expiring soon
    Creates renewal follow-up tasks
    """
    supabase = get_client()
    
    expiry_date = (datetime.utcnow() + timedelta(days=days_before)).date().isoformat()
    
    result = supabase.table("members").select(
        "id, first_name, last_name, email, phone, end_date, location_id"
    ).eq("membership_status", "active").lte("end_date", expiry_date).gte("end_date", datetime.utcnow().date().isoformat()).execute()
    
    expiring_members = result.data if result.data else []
    
    for member in expiring_members:
        # Create expiry follow-up
        followup_data = {
            "member_id": member["id"],
            "followed_by": None,  # System generated
            "followed_at": datetime.utcnow().isoformat(),
            "response": "pending",
            "notes": f"Membership expiring on {member['end_date']}. Renewal follow-up required.",
            "next_followup_date": (datetime.utcnow() + timedelta(days=1)).date().isoformat()
        }
        
        supabase.table("expiry_followups").insert(followup_data).execute()
    
    return expiring_members


async def process_attendance_followups():
    """
    Main function to process all attendance-based follow-ups
    Should be called periodically (e.g., via cron job)
    """
    # Check absent members
    absent = await check_absent_members(days=3)
    for member in absent:
        await create_absence_followup(
            member["id"],
            days_absent=3,
            location_id=member.get("location_id")
        )
    
    # Check late arrivals
    late = await check_late_arrivals(threshold_minutes=30)
    # Could create notifications here
    
    # Check expiring memberships
    expiring = await check_membership_expiry_followups(days_before=7)
    
    return {
        "absent_members": len(absent),
        "late_arrivals": len(late),
        "expiring_memberships": len(expiring)
    }
