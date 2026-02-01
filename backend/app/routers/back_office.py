from datetime import datetime, timedelta, date
from fastapi import APIRouter, Depends, HTTPException
from app.models.schemas import DailyFollowUp, BirthdayAnniversary
from app.services.supabase import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user

router = APIRouter(prefix="/back_office", tags=["back_office"])


@router.get("/thumb_attendance")
async def get_thumb_attendance(user=Depends(get_current_user)):
    """Get attendance data from eSSL biometric device integration"""
    from app.services.supabase_client import get_client
    from app.deps import get_location_filter
    
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    # Get attendance with eSSL transaction data
    query = supabase.table("attendance").select(
        "*, members(first_name, last_name, email, phone), essl_transactions(log_date_time, transaction_mode, serial_number)"
    ).order("check_in", desc=True).limit(500)
    
    if location_filter:
        query = query.eq("location_id", location_filter)
    
    result = query.execute()
    return result.data if result.data else []


@router.post("/daily_followup")
async def create_daily_followup(payload: DailyFollowUp, user=Depends(get_current_user)):
    """Create daily follow-up task"""
    data = payload.model_dump()
    data.update({"created_by": user.get("userId") or user.get("id"), "created_at": datetime.utcnow().isoformat()})
    followup_id = create_doc("daily_followups", data)
    return {"id": followup_id}


@router.get("/daily_followup")
async def list_daily_followups(status: str = None, user=Depends(get_current_user)):
    """List daily follow-ups"""
    where = [("status", "==", status)] if status else None
    return list_docs("daily_followups", limit=500, where=where)


@router.patch("/daily_followup/{followup_id}")
async def update_daily_followup(followup_id: str, payload: dict, user=Depends(get_current_user)):
    """Update daily follow-up"""
    update_doc("daily_followups", followup_id, payload)
    return {"ok": True}


@router.get("/absent_members")
async def get_absent_members(days: int = 3, user=Depends(get_current_user)):
    """Get members absent for specified days (using eSSL attendance data)"""
    from app.services.supabase_client import get_client
    from app.deps import get_location_filter
    from app.services.followup_triggers import check_absent_members
    
    # Use eSSL-based attendance check
    absent = await check_absent_members(days=days)
    return absent


@router.get("/absent-followup")
@router.get("/absent_followup")
async def get_absent_followup(days: int = 3, user=Depends(get_current_user)):
    """Get absent members with enhanced fields and their followups"""
    from app.services.supabase_client import get_client
    from app.deps import get_location_filter
    from app.services.followup_triggers import check_absent_members
    from app.services.supabase import get_doc
    
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    # Get absent members with full member details
    absent_members_raw = await check_absent_members(days=days)
    absent_members = []
    
    for member in absent_members_raw:
        if location_filter and member.get("location_id") != location_filter:
            continue
            
        # Get full member details including membership dates and birthday/anniversary
        member_details = supabase.table("members").select(
            "id, first_name, last_name, phone, email, birthday, anniversary, "
            "start_date, end_date, membership_expiry, membership_status, membership_type, location_id"
        ).eq("id", member["id"]).execute()
        
        if member_details.data:
            member_data = member_details.data[0]
            # Calculate days absent
            attendance_result = supabase.table("attendance").select("check_in").eq("member_id", member["id"]).order("check_in", desc=True).limit(1).execute()
            last_attendance = attendance_result.data[0]["check_in"] if attendance_result.data else None
            days_absent = 0
            if last_attendance:
                from datetime import datetime
                last_date = datetime.fromisoformat(last_attendance.replace("Z", "+00:00")).date()
                days_absent = (datetime.utcnow().date() - last_date).days
            
            absent_members.append({
                "id": member_data["id"],
                "name": f"{member_data.get('first_name', '')} {member_data.get('last_name', '')}".strip(),
                "contact": member_data.get("phone", ""),
                "email": member_data.get("email", ""),
                "birthday": member_data.get("birthday"),
                "anniversary": member_data.get("anniversary"),
                "membership_start_date": member_data.get("start_date"),
                "membership_end_date": member_data.get("end_date"),
                "membership_expiry": member_data.get("membership_expiry"),
                "membership_status": member_data.get("membership_status"),
                "membership_type": member_data.get("membership_type"),
                "days_absent": days_absent,
                "location_id": member_data.get("location_id"),
            })
    
    # Get followups for these members
    member_ids = [m["id"] for m in absent_members]
    followups = []
    if member_ids:
        followups_query = supabase.table("followups").select(
            "*, members(first_name, last_name, phone)"
        ).in_("member_id", member_ids).order("created_at", desc=True)
        
        if location_filter:
            followups_query = followups_query.eq("location_id", location_filter)
        
        followups_result = followups_query.execute()
        followups_raw = followups_result.data if followups_result.data else []
        
        for followup in followups_raw:
            # Get staff name who created the followup
            created_by_id = followup.get("created_by") or followup.get("staff_id")
            created_by_name = "Unknown"
            if created_by_id:
                # Try to get from users table first
                user_result = supabase.table("users").select("id, name, email").eq("id", created_by_id).execute()
                if user_result.data and user_result.data[0]:
                    created_by_name = user_result.data[0].get("name", "Unknown")
                else:
                    # Fallback to staff table
                    staff_doc = get_doc("staff", created_by_id)
                    if staff_doc:
                        created_by_name = f"{staff_doc.get('first_name', '')} {staff_doc.get('last_name', '')}".strip()
            
            member = followup.get("members")
            followups.append({
                "id": followup["id"],
                "member_id": followup.get("member_id"),
                "member_name": f"{member.get('first_name', '')} {member.get('last_name', '')}".strip() if member else "Unknown",
                "call_done_by": created_by_id,
                "call_done_by_name": created_by_name,
                "remarks": followup.get("notes", ""),
                "next_followup_date": followup.get("next_followup_date"),
                "status": followup.get("status", "pending"),
                "followup_type": followup.get("followup_type", "absence"),
                "created_at": followup.get("created_at"),
            })
    
    return {
        "absent_members": absent_members,
        "follow_ups": followups,
    }


@router.get("/birthdays_anniversaries")
async def get_birthdays_anniversaries(days_ahead: int = 7, user=Depends(get_current_user)):
    """Get upcoming birthdays and anniversaries (filtered by location for location admins)"""
    from app.deps import get_location_filter
    
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    members = list_docs("members", limit=2000, where=where)
    today = datetime.utcnow().date()
    upcoming = []
    
    for member in members:
        if member.get("birthday"):
            bday = datetime.fromisoformat(member["birthday"]).date()
            days_until = (bday.replace(year=today.year) - today).days
            if 0 <= days_until <= days_ahead:
                upcoming.append({
                    **member,
                    "event_type": "birthday",
                    "days_until": days_until
                })
        
        if member.get("anniversary"):
            anniv = datetime.fromisoformat(member["anniversary"]).date()
            days_until = (anniv.replace(year=today.year) - today).days
            if 0 <= days_until <= days_ahead:
                upcoming.append({
                    **member,
                    "event_type": "anniversary",
                    "days_until": days_until
                })
    
    return sorted(upcoming, key=lambda x: x["days_until"])


@router.post("/followups/check-overdue")
async def check_overdue_followups(user=Depends(get_current_user)):
    """Check for overdue follow-ups and create red notifications for everyone"""
    from app.services.supabase_client import get_client
    from app.services.notification_helper import create_broadcast_notification
    from app.deps import get_location_filter
    
    supabase = get_client()
    location_filter = get_location_filter(user)
    today = datetime.utcnow().date().isoformat()
    
    # Get all pending follow-ups with deadline_date in the past
    query = supabase.table("followups").select(
        "*, enquiries(id, name, first_name, phone), members(first_name, last_name, phone)"
    ).eq("status", "pending").lte("deadline_date", today)
    
    if location_filter:
        query = query.eq("location_id", location_filter)
    
    result = query.execute()
    overdue_followups = result.data if result.data else []
    
    notification_count = 0
    
    for followup in overdue_followups:
        # Check if notification already sent for this followup
        existing_notif = supabase.table("notifications").select("id").eq(
            "related_entity_id", followup["id"]
        ).eq("related_entity_type", "followup").eq("type", "error").execute()
        
        if existing_notif.data:
            continue  # Already notified
        
        # Determine entity name
        entity_name = "Unknown"
        if followup.get("enquiry_id"):
            enquiry = followup.get("enquiries")
            if enquiry:
                entity_name = enquiry.get("name") or enquiry.get("first_name") or "Enquiry"
        elif followup.get("member_id"):
            member = followup.get("members")
            if member:
                entity_name = f"{member.get('first_name', '')} {member.get('last_name', '')}".strip() or "Member"
        
        # Create red notification for all users (admin, superadmin, front_desk)
        create_broadcast_notification(
            title="⚠️ Overdue Follow-up",
            body=f"Follow-up for {entity_name} is overdue. Deadline: {followup.get('deadline_date')}",
            notification_type="error",
            location_id=followup.get("location_id") or location_filter,
            roles=["admin", "superadmin", "super_admin", "front_desk"],
            additional_data={
                "action_url": "/back_office/followups/pending",
                "related_entity_type": "followup",
                "related_entity_id": followup["id"]
            }
        )
        notification_count += 1
    
    return {
        "ok": True,
        "overdue_count": len(overdue_followups),
        "notifications_created": notification_count
    }


@router.get("/followups/pending")
async def get_pending_followups(user=Depends(get_current_user)):
    """Get all pending follow-ups (auto-created and manual)"""
    from app.services.supabase_client import get_client
    from app.deps import get_location_filter
    
    supabase = get_client()
    location_filter = get_location_filter(user)
    today = datetime.utcnow().date().isoformat()
    
    # Get pending follow-ups
    query = supabase.table("followups").select(
        "*, members(first_name, last_name, phone, email, membership_status, membership_expiry)"
    ).eq("status", "pending").order("created_at", desc=False)
    
    if location_filter:
        query = query.eq("location_id", location_filter)
    
    result = query.execute()
    followups = result.data if result.data else []
    
    # Also check for expired memberships that need follow-up
    # Check both membership_status = 'expired' and end_date < today
    today_str = datetime.utcnow().date().isoformat()
    
    # Get expired by status
    expired_by_status_query = supabase.table("members").select(
        "id, first_name, last_name, phone, email, membership_status, end_date, membership_expiry, location_id"
    ).eq("membership_status", "expired")
    
    if location_filter:
        expired_by_status_query = expired_by_status_query.eq("location_id", location_filter)
    
    expired_by_status_result = expired_by_status_query.execute()
    expired_by_status = expired_by_status_result.data if expired_by_status_result.data else []
    
    # Get expired by date
    expired_by_date_query = supabase.table("members").select(
        "id, first_name, last_name, phone, email, membership_status, end_date, membership_expiry, location_id"
    ).lt("end_date", today_str).neq("membership_status", "expired")
    
    if location_filter:
        expired_by_date_query = expired_by_date_query.eq("location_id", location_filter)
    
    expired_by_date_result = expired_by_date_query.execute()
    expired_by_date = expired_by_date_result.data if expired_by_date_result.data else []
    
    # Combine and deduplicate
    expired_member_ids = set()
    expired_members = []
    for member in expired_by_status + expired_by_date:
        if member["id"] not in expired_member_ids:
            expired_member_ids.add(member["id"])
            expired_members.append(member)
    
    # Check if follow-up already exists for expired members
    for member in expired_members:
        existing_followup = any(f.get("member_id") == member["id"] and f.get("followup_type") == "expiry" for f in followups)
        if not existing_followup:
            # Auto-create expiry follow-up
            expiry_followup = {
                "member_id": member["id"],
                "followup_type": "expiry",
                "notes": f"Membership expired. Follow up to encourage renewal.",
                "status": "pending",
                "next_followup_date": today,
                "auto_created": True,
                "location_id": member.get("location_id")
            }
            supabase.table("followups").insert(expiry_followup).execute()
            followups.append({**expiry_followup, "members": member})
    
    return followups


@router.post("/followups")
async def create_followup(payload: dict, user=Depends(get_current_user)):
    """Create a follow-up entry"""
    payload["created_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    if not payload.get("status"):
        payload["status"] = "pending"
    followup_id = create_doc("followups", payload)
    return {"id": followup_id}


@router.post("/absent-followup")
@router.post("/absent_followup")
async def create_absent_followup(payload: dict, user=Depends(get_current_user)):
    """Create a follow-up entry for absent member (mobile endpoint)"""
    from app.deps import get_location_filter
    from app.services.supabase_client import get_client
    
    supabase = get_client()
    user_id = user.get("userId") or user.get("id")
    location_filter = get_location_filter(user)
    
    # Get member's location if not provided
    member_location = location_filter
    if payload.get("member_id"):
        member_result = supabase.table("members").select("location_id").eq("id", payload["member_id"]).execute()
        if member_result.data and member_result.data[0].get("location_id"):
            member_location = member_result.data[0]["location_id"]
    
    followup_data = {
        "member_id": payload.get("member_id"),
        "followup_type": "absence",
        "notes": payload.get("remarks") or payload.get("notes", ""),
        "status": "pending",
        "created_by": user_id,
        "staff_id": user_id,
        "created_at": datetime.utcnow().isoformat(),
    }
    
    # Handle call_date and call_time
    if payload.get("call_date"):
        followup_data["next_followup_date"] = payload["call_date"]
    
    # Handle outcome
    if payload.get("outcome"):
        if payload["outcome"] == "contacted":
            # If call is done by front desk and member is contacted, remove from absent list
            # This is done by marking the followup as completed
            followup_data["status"] = "completed"
        elif payload["outcome"] in ["not_contacted", "not_interested"]:
            followup_data["status"] = "completed"
    
    if member_location:
        followup_data["location_id"] = member_location
    
    followup_id = create_doc("followups", followup_data)
    
    # If call was done by front desk with outcome "contacted", 
    # the absent member will no longer appear in the list because:
    # 1. The followup is marked as completed
    # 2. The get_absent_followup endpoint filters out members with completed followups
    # 3. This effectively removes them from the absent list
    return {"id": followup_id, "success": True, "message": "Follow-up recorded. Member will be removed from absent list if contacted."}


@router.patch("/followups/{followup_id}")
async def update_followup(followup_id: str, payload: dict, user=Depends(get_current_user)):
    """Update follow-up with deadline information"""
    from app.services.supabase_client import get_client
    from datetime import timedelta
    
    supabase = get_client()
    
    # Get current follow-up
    current = get_doc("followups", followup_id)
    if not current:
        raise HTTPException(status_code=404, detail="Follow-up not found")
    
    # Update follow-up
    update_data = {
        **payload,
        "updated_by": user.get("uid"),
        "updated_at": datetime.utcnow().isoformat()
    }
    
    # If deadline is set, mark as completed and schedule next follow-up
    if payload.get("deadline_date"):
        update_data["status"] = "completed"
        deadline_date = datetime.fromisoformat(payload["deadline_date"]).date()
        today = datetime.utcnow().date()
        
        # If deadline has passed, create new follow-up automatically
        if deadline_date < today:
            # Create new follow-up entry
            new_followup = {
                "member_id": current.get("member_id"),
                "followup_type": current.get("followup_type", "absence"),
                "notes": f"Previous deadline ({payload.get('deadline_date')}) passed. Follow up required. Reason: {payload.get('deadline_reason', 'N/A')}",
                "status": "pending",
                "next_followup_date": today.isoformat(),
                "auto_created": True,
                "parent_followup_id": followup_id,
                "location_id": current.get("location_id")
            }
            create_doc("followups", new_followup)
        else:
            # Schedule next follow-up for deadline date
            new_followup = {
                "member_id": current.get("member_id"),
                "followup_type": current.get("followup_type", "absence"),
                "notes": f"Follow-up scheduled for deadline: {payload.get('deadline_date')}. Reason: {payload.get('deadline_reason', 'N/A')}",
                "status": "pending",
                "next_followup_date": deadline_date.isoformat(),
                "auto_created": True,
                "parent_followup_id": followup_id,
                "location_id": current.get("location_id")
            }
            create_doc("followups", new_followup)
    
    update_doc("followups", followup_id, update_data)
    return {"ok": True}


@router.get("/followups/auto-create")
async def auto_create_followups(user=Depends(get_current_user)):
    """Auto-create follow-ups for absent members (3+ days) and expired memberships"""
    from app.services.supabase_client import get_client
    from app.deps import get_location_filter
    from app.services.followup_triggers import check_absent_members
    
    supabase = get_client()
    location_filter = get_location_filter(user)
    today = datetime.utcnow().date()
    
    # Check absent members (3+ days)
    absent_members = await check_absent_members(days=3)
    created_count = 0
    
    for member in absent_members:
        if location_filter and member.get("location_id") != location_filter:
            continue
        
        # Check if follow-up already exists
        existing = supabase.table("followups").select("id").eq("member_id", member["id"]).eq("status", "pending").eq("followup_type", "absence").execute()
        
        if not existing.data:
            # Create auto follow-up
            followup_data = {
                "member_id": member["id"],
                "followup_type": "absence",
                "notes": f"Member has been absent for 3+ days. Follow up required.",
                "status": "pending",
                "next_followup_date": today.isoformat(),
                "auto_created": True,
                "location_id": member.get("location_id")
            }
            supabase.table("followups").insert(followup_data).execute()
            created_count += 1
    
    # Check expired memberships
    today_str = datetime.utcnow().date().isoformat()
    
    # Get expired by status
    expired_by_status_query = supabase.table("members").select("id, first_name, last_name, end_date, membership_expiry, location_id").eq("membership_status", "expired")
    if location_filter:
        expired_by_status_query = expired_by_status_query.eq("location_id", location_filter)
    expired_by_status_result = expired_by_status_query.execute()
    expired_by_status = expired_by_status_result.data if expired_by_status_result.data else []
    
    # Get expired by date
    expired_by_date_query = supabase.table("members").select("id, first_name, last_name, end_date, membership_expiry, location_id").lt("end_date", today_str).neq("membership_status", "expired")
    if location_filter:
        expired_by_date_query = expired_by_date_query.eq("location_id", location_filter)
    expired_by_date_result = expired_by_date_query.execute()
    expired_by_date = expired_by_date_result.data if expired_by_date_result.data else []
    
    # Combine and deduplicate
    expired_member_ids = set()
    expired_members = []
    for member in expired_by_status + expired_by_date:
        if member["id"] not in expired_member_ids:
            expired_member_ids.add(member["id"])
            expired_members.append(member)
    
    for member in expired_members:
        # Check if follow-up already exists
        existing = supabase.table("followups").select("id").eq("member_id", member["id"]).eq("status", "pending").eq("followup_type", "expiry").execute()
        
        if not existing.data:
            # Create auto follow-up for expired membership
            followup_data = {
                "member_id": member["id"],
                "followup_type": "expiry",
                "notes": f"Membership expired. Follow up to encourage renewal.",
                "status": "pending",
                "next_followup_date": today.isoformat(),
                "auto_created": True,
                "location_id": member.get("location_id")
            }
            supabase.table("followups").insert(followup_data).execute()
            created_count += 1
    
    return {"created": created_count, "message": f"Created {created_count} follow-up entries"}
