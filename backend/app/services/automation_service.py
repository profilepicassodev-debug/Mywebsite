"""
Automation Service
Handles automated tasks like shift transfers, referral calls, notifications
"""
from datetime import datetime, timedelta, time
from typing import List, Dict, Optional
from app.services.supabase_client import get_client
import logging

logger = logging.getLogger(__name__)


def get_current_shift() -> str:
    """Determine current shift based on time"""
    now = datetime.now()
    current_time = now.time()
    
    # Morning shift: 7:00 AM - 12:00 PM
    # Evening shift: 5:00 PM - 9:00 PM
    if time(7, 0) <= current_time < time(12, 0):
        return "morning"
    elif time(17, 0) <= current_time < time(21, 0):
        return "evening"
    else:
        return "other"


async def transfer_phone_enquiry_to_shift(enquiry_id: str, visited_at: datetime) -> Optional[Dict]:
    """
    Transfer phone enquiry from morning to evening consultant if member visits in evening
    Logic: If enquiry received in morning shift and member visits in evening shift, transfer to evening consultant
    """
    supabase = get_client()
    
    # Get enquiry details
    enquiry_result = supabase.table("enquiries").select("*").eq("id", enquiry_id).execute()
    if not enquiry_result.data:
        logger.warning(f"Enquiry {enquiry_id} not found")
        return None
    
    enquiry = enquiry_result.data[0]
    created_at = datetime.fromisoformat(enquiry["created_at"].replace("Z", "+00:00"))
    
    # Check if enquiry was created in morning shift
    created_shift = "morning" if time(7, 0) <= created_at.time() < time(12, 0) else "evening"
    visited_shift = "evening" if time(17, 0) <= visited_at.time() < time(21, 0) else "morning"
    
    # Only transfer if created in morning and visited in evening
    if created_shift == "morning" and visited_shift == "evening":
        # Find evening shift consultant
        evening_consultants = supabase.table("users").select("id, name, email").eq("role", "front_desk").eq("is_active", True).execute()
        
        if evening_consultants.data:
            # Get location from enquiry
            location_id = enquiry.get("location_id")
            if location_id:
                evening_consultants = supabase.table("users").select("id, name, email").eq("role", "front_desk").eq("is_active", True).eq("location_id", location_id).execute()
            
            if evening_consultants.data:
                # Assign to first available evening consultant
                evening_consultant = evening_consultants.data[0]
                
                # Create transfer record
                transfer_data = {
                    "enquiry_id": enquiry_id,
                    "received_by": enquiry.get("created_by"),
                    "received_shift": "morning",
                    "received_at": enquiry["created_at"],
                    "visited_at": visited_at.isoformat(),
                    "visited_shift": "evening",
                    "transferred_to": evening_consultant["id"],
                    "transferred_at": datetime.utcnow().isoformat(),
                    "status": "transferred"
                }
                
                transfer_result = supabase.table("phone_enquiry_transfers").insert(transfer_data).execute()
                
                # Update enquiry to assign to evening consultant
                supabase.table("enquiries").update({
                    "assigned_to": evening_consultant["id"],
                    "updated_at": datetime.utcnow().isoformat()
                }).eq("id", enquiry_id).execute()
                
                logger.info(f"Transferred enquiry {enquiry_id} to evening consultant {evening_consultant['name']}")
                return {
                    "enquiry_id": enquiry_id,
                    "transferred_to": evening_consultant["id"],
                    "transferred_to_name": evening_consultant["name"]
                }
    
    return None


async def check_referral_call_deadlines() -> List[Dict]:
    """
    Check for referral calls that haven't been made within 30 minutes of admission
    and automatically transfer to another consultant
    """
    supabase = get_client()
    now = datetime.utcnow()
    
    # Get pending referral calls past deadline
    tracking_result = supabase.table("referral_call_tracking").select(
        "*, referrals(*), members(*)"
    ).eq("status", "pending").lte("call_deadline", now.isoformat()).execute()
    
    if not tracking_result.data:
        return []
    
    transfers = []
    for tracking in tracking_result.data:
        referral_id = tracking["referral_id"]
        assigned_to = tracking["assigned_to"]
        location_id = tracking.get("location_id")
        
        # Find another front desk consultant
        consultants_query = supabase.table("users").select("id, name, email").eq("role", "front_desk").eq("is_active", True).neq("id", assigned_to)
        
        if location_id:
            consultants_query = consultants_query.eq("location_id", location_id)
        
        consultants_result = consultants_query.execute()
        
        if consultants_result.data:
            new_consultant = consultants_result.data[0]
            
            # Update tracking record
            supabase.table("referral_call_tracking").update({
                "transferred_to": new_consultant["id"],
                "transferred_at": now.isoformat(),
                "status": "transferred"
            }).eq("id", tracking["id"]).execute()
            
            # Update referral assignment
            supabase.table("referrals").update({
                "assigned_to": new_consultant["id"],
                "updated_at": now.isoformat()
            }).eq("id", referral_id).execute()
            
            transfers.append({
                "referral_id": referral_id,
                "member_id": tracking.get("member_id"),
                "transferred_from": assigned_to,
                "transferred_to": new_consultant["id"],
                "transferred_to_name": new_consultant["name"]
            })
            
            logger.info(f"Auto-transferred referral {referral_id} to {new_consultant['name']}")
    
    return transfers


async def schedule_massage_notifications() -> int:
    """
    Schedule massage notifications for members based on timings:
    - Morning: 07:00 AM - 12:00 PM
    - Evening: 05:00 PM - 09:00 PM
    """
    supabase = get_client()
    today = datetime.now().date()
    scheduled_count = 0
    
    # Get all active massage members (members with massage appointments or active massage memberships)
    # For now, we'll check members with upcoming appointments
    appointments_result = supabase.table("appointment_slots").select(
        "*, members(id, first_name, last_name, phone, birthday, anniversary)"
    ).gte("date", today.isoformat()).lte("date", (today + timedelta(days=7)).isoformat()).execute()
    
    if not appointments_result.data:
        return 0
    
    # Group by date and schedule notifications
    for appointment in appointments_result.data:
        member = appointment.get("members")
        if not member:
            continue
        
        appointment_date = datetime.fromisoformat(appointment["date"]).date()
        
        # Schedule morning notification (7:00 AM)
        morning_schedule = {
            "member_id": member["id"],
            "notification_type": "appointment_reminder",
            "scheduled_time": "07:00:00",
            "scheduled_date": appointment_date.isoformat(),
            "message": f"Reminder: You have a massage appointment on {appointment_date.strftime('%B %d, %Y')}",
            "status": "pending"
        }
        
        # Check if already scheduled
        existing = supabase.table("massage_notification_schedules").select("id").eq("member_id", member["id"]).eq("scheduled_date", appointment_date.isoformat()).eq("scheduled_time", "07:00:00").execute()
        
        if not existing.data:
            supabase.table("massage_notification_schedules").insert(morning_schedule).execute()
            scheduled_count += 1
        
        # Schedule evening notification (17:00 / 5:00 PM) for same day
        evening_schedule = {
            "member_id": member["id"],
            "notification_type": "appointment_reminder",
            "scheduled_time": "17:00:00",
            "scheduled_date": appointment_date.isoformat(),
            "message": f"Reminder: You have a massage appointment today at {appointment.get('time_slot', 'your scheduled time')}",
            "status": "pending"
        }
        
        existing_evening = supabase.table("massage_notification_schedules").select("id").eq("member_id", member["id"]).eq("scheduled_date", appointment_date.isoformat()).eq("scheduled_time", "17:00:00").execute()
        
        if not existing_evening.data:
            supabase.table("massage_notification_schedules").insert(evening_schedule).execute()
            scheduled_count += 1
        
        # Schedule birthday/anniversary notifications if applicable
        if member.get("birthday"):
            bday = datetime.fromisoformat(member["birthday"]).date()
            if bday.month == today.month and bday.day == today.day:
                bday_schedule = {
                    "member_id": member["id"],
                    "notification_type": "birthday",
                    "scheduled_time": "07:00:00",
                    "scheduled_date": today.isoformat(),
                    "message": f"🎉 Happy Birthday! We hope you have a wonderful day!",
                    "status": "pending"
                }
                existing_bday = supabase.table("massage_notification_schedules").select("id").eq("member_id", member["id"]).eq("scheduled_date", today.isoformat()).eq("notification_type", "birthday").execute()
                if not existing_bday.data:
                    supabase.table("massage_notification_schedules").insert(bday_schedule).execute()
                    scheduled_count += 1
        
        if member.get("anniversary"):
            anniv = datetime.fromisoformat(member["anniversary"]).date()
            if anniv.month == today.month and anniv.day == today.day:
                anniv_schedule = {
                    "member_id": member["id"],
                    "notification_type": "anniversary",
                    "scheduled_time": "07:00:00",
                    "scheduled_date": today.isoformat(),
                    "message": f"🎉 Happy Anniversary! Thank you for being a valued member!",
                    "status": "pending"
                }
                existing_anniv = supabase.table("massage_notification_schedules").select("id").eq("member_id", member["id"]).eq("scheduled_date", today.isoformat()).eq("notification_type", "anniversary").execute()
                if not existing_anniv.data:
                    supabase.table("massage_notification_schedules").insert(anniv_schedule).execute()
                    scheduled_count += 1
    
    return scheduled_count


async def get_festival_national_days_wishes(today: datetime = None) -> List[Dict]:
    """
    Get festival and national days wishes for today
    """
    if today is None:
        today = datetime.now()
    
    supabase = get_client()
    
    # Get recurring events (month-day format)
    month_day = today.strftime("%m-%d")
    
    # Get events for today
    events_result = supabase.table("festival_national_days").select("*").eq("is_active", True).or_(f"date.eq.{today.date().isoformat()},and(date.like.{month_day}%,is_recurring.eq.true)").execute()
    
    if not events_result.data:
        return []
    
    # Get all active members
    members_result = supabase.table("members").select("id, first_name, last_name, phone, email, location_id").eq("is_active", True).execute()
    
    if not members_result.data:
        return []
    
    wishes = []
    for event in events_result.data:
        # Filter members by location if event is location-specific
        event_location = event.get("location_id")
        eligible_members = members_result.data
        if event_location:
            eligible_members = [m for m in eligible_members if m.get("location_id") == event_location]
        
        message_template = event.get("message_template") or f"Happy {event['name']}! 🎉"
        
        for member in eligible_members:
            wishes.append({
                "member_id": member["id"],
                "member_name": f"{member.get('first_name', '')} {member.get('last_name', '')}".strip(),
                "phone": member.get("phone"),
                "email": member.get("email"),
                "event_name": event["name"],
                "event_type": event["day_type"],
                "message": message_template,
                "location_id": member.get("location_id")
            })
    
    return wishes

