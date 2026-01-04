from datetime import datetime, timedelta, date
from fastapi import APIRouter, Depends, HTTPException
from app.services.supabase import create_doc, get_doc, list_docs, update_doc
from app.services.supabase_client import get_client
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/front_desk", tags=["front_desk"])

@router.get("/counsellor_profile")
async def get_counsellor_profile(user=Depends(get_current_user)):
    user_id = user.get("userId") or user.get("id")
    profile = get_doc("counsellor_profiles", user_id)
    if not profile:
        return {"uid": user_id}
    return profile

@router.patch("/counsellor_profile")
async def update_counsellor_profile(payload: dict, user=Depends(get_current_user)):
    uid = user.get("userId") or user.get("id")
    existing = get_doc("counsellor_profiles", uid)
    if existing:
        update_doc("counsellor_profiles", uid, payload)
    else:
        payload["uid"] = uid
        create_doc("counsellor_profiles", payload, doc_id=uid)
    return {"ok": True}

@router.post("/enquiry/initial_call")
async def create_initial_call(enquiry_id: str, notes: str, user=Depends(get_current_user)):
    from app.services.supabase_client import get_client
    
    # Get enquiry's location_id
    supabase = get_client()
    enquiry_result = supabase.table("enquiries").select("location_id").eq("id", enquiry_id).execute()
    location_id = None
    if enquiry_result.data and enquiry_result.data[0].get("location_id"):
        location_id = enquiry_result.data[0]["location_id"]
    else:
        # Fallback to user's location
        location_id = get_location_filter(user)
    
    call_data = {
        "enquiry_id": enquiry_id,
        "call_type": "initial",
        "notes": notes,
        "called_by": user.get("userId") or user.get("id"),
        "called_at": datetime.utcnow().isoformat()
    }
    
    if location_id:
        call_data["location_id"] = location_id
    
    call_id = create_doc("enquiry_calls", call_data)
    return {"id": call_id}

@router.post("/enquiry/followup_call")
async def create_followup_call(enquiry_id: str, notes: str, user=Depends(get_current_user)):
    from app.services.supabase_client import get_client
    
    # Get enquiry's location_id
    supabase = get_client()
    enquiry_result = supabase.table("enquiries").select("location_id").eq("id", enquiry_id).execute()
    location_id = None
    if enquiry_result.data and enquiry_result.data[0].get("location_id"):
        location_id = enquiry_result.data[0]["location_id"]
    else:
        # Fallback to user's location
        location_id = get_location_filter(user)
    
    call_data = {
        "enquiry_id": enquiry_id,
        "call_type": "followup",
        "notes": notes,
        "called_by": user.get("userId") or user.get("id"),
        "called_at": datetime.utcnow().isoformat()
    }
    
    if location_id:
        call_data["location_id"] = location_id
    
    call_id = create_doc("enquiry_calls", call_data)
    return {"id": call_id}

@router.get("/enquiry/followup_due")
async def get_followup_due(user=Depends(get_current_user)):
    enquiries = list_docs("enquiries", limit=500, where=[("status", "==", "followup")])
    return enquiries

@router.get("/new_member_checklist")
async def get_new_member_checklist(user=Depends(get_current_user)):
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("new_member_checklist", limit=500, where=where)

@router.post("/new_member_checklist")
async def create_new_member_checklist(payload: dict, user=Depends(get_current_user)):
    from app.services.supabase_client import get_client
    
    # Get member's location_id if not provided
    if not payload.get("location_id") and payload.get("member_id"):
        supabase = get_client()
        member_result = supabase.table("members").select("location_id").eq("id", payload["member_id"]).execute()
        if member_result.data and member_result.data[0].get("location_id"):
            payload["location_id"] = member_result.data[0]["location_id"]
        else:
            # Fallback to user's location
            location_id = get_location_filter(user)
            if location_id:
                payload["location_id"] = location_id
    
    payload["created_by"] = user.get("userId") or user.get("id")
    payload["created_at"] = datetime.utcnow().isoformat()
    checklist_id = create_doc("new_member_checklist", payload)
    return {"id": checklist_id}

@router.get("/bonus_calls")
async def get_bonus_calls(user=Depends(get_current_user)):
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("bonus_calls", limit=500, where=where)

@router.post("/bonus_calls")
async def create_bonus_call(payload: dict, user=Depends(get_current_user)):
    from app.services.supabase_client import get_client
    
    # Get member's location_id if not provided
    if not payload.get("location_id") and payload.get("member_id"):
        supabase = get_client()
        member_result = supabase.table("members").select("location_id").eq("id", payload["member_id"]).execute()
        if member_result.data and member_result.data[0].get("location_id"):
            payload["location_id"] = member_result.data[0]["location_id"]
        else:
            # Fallback to user's location
            location_id = get_location_filter(user)
            if location_id:
                payload["location_id"] = location_id
    
    payload["called_by"] = user.get("uid") or user.get("userId") or user.get("id")
    payload["called_at"] = datetime.utcnow().isoformat()
    call_id = create_doc("bonus_calls", payload)
    return {"id": call_id}

@router.post("/whatsapp/birthday")
async def send_birthday_wish(member_id: str, user=Depends(get_current_user)):
    from app.services.supabase_client import get_client
    
    # Get member's location_id
    supabase = get_client()
    member_result = supabase.table("members").select("location_id").eq("id", member_id).execute()
    location_id = None
    if member_result.data and member_result.data[0].get("location_id"):
        location_id = member_result.data[0]["location_id"]
    else:
        # Fallback to user's location
        location_id = get_location_filter(user)
    
    wish_data = {
        "member_id": member_id,
        "type": "birthday",
        "sent_by": user.get("userId") or user.get("id"),
        "sent_at": datetime.utcnow().isoformat()
    }
    
    if location_id:
        wish_data["location_id"] = location_id
    
    wish_id = create_doc("whatsapp_greetings", wish_data)
    return {"id": wish_id}

@router.post("/whatsapp/anniversary")
async def send_anniversary_wish(member_id: str, user=Depends(get_current_user)):
    from app.services.supabase_client import get_client
    
    # Get member's location_id
    supabase = get_client()
    member_result = supabase.table("members").select("location_id").eq("id", member_id).execute()
    location_id = None
    if member_result.data and member_result.data[0].get("location_id"):
        location_id = member_result.data[0]["location_id"]
    else:
        # Fallback to user's location
        location_id = get_location_filter(user)
    
    wish_data = {
        "member_id": member_id,
        "type": "anniversary",
        "sent_by": user.get("userId") or user.get("id"),
        "sent_at": datetime.utcnow().isoformat()
    }
    
    if location_id:
        wish_data["location_id"] = location_id
    
    wish_id = create_doc("whatsapp_greetings", wish_data)
    return {"id": wish_id}

@router.get("/attendance")
async def get_attendance_today(location_id: str | None = None, user=Depends(get_current_user)):
    """Get today's attendance data from eSSL devices"""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        supabase = get_client()
        location_filter = location_id or get_location_filter(user)
        
        today = datetime.utcnow().date().isoformat()
        today_start = f"{today} 00:00:00"
        today_end = f"{today} 23:59:59"
        
        # Get member attendance with eSSL transaction data
        # Use simpler query to avoid relationship issues
        query = supabase.table("attendance").select("*").gte("check_in", today_start).lte("check_in", today_end)
        
        if location_filter:
            query = query.eq("location_id", location_filter)
        
        query = query.order("check_in", desc=True)
        result = query.execute()
        
        attendance_list = result.data if result.data else []
        
        # Fetch member and transaction data separately if needed
        if attendance_list:
            member_ids = [a.get("member_id") for a in attendance_list if a.get("member_id")]
            if member_ids:
                members_result = supabase.table("members").select("id, first_name, last_name, email, phone, membership_status").in_("id", member_ids).execute()
                members_dict = {m["id"]: m for m in (members_result.data or [])}
                
                # Add member data to attendance records
                for attendance in attendance_list:
                    member_id = attendance.get("member_id")
                    if member_id and member_id in members_dict:
                        attendance["members"] = members_dict[member_id]
        
        return attendance_list
    except Exception as e:
        logger.error(f"Error fetching attendance: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to fetch attendance: {str(e)}")


@router.get("/attendance/recent")
async def get_recent_attendance(limit: int = 50, user=Depends(get_current_user)):
    """Get recent attendance data from eSSL devices"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    query = supabase.table("attendance").select(
        "*, members(first_name, last_name, email, phone), essl_transactions(log_date_time, transaction_mode, serial_number)"
    ).order("check_in", desc=True).limit(limit)
    
    if location_filter:
        query = query.eq("location_id", location_filter)
    
    result = query.execute()
    return result.data if result.data else []


@router.get("/attendance/stats")
async def get_attendance_stats(user=Depends(get_current_user)):
    """Get attendance statistics for front desk dashboard (including today/yesterday present/absent counts)"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    today = datetime.utcnow().date()
    yesterday = today - timedelta(days=1)
    
    today_str = today.isoformat()
    yesterday_str = yesterday.isoformat()
    
    today_start = f"{today_str} 00:00:00"
    today_end = f"{today_str} 23:59:59"
    yesterday_start = f"{yesterday_str} 00:00:00"
    yesterday_end = f"{yesterday_str} 23:59:59"
    
    # Helper function to build query
    def build_query(date_start, date_end, location_id=None):
        query = supabase.table("attendance").select("id, status").gte("check_in", date_start).lte("check_in", date_end)
        if location_id:
            query = query.eq("location_id", location_id)
        return query
    
    # Today's attendance
    today_query = build_query(today_start, today_end, location_filter)
    today_result = today_query.execute()
    today_data = today_result.data if today_result.data else []
    today_present = len([a for a in today_data if a.get("status") == "present"])
    today_absent = 0  # Would need to calculate from active members who didn't check in
    
    # Yesterday's attendance
    yesterday_query = build_query(yesterday_start, yesterday_end, location_filter)
    yesterday_result = yesterday_query.execute()
    yesterday_data = yesterday_result.data if yesterday_result.data else []
    yesterday_present = len([a for a in yesterday_data if a.get("status") == "present"])
    yesterday_absent = 0  # Would need to calculate from active members who didn't check in
    
    # Today's check-ins (total)
    today_checkins = len(today_data)
    
    # Currently in gym (checked in but not checked out today)
    current_query = supabase.table("attendance").select("id", count="exact").gte("check_in", today_start).lte("check_in", today_end).is_("check_out", "null")
    if location_filter:
        current_query = current_query.eq("location_id", location_filter)
    current_result = current_query.execute()
    currently_in_gym = current_result.count if hasattr(current_result, 'count') else len(current_result.data or [])
    
    # Last 7 days total
    last_7_days = (datetime.utcnow() - timedelta(days=7)).date().isoformat()
    week_query = supabase.table("attendance").select("id", count="exact").gte("check_in", f"{last_7_days} 00:00:00")
    if location_filter:
        week_query = week_query.eq("location_id", location_filter)
    week_result = week_query.execute()
    week_total = week_result.count if hasattr(week_result, 'count') else len(week_result.data or [])
    
    return {
        "today_checkins": today_checkins,
        "today_present": today_present,
        "today_absent": today_absent,
        "yesterday_present": yesterday_present,
        "yesterday_absent": yesterday_absent,
        "currently_in_gym": currently_in_gym,
        "week_total": week_total,
        "last_updated": datetime.utcnow().isoformat()
    }


@router.get("/staff-attendance")
async def get_staff_attendance_today(user=Depends(get_current_user)):
    """Get today's staff attendance from eSSL devices"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    today = datetime.utcnow().date().isoformat()
    
    query = supabase.table("staff_attendance").select(
        "*, users(name, email, role), essl_transactions(log_date_time, transaction_mode, serial_number)"
    ).eq("date", today).order("check_in", desc=True)
    
    if location_filter:
        query = query.eq("location_id", location_filter)
    
    result = query.execute()
    return result.data if result.data else []


@router.post("/whatsapp/festival")
async def send_festival_wish(member_id: str, festival_name: str, user=Depends(get_current_user)):
    wish_id = create_doc("whatsapp_greetings", {
        "member_id": member_id,
        "type": "festival",
        "festival_name": festival_name,
        "sent_by": user.get("userId") or user.get("id"),
        "sent_at": datetime.utcnow().isoformat()
    })
    return {"id": wish_id}

@router.get("/call_assignments")
async def get_call_assignments(user=Depends(get_current_user)):
    """Get call assignments for front desk staff"""
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("call_assignments", limit=500, where=where)

@router.post("/call_assignments")
async def create_call_assignment(payload: dict, user=Depends(get_current_user)):
    """Assign follow-up call to front desk staff"""
    from app.services.supabase_client import get_client
    
    # Get location_id from member or enquiry if not provided
    if not payload.get("location_id"):
        supabase = get_client()
        if payload.get("member_id"):
            member_result = supabase.table("members").select("location_id").eq("id", payload["member_id"]).execute()
            if member_result.data and member_result.data[0].get("location_id"):
                payload["location_id"] = member_result.data[0]["location_id"]
        elif payload.get("enquiry_id"):
            enquiry_result = supabase.table("enquiries").select("location_id").eq("id", payload["enquiry_id"]).execute()
            if enquiry_result.data and enquiry_result.data[0].get("location_id"):
                payload["location_id"] = enquiry_result.data[0]["location_id"]
        
        # Fallback to user's location
        if not payload.get("location_id"):
            location_id = get_location_filter(user)
            if location_id:
                payload["location_id"] = location_id
    
    payload["assigned_by"] = user.get("userId") or user.get("id")
    payload["assigned_at"] = datetime.utcnow().isoformat()
    payload["status"] = "pending"
    assignment_id = create_doc("call_assignments", payload)
    return {"id": assignment_id}

@router.patch("/call_assignments/{assignment_id}")
async def update_call_assignment(assignment_id: str, payload: dict, user=Depends(get_current_user)):
    """Update call assignment status"""
    update_doc("call_assignments", assignment_id, payload)
    return {"ok": True}


# ============================================
# SERVICE CALLS (7-day and Monthly)
# ============================================

@router.get("/service_calls")
async def get_service_calls(call_type: str = None, user=Depends(get_current_user)):
    """Get service calls (7-day or monthly)"""
    location_filter = get_location_filter(user)
    where = []
    if call_type:
        where.append(("call_type", "==", call_type))
    if location_filter:
        where.append(("location_id", "==", location_filter))
    return list_docs("service_calls", limit=500, where=where or None)


@router.post("/service_calls")
async def create_service_call(payload: dict, user=Depends(get_current_user)):
    """Create service call (7-day after joining or monthly)"""
    payload["called_by"] = user.get("uid")
    payload["called_at"] = datetime.utcnow().isoformat()
    payload["status"] = payload.get("status", "completed")
    # Set location from user context
    if not payload.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            payload["location_id"] = location_id
    call_id = create_doc("service_calls", payload)
    return {"id": call_id}


@router.get("/service_calls/due")
async def get_due_service_calls(user=Depends(get_current_user)):
    """Get members due for service calls"""
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    members = list_docs("members", limit=2000, where=where)
    service_calls = list_docs("service_calls", limit=5000, where=where)
    
    today = datetime.utcnow().date()
    due_7day = []
    due_monthly = []
    
    # Create a map of member_id -> last service call
    member_calls = {}
    for call in service_calls:
        mid = call.get("member_id")
        if mid not in member_calls:
            member_calls[mid] = {"7day": None, "monthly": []}
        if call.get("call_type") == "7day":
            member_calls[mid]["7day"] = call
        else:
            member_calls[mid]["monthly"].append(call)
    
    for member in members:
        mid = member.get("id")
        join_date_str = member.get("created_at") or member.get("start_date")
        if not join_date_str:
            continue
        
        try:
            if "T" in str(join_date_str):
                join_date = datetime.fromisoformat(str(join_date_str).replace("Z", "")).date()
            else:
                join_date = date.fromisoformat(str(join_date_str))
        except:
            continue
        
        # 7-day service call check
        days_since_join = (today - join_date).days
        if 7 <= days_since_join <= 14:
            if mid not in member_calls or not member_calls[mid]["7day"]:
                due_7day.append({
                    **member,
                    "days_since_join": days_since_join,
                    "call_type": "7day"
                })
        
        # Monthly service call check - every 30 days after joining
        if days_since_join >= 30:
            monthly_calls = member_calls.get(mid, {}).get("monthly", [])
            last_call_date = None
            if monthly_calls:
                last_call = max(monthly_calls, key=lambda x: x.get("called_at", ""))
                try:
                    last_call_date = datetime.fromisoformat(last_call.get("called_at", "").replace("Z", "")).date()
                except:
                    pass
            
            # If no monthly call in last 30 days
            if not last_call_date or (today - last_call_date).days >= 30:
                due_monthly.append({
                    **member,
                    "days_since_last_call": (today - last_call_date).days if last_call_date else days_since_join,
                    "call_type": "monthly"
                })
    
    return {"7day_due": due_7day, "monthly_due": due_monthly}


# ============================================
# MEMBERSHIP EXPIRY ALERTS
# ============================================

@router.get("/membership_expiry")
async def get_membership_expiry(view: str = "today", user=Depends(get_current_user)):
    """
    Get membership expiries by view:
    - today: Expiring today
    - this_month: Expiring this month
    - previous_3_months: Expired in last 3 months
    - next_month: Expiring next month
    - all_upcoming: All 1, 3, 6 month expiries
    """
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    members = list_docs("members", limit=5000, where=where)
    
    today = datetime.utcnow().date()
    current_month_start = today.replace(day=1)
    next_month_start = (current_month_start + timedelta(days=32)).replace(day=1)
    next_month_end = (next_month_start + timedelta(days=32)).replace(day=1) - timedelta(days=1)
    
    results = []
    
    for member in members:
        expiry_str = member.get("membership_expiry") or member.get("next_payment_date") or member.get("end_date")
        if not expiry_str:
            continue
        
        try:
            if "T" in str(expiry_str):
                expiry_date = datetime.fromisoformat(str(expiry_str).replace("Z", "")).date()
            else:
                expiry_date = date.fromisoformat(str(expiry_str))
        except:
            continue
        
        days_until = (expiry_date - today).days
        member_info = {**member, "expiry_date": expiry_str, "days_until_expiry": days_until}
        
        if view == "today" and expiry_date == today:
            results.append(member_info)
        elif view == "this_month" and expiry_date.month == today.month and expiry_date.year == today.year:
            results.append(member_info)
        elif view == "previous_3_months" and -90 <= days_until < 0:
            results.append(member_info)
        elif view == "next_month" and next_month_start <= expiry_date <= next_month_end:
            results.append(member_info)
        elif view == "all_upcoming" and 0 <= days_until <= 180:  # Next 6 months
            member_info["expiry_category"] = (
                "1_month" if days_until <= 30 else
                "3_months" if days_until <= 90 else
                "6_months"
            )
            results.append(member_info)
    
    # Sort by expiry date
    results.sort(key=lambda x: x.get("days_until_expiry", 0))
    return results


@router.post("/membership_expiry/followup")
async def create_expiry_followup(payload: dict, user=Depends(get_current_user)):
    """Create expiry follow-up record"""
    payload["followed_by"] = user.get("userId") or user.get("id")
    payload["followed_at"] = datetime.utcnow().isoformat()
    followup_id = create_doc("expiry_followups", payload)
    return {"id": followup_id}


@router.get("/membership_expiry/followups")
async def get_expiry_followups(member_id: str = None, user=Depends(get_current_user)):
    """Get expiry follow-up records"""
    where = [("member_id", "==", member_id)] if member_id else None
    return list_docs("expiry_followups", limit=500, where=where)


# ============================================
# PHONE ENQUIRY SHIFT TRANSFER
# ============================================

@router.post("/enquiry/transfer_shift")
async def transfer_enquiry_shift(enquiry_id: str, new_counsellor_id: str, user=Depends(get_current_user)):
    """
    Transfer enquiry to evening shift consultant when visitor comes in evening
    Phone enquiry received by morning consultant but visited in evening - assigned to evening consultant
    """
    enquiry = get_doc("enquiries", enquiry_id)
    if not enquiry:
        raise HTTPException(status_code=404, detail="Enquiry not found")
    
    # Store transfer history
    transfers = enquiry.get("transfer_history", [])
    transfers.append({
        "from_counsellor": enquiry.get("assigned_counselor_id"),
        "to_counsellor": new_counsellor_id,
        "transferred_at": datetime.utcnow().isoformat(),
        "transferred_by": user.get("userId") or user.get("id"),
        "reason": "shift_transfer"
    })
    
    update_doc("enquiries", enquiry_id, {
        "assigned_counselor_id": new_counsellor_id,
        "transfer_history": transfers,
        "last_transferred_at": datetime.utcnow().isoformat()
    })
    
    return {"ok": True, "message": "Enquiry transferred to evening consultant"}


# ============================================
# REFERRAL AUTO-TRANSFER (30 min rule)
# ============================================

@router.get("/referrals/pending_calls")
async def get_pending_referral_calls(user=Depends(get_current_user)):
    """Get referrals where call is pending > 30 minutes (should be auto-transferred)"""
    location_filter = get_location_filter(user)
    where = [("status", "==", "pending")]
    if location_filter:
        where.append(("location_id", "==", location_filter))
    
    referrals = list_docs("referrals", limit=500, where=where)
    now = datetime.utcnow()
    overdue_referrals = []
    
    for ref in referrals:
        created_at = ref.get("created_at")
        if not created_at:
            continue
        
        try:
            created_time = datetime.fromisoformat(created_at.replace("Z", ""))
            minutes_since = (now - created_time).total_seconds() / 60
            
            if minutes_since > 30 and not ref.get("call_made"):
                ref["minutes_overdue"] = minutes_since - 30
                ref["should_transfer"] = True
                overdue_referrals.append(ref)
        except:
            continue
    
    return overdue_referrals


@router.post("/referrals/{referral_id}/transfer")
async def transfer_referral(referral_id: str, new_counsellor_id: str, user=Depends(get_current_user)):
    """Transfer referral to another counsellor (auto-transfer after 30 min rule)"""
    referral = get_doc("referrals", referral_id)
    if not referral:
        raise HTTPException(status_code=404, detail="Referral not found")
    
    update_doc("referrals", referral_id, {
        "assigned_counselor_id": new_counsellor_id,
        "transferred_from": referral.get("created_by"),
        "transferred_at": datetime.utcnow().isoformat(),
        "transfer_reason": "30_min_rule"
    })
    
    return {"ok": True}


@router.post("/referrals/{referral_id}/call_made")
async def mark_referral_call_made(referral_id: str, payload: dict, user=Depends(get_current_user)):
    """Mark referral call as made within 30 minutes"""
    update_doc("referrals", referral_id, {
        "call_made": True,
        "called_at": datetime.utcnow().isoformat(),
        "called_by": user.get("userId") or user.get("id"),
        "call_notes": payload.get("notes", ""),
        "preferred_visit_time": payload.get("preferred_visit_time")
    })
    return {"ok": True}


# ============================================
# MEMBERSHIP ACCESSORIES (Yearly free items)
# ============================================

@router.get("/membership_accessories")
async def get_membership_accessories(user=Depends(get_current_user)):
    """Get free accessories given to yearly members (T-shirt, etc.)"""
    return list_docs("membership_accessories", limit=500)


@router.post("/membership_accessories")
async def record_accessory_given(payload: dict, user=Depends(get_current_user)):
    """Record accessory given to member"""
    payload["given_by"] = user.get("userId") or user.get("id")
    payload["given_at"] = datetime.utcnow().isoformat()
    accessory_id = create_doc("membership_accessories", payload)
    return {"id": accessory_id}


# ============================================
# BUDDY REFERRALS CRUD
# ============================================

@router.post("/buddy_referrals")
async def create_buddy_referral(payload: dict, user=Depends(get_current_user)):
    """Create a new buddy referral"""
    location_filter = get_location_filter(user)
    payload["created_by"] = user.get("userId") or user.get("id")
    payload["status"] = "pending"
    payload["called"] = False
    
    if not payload.get("location_id"):
        if location_filter:
            payload["location_id"] = location_filter
        elif user.get("role") != "superadmin":
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    
    # Get member admission date
    if payload.get("member_id"):
        member = get_doc("members", payload["member_id"])
        if member:
            payload["member_admission_date"] = member.get("created_at") or member.get("join_date") or datetime.utcnow().isoformat()
    
    referral_id = create_doc("buddy_referrals", payload)
    return {"id": referral_id}


@router.get("/buddy_referrals")
async def get_buddy_referrals(
    member_id: str = None,
    status: str = None,
    location_id: str = None,
    user=Depends(get_current_user)
):
    """Get buddy referrals with filters"""
    try:
        location_filter = get_location_filter(user)
        where = []
        
        if member_id:
            where.append(("member_id", "==", member_id))
        if status:
            where.append(("status", "==", status))
        
        # Apply location filter
        final_location = location_id if location_id else location_filter
        if final_location:
            where.append(("location_id", "==", final_location))
        
        referrals = list_docs("buddy_referrals", limit=1000, where=where if where else None, order_by="created_at", order_desc=True)
        
        # Enrich with member names
        for ref in referrals:
            if ref.get("member_id"):
                member = get_doc("members", ref["member_id"])
                if member:
                    ref["member_name"] = f"{member.get('first_name', '')} {member.get('last_name', '')}".strip()
        
        return referrals
    except Exception as e:
        error_msg = str(e)
        # Check if table doesn't exist
        if "does not exist" in error_msg.lower() or "relation" in error_msg.lower() and "not found" in error_msg.lower():
            raise HTTPException(
                status_code=500,
                detail=f"Database table 'buddy_referrals' does not exist. Please run the migration script: backend/migrations/create_buddy_referrals_table.sql"
            )
        raise HTTPException(status_code=500, detail=f"Error fetching buddy referrals: {error_msg}")


@router.get("/buddy_referrals/{referral_id}")
async def get_buddy_referral(referral_id: str, user=Depends(get_current_user)):
    """Get a single buddy referral by ID"""
    referral = get_doc("buddy_referrals", referral_id)
    if not referral:
        raise HTTPException(status_code=404, detail="Buddy referral not found")
    
    # Enrich with member name
    if referral.get("member_id"):
        member = get_doc("members", referral["member_id"])
        if member:
            referral["member_name"] = f"{member.get('first_name', '')} {member.get('last_name', '')}".strip()
    
    return referral


@router.patch("/buddy_referrals/{referral_id}")
async def update_buddy_referral(referral_id: str, payload: dict, user=Depends(get_current_user)):
    """Update a buddy referral"""
    referral = get_doc("buddy_referrals", referral_id)
    if not referral:
        raise HTTPException(status_code=404, detail="Buddy referral not found")
    
    # Don't allow changing member_id or location_id
    payload.pop("member_id", None)
    payload.pop("location_id", None)
    payload["updated_at"] = datetime.utcnow().isoformat()
    
    update_doc("buddy_referrals", referral_id, payload)
    return {"ok": True, "id": referral_id}


@router.delete("/buddy_referrals/{referral_id}")
async def delete_buddy_referral(referral_id: str, user=Depends(get_current_user)):
    """Delete a buddy referral"""
    referral = get_doc("buddy_referrals", referral_id)
    if not referral:
        raise HTTPException(status_code=404, detail="Buddy referral not found")
    
    from app.services.supabase import delete_doc
    delete_doc("buddy_referrals", referral_id)
    return {"ok": True}


@router.post("/buddy_referrals/{referral_id}/call")
async def mark_buddy_referral_called(referral_id: str, payload: dict = None, user=Depends(get_current_user)):
    """Mark buddy referral as called"""
    update_data = {
        "called": True,
        "called_at": datetime.utcnow().isoformat(),
        "status": "called",
        "updated_at": datetime.utcnow().isoformat()
    }
    if payload and payload.get("notes"):
        update_data["notes"] = (get_doc("buddy_referrals", referral_id).get("notes") or "") + f"\n[Call Notes: {payload['notes']}]"
    
    update_doc("buddy_referrals", referral_id, update_data)
    return {"ok": True}


@router.post("/buddy_referrals/{referral_id}/convert")
async def convert_buddy_referral(referral_id: str, user=Depends(get_current_user)):
    """Mark buddy referral as converted"""
    update_data = {
        "status": "converted",
        "converted_at": datetime.utcnow().isoformat(),
        "converted_by": user.get("userId") or user.get("id"),
        "updated_at": datetime.utcnow().isoformat()
    }
    update_doc("buddy_referrals", referral_id, update_data)
    return {"ok": True}


@router.post("/buddy_referrals/{referral_id}/transfer")
async def transfer_buddy_referral(referral_id: str, payload: dict, user=Depends(get_current_user)):
    """Transfer buddy referral to another counsellor"""
    update_data = {
        "assigned_counsellor": payload.get("counsellor", ""),
        "status": "transferred",
        "transferred_at": datetime.utcnow().isoformat(),
        "updated_at": datetime.utcnow().isoformat()
    }
    update_doc("buddy_referrals", referral_id, update_data)
    return {"ok": True}


# ============================================
# BUDDY REFERRAL EXTENSION (1 month)
# ============================================

@router.post("/buddy_referral_extension")
async def create_buddy_referral_extension(payload: dict, user=Depends(get_current_user)):
    """Record buddy referral 1-month extension reward"""
    payload["processed_by"] = user.get("userId") or user.get("id")
    payload["processed_at"] = datetime.utcnow().isoformat()
    payload["extension_days"] = 30  # 1 month
    extension_id = create_doc("referral_extensions", payload)
    
    # Update member's expiry date
    member = get_doc("members", payload.get("member_id"))
    if member and member.get("membership_expiry"):
        try:
            current_expiry = datetime.fromisoformat(member.get("membership_expiry").replace("Z", ""))
            new_expiry = current_expiry + timedelta(days=30)
            update_doc("members", payload.get("member_id"), {
                "membership_expiry": new_expiry.isoformat()
            })
        except:
            pass
    
    return {"id": extension_id}


@router.get("/buddy_referral_extensions")
async def get_buddy_referral_extensions(member_id: str = None, user=Depends(get_current_user)):
    """Get buddy referral extensions"""
    where = [("member_id", "==", member_id)] if member_id else None
    return list_docs("referral_extensions", limit=500, where=where)


# ============================================
# FRONT DESK SALES TARGETS & PERFORMANCE TRACKING
# ============================================

@router.get("/performance/my_stats")
async def get_my_performance_stats(
    period_type: str = "monthly",
    month: int = None,
    year: int = None,
    user=Depends(get_current_user)
):
    """
    Get current user's performance statistics (enquiries created, registrations, conversions, revenue)
    Filters by user's location for location admins
    """
    supabase = get_client()
    user_id = user.get("userId") or user.get("id")
    location_filter = get_location_filter(user)
    today = datetime.utcnow().date()
    
    # Default to current month/year if not specified
    if not year:
        year = today.year
    if not month:
        month = today.month
    
    # Calculate period dates
    if period_type == "daily":
        period_start = today
        period_end = today
    elif period_type == "weekly":
        # Get start of week (Monday)
        days_since_monday = today.weekday()
        period_start = today - timedelta(days=days_since_monday)
        period_end = period_start + timedelta(days=6)
    elif period_type == "monthly":
        period_start = date(year, month, 1)
        if month == 12:
            period_end = date(year + 1, 1, 1) - timedelta(days=1)
        else:
            period_end = date(year, month + 1, 1) - timedelta(days=1)
    else:
        period_start = date(year, 1, 1)
        period_end = date(year, 12, 31)
    
    period_start_str = period_start.isoformat()
    period_end_str = period_end.isoformat()
    
    # Get enquiries created by this user in period (filtered by location)
    enquiries_query = supabase.table("enquiries").select("id", count="exact").eq("created_by", user_id)
    if period_type != "yearly":
        enquiries_query = enquiries_query.gte("created_at", period_start_str).lte("created_at", period_end_str)
    if location_filter:
        enquiries_query = enquiries_query.eq("location_id", location_filter)
    enquiries_result = enquiries_query.execute()
    enquiries_count = enquiries_result.count if hasattr(enquiries_result, 'count') else len(enquiries_result.data or [])
    
    # Get members registered by this user in period (filtered by location)
    members_query = supabase.table("members").select("id, amount, enquiry_id", count="exact").eq("created_by", user_id)
    if period_type != "yearly":
        members_query = members_query.gte("created_at", period_start_str).lte("created_at", period_end_str)
    if location_filter:
        members_query = members_query.eq("location_id", location_filter)
    members_result = members_query.execute()
    members_data = members_result.data if members_result.data else []
    registrations_count = members_result.count if hasattr(members_result, 'count') else len(members_data)
    
    # Calculate revenue from registrations
    total_revenue = sum(float(m.get("amount") or 0) for m in members_data)
    
    # Count conversions (members that came from enquiries)
    conversions_count = sum(1 for m in members_data if m.get("enquiry_id"))
    
    # Calculate conversion rate
    conversion_rate = (conversions_count / enquiries_count * 100) if enquiries_count > 0 else 0
    
    return {
        "user_id": user_id,
        "location_id": location_filter,
        "period_type": period_type,
        "period_start": period_start_str,
        "period_end": period_end_str,
        "enquiries_created": enquiries_count,
        "members_registered": registrations_count,
        "enquiries_converted": conversions_count,
        "total_revenue": total_revenue,
        "conversion_rate": round(conversion_rate, 2)
    }


@router.get("/performance/targets")
async def get_my_targets(
    period_type: str = "monthly",
    month: int = None,
    year: int = None,
    week: int = None,  # Optional: for weekly targets
    user_id: str = None,  # Optional: for admins/operations to view specific user's targets
    location_id: str = None,  # Optional: for filtering by location
    user=Depends(get_current_user)
):
    """
    Get sales targets for current user, or all targets if admin/operations manager.
    If user_id is provided and user is admin/operations, return that user's targets.
    If no user_id and user is admin/operations, return all targets for their location.
    """
    supabase = get_client()
    current_user_id = user.get("userId") or user.get("id")
    user_role = user.get("role")
    today = datetime.utcnow().date()
    
    if not year:
        year = today.year
    if not month:
        month = today.month
    if not week and period_type == "weekly":
        week = today.isocalendar()[1]
    
    # Check if user is admin/operations manager requesting all targets
    is_admin_or_ops = user_role in ["admin", "superadmin", "super_admin", "operations"]
    
    if is_admin_or_ops and not user_id:
        # Admin/Operations: Get all targets for their location
        location_filter = get_location_filter(user)
        query = supabase.table("front_desk_targets").select("*").eq("target_period", period_type).eq("target_year", year)
        
        if period_type in ["monthly", "quarterly", "yearly"]:
            query = query.eq("target_month", month)
        elif period_type == "weekly":
            # Use provided week or current week
            week_num = week or today.isocalendar()[1]
            query = query.eq("target_week", week_num)
        
        # Filter by location if not superadmin
        if location_filter and user_role not in ["superadmin", "super_admin"]:
            # Get all front desk users for this location
            fd_users_query = supabase.table("users").select("id").eq("role", "front_desk").eq("location_id", location_filter)
            fd_users_result = fd_users_query.execute()
            fd_user_ids = [u["id"] for u in (fd_users_result.data or [])]
            if fd_user_ids:
                query = query.in_("user_id", fd_user_ids)
            else:
                return []
        
        # Also filter by location_id parameter if provided
        if location_id:
            fd_users_query = supabase.table("users").select("id").eq("role", "front_desk").eq("location_id", location_id)
            fd_users_result = fd_users_query.execute()
            fd_user_ids = [u["id"] for u in (fd_users_result.data or [])]
            if fd_user_ids:
                query = query.in_("user_id", fd_user_ids)
            else:
                return []
        
        result = query.execute()
        return result.data if result.data else []
    elif is_admin_or_ops and user_id:
        # Admin/Operations: Get specific user's targets
        query = supabase.table("front_desk_targets").select("*").eq("user_id", user_id).eq("target_period", period_type).eq("target_year", year)
        if period_type in ["monthly", "quarterly", "yearly"]:
            query = query.eq("target_month", month)
        elif period_type == "weekly":
            week_num = week or today.isocalendar()[1]
            query = query.eq("target_week", week_num)
        result = query.execute()
        targets = result.data if result.data else []
        return targets[0] if targets else None
    else:
        # Regular user: Get only their own targets
        # Try multiple ID formats to ensure we find the target
        # First try with current_user_id
        query = supabase.table("front_desk_targets").select("*").eq("user_id", current_user_id).eq("target_period", period_type).eq("target_year", year)
        if period_type in ["monthly", "quarterly", "yearly"]:
            query = query.eq("target_month", month)
        elif period_type == "weekly":
            week_num = week or today.isocalendar()[1]
            query = query.eq("target_week", week_num)
        result = query.execute()
        targets = result.data if result.data else []
        
        # If no target found, try with uid (for backward compatibility)
        if not targets and user.get("uid"):
            query2 = supabase.table("front_desk_targets").select("*").eq("user_id", user.get("uid")).eq("target_period", period_type).eq("target_year", year)
            if period_type in ["monthly", "quarterly", "yearly"]:
                query2 = query2.eq("target_month", month)
            elif period_type == "weekly":
                week_num = week or today.isocalendar()[1]
                query2 = query2.eq("target_week", week_num)
            result2 = query2.execute()
            targets = result2.data if result2.data else []
        
        return targets[0] if targets else None


@router.post("/performance/targets")
async def create_or_update_target(payload: dict, user=Depends(get_current_user)):
    """Create or update sales target (admin/operations manager only)"""
    # Check if user has permission (admin/superadmin/operations manager)
    user_role = user.get("role")
    if user_role not in ["admin", "superadmin", "super_admin", "operations"]:
        raise HTTPException(status_code=403, detail="Only admins and operations managers can set targets")
    
    supabase = get_client()
    target_user_id = payload.get("user_id")
    period_type = payload.get("target_period", "monthly")
    target_year = payload.get("target_year")
    target_month = payload.get("target_month")
    target_week = payload.get("target_week")
    
    if not target_user_id or not target_year:
        raise HTTPException(status_code=400, detail="user_id, target_year are required")
    
    # Check if target already exists
    query = supabase.table("front_desk_targets").select("id").eq("user_id", target_user_id).eq("target_period", period_type).eq("target_year", target_year)
    if period_type in ["monthly", "quarterly", "yearly"] and target_month:
        query = query.eq("target_month", target_month)
    elif period_type == "weekly" and target_week:
        query = query.eq("target_week", target_week)
    
    existing = query.execute()
    
    target_data = {
        "user_id": target_user_id,
        "target_period": period_type,
        "target_year": target_year,
        "target_month": target_month,
        "target_week": target_week,
        "target_enquiries": payload.get("target_enquiries", 0),
        "target_registrations": payload.get("target_registrations", 0),
        "target_conversions": payload.get("target_conversions", 0),
        "target_revenue": payload.get("target_revenue", 0),
        "created_by": user.get("userId") or user.get("id"),
        "updated_at": datetime.utcnow().isoformat()
    }
    
    if existing.data:
        # Update existing target
        target_id = existing.data[0]["id"]
        supabase.table("front_desk_targets").update(target_data).eq("id", target_id).execute()
        return {"id": target_id, "updated": True}
    else:
        # Create new target
        target_data["created_at"] = datetime.utcnow().isoformat()
        result = supabase.table("front_desk_targets").insert(target_data).execute()
        return {"id": result.data[0]["id"], "created": True}


@router.get("/performance/dashboard")
async def get_performance_dashboard(user=Depends(get_current_user)):
    """Get comprehensive performance dashboard data for current user"""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        today = datetime.utcnow().date()
        current_month = today.month
        current_year = today.year
        
        # Get current period stats
        current_stats = await get_my_performance_stats("monthly", current_month, current_year, user)
        
        # Get current month target - always try to fetch, even if it might be None
        try:
            current_target = await get_my_targets("monthly", current_month, current_year, user)
        except Exception as e:
            logger.warning(f"Error fetching targets: {str(e)}, continuing without targets")
            current_target = None
        
        # Calculate progress percentages (only if target exists)
        target_enquiries = current_target.get("target_enquiries", 0) if current_target else 0
        target_registrations = current_target.get("target_registrations", 0) if current_target else 0
        target_revenue = float(current_target.get("target_revenue", 0)) if current_target else 0
        
        progress_enquiries = (current_stats["enquiries_created"] / target_enquiries * 100) if target_enquiries > 0 else 0
        progress_registrations = (current_stats["members_registered"] / target_registrations * 100) if target_registrations > 0 else 0
        progress_revenue = (current_stats["total_revenue"] / target_revenue * 100) if target_revenue > 0 else 0
        
        # Always return stats, even if targets are None
        return {
            "current_period": {
                "type": "monthly",
                "month": current_month,
                "year": current_year
            },
            "stats": current_stats,
            "targets": current_target,  # Can be None if no targets set
            "progress": {
                "enquiries": round(progress_enquiries, 1),
                "registrations": round(progress_registrations, 1),
                "revenue": round(progress_revenue, 1)
            }
        }
    except Exception as e:
        logger.error(f"Error fetching performance dashboard: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to fetch performance dashboard: {str(e)}")


# ============================================
# THANK YOU MESSAGES - REMOVED
# Functionality has been replaced with automated notifications
# ============================================


# ============================================
# WORKOUT CARDS
# ============================================

@router.get("/workout_cards")
async def get_workout_cards(
    member_id: str = None,
    trainer_id: str = None,
    status: str = None,
    limit: int = 100,
    user=Depends(get_current_user)
):
    """Get workout cards"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    query = supabase.table("workout_cards").select(
        "*, members(first_name, last_name, member_id)"
    ).order("created_date", desc=True).limit(limit)
    
    if member_id:
        query = query.eq("member_id", member_id)
    if trainer_id:
        query = query.eq("trainer_id", trainer_id)
    if status:
        query = query.eq("status", status)
    if location_filter:
        query = query.eq("location_id", location_filter)
    
    result = query.execute()
    return result.data if result.data else []


@router.post("/workout_cards")
async def create_workout_card(payload: dict, user=Depends(get_current_user)):
    """Create workout card"""
    supabase = get_client()
    user_id = user.get("userId") or user.get("id")
    location_id = user.get("location_id")
    
    # Get member to verify location
    if payload.get("member_id"):
        member_result = supabase.table("members").select("location_id").eq("id", payload["member_id"]).execute()
        if member_result.data:
            member_location = member_result.data[0].get("location_id")
            if location_id and member_location != location_id:
                raise HTTPException(status_code=403, detail="Member not in your location")
    
    # If trainer_name is provided, try to find trainer_id
    trainer_id = payload.get("trainer_id")
    if payload.get("trainer_name") and not trainer_id:
        trainer_result = supabase.table("users").select("id").ilike("name", f"%{payload['trainer_name']}%").eq("role", "trainer").limit(1).execute()
        if trainer_result.data:
            trainer_id = trainer_result.data[0]["id"]
    
    card_data = {
        "member_id": payload.get("member_id"),
        "trainer_name": payload.get("trainer_name", ""),
        "trainer_id": trainer_id,
        "created_date": payload.get("created_date", datetime.utcnow().date().isoformat()),
        "notes": payload.get("notes", ""),
        "exercises": payload.get("exercises", []),
        "status": payload.get("status", "active"),
        "location_id": location_id,
        "created_by": user_id,
        "created_at": datetime.utcnow().isoformat(),
        "updated_at": datetime.utcnow().isoformat()
    }
    
    result = supabase.table("workout_cards").insert(card_data).execute()
    if result.data:
        return {"id": result.data[0]["id"], "message": "Workout card created successfully"}
    raise HTTPException(status_code=400, detail="Failed to create workout card")


@router.patch("/workout_cards/{card_id}")
async def update_workout_card(card_id: str, payload: dict, user=Depends(get_current_user)):
    """Update workout card"""
    supabase = get_client()
    user_id = user.get("userId") or user.get("id")
    
    # Verify card exists and user has permission
    card_result = supabase.table("workout_cards").select("location_id").eq("id", card_id).execute()
    if not card_result.data:
        raise HTTPException(status_code=404, detail="Workout card not found")
    
    location_filter = get_location_filter(user)
    if location_filter and card_result.data[0].get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Not authorized to update this card")
    
    update_data = {**payload, "updated_at": datetime.utcnow().isoformat()}
    
    result = supabase.table("workout_cards").update(update_data).eq("id", card_id).execute()
    if result.data:
        return {"id": card_id, "message": "Workout card updated successfully"}
    raise HTTPException(status_code=400, detail="Failed to update workout card")


@router.get("/sales/overall_stats")
async def get_overall_sales_stats(
    period_type: str = "monthly",
    month: int = None,
    year: int = None,
    location_id: str = None,
    user=Depends(get_current_user)
):
    """Get overall sales statistics (Super Admin: all locations, Location Admin: specific location)"""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        supabase = get_client()
        user_role = user.get("role") or ""
        today = datetime.utcnow().date()
        
        # Default to current month/year if not specified
        if not year:
            year = today.year
        if not month:
            month = today.month
        
        # Calculate period dates
        if period_type == "monthly":
            period_start = date(year, month, 1)
            if month == 12:
                period_end = date(year + 1, 1, 1) - timedelta(days=1)
            else:
                period_end = date(year, month + 1, 1) - timedelta(days=1)
        else:
            period_start = date(year, 1, 1)
            period_end = date(year, 12, 31)
        
        period_start_str = period_start.isoformat()
        period_end_str = period_end.isoformat()
        
        # Determine location filter
        location_filter = None
        if user_role in ["superadmin", "super_admin"]:
            # Super admin can see all or filter by location_id
            location_filter = location_id
        else:
            # Location admin sees only their location
            location_filter = get_location_filter(user)
        
        # Get all enquiries in period
        try:
            enquiries_query = supabase.table("enquiries").select("id", count="exact")
            if period_type != "yearly":
                enquiries_query = enquiries_query.gte("created_at", period_start_str).lte("created_at", period_end_str)
            if location_filter:
                enquiries_query = enquiries_query.eq("location_id", location_filter)
            enquiries_result = enquiries_query.execute()
            total_enquiries = enquiries_result.count if hasattr(enquiries_result, 'count') else len(enquiries_result.data or [])
        except Exception as e:
            logger.warning(f"Error fetching enquiries: {e}")
            total_enquiries = 0
        
        # Get all members registered in period
        try:
            members_query = supabase.table("members").select("id, enquiry_id", count="exact")
            if period_type != "yearly":
                members_query = members_query.gte("created_at", period_start_str).lte("created_at", period_end_str)
            if location_filter:
                members_query = members_query.eq("location_id", location_filter)
            members_result = members_query.execute()
            members_data = members_result.data if members_result.data else []
            total_registrations = members_result.count if hasattr(members_result, 'count') else len(members_data)
        except Exception as e:
            logger.warning(f"Error fetching members: {e}")
            members_data = []
            total_registrations = 0
        
        # Calculate revenue from payments table (completed payments in period)
        total_revenue = 0
        try:
            payments_query = supabase.table("payments").select("amount")
            if period_type != "yearly":
                payments_query = payments_query.gte("payment_date", period_start_str).lte("payment_date", period_end_str)
            payments_query = payments_query.eq("status", "completed")
            if location_filter:
                payments_query = payments_query.eq("location_id", location_filter)
            payments_result = payments_query.execute()
            payments_data = payments_result.data if payments_result.data else []
            total_revenue = sum(float(p.get("amount") or 0) for p in payments_data)
        except Exception as e:
            logger.warning(f"Error fetching payments: {e}")
            total_revenue = 0
        
        # Count conversions (members that came from enquiries)
        total_conversions = 0
        try:
            total_conversions = sum(1 for m in members_data if m.get("enquiry_id"))
        except Exception as e:
            logger.warning(f"Error calculating conversions: {e}")
            total_conversions = 0
        
        # Calculate conversion rate
        conversion_rate = 0
        try:
            conversion_rate = (total_conversions / total_enquiries * 100) if total_enquiries > 0 else 0
        except Exception as e:
            logger.warning(f"Error calculating conversion rate: {e}")
            conversion_rate = 0
        
        return {
            "period_type": period_type,
            "period_start": period_start_str,
            "period_end": period_end_str,
            "location_id": location_filter,
            "enquiries_created": total_enquiries,
            "members_registered": total_registrations,
            "enquiries_converted": total_conversions,
            "total_revenue": total_revenue,
            "conversion_rate": round(conversion_rate, 2)
        }
    except Exception as e:
        logger.error(f"Error in get_overall_sales_stats: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to fetch sales stats: {str(e)}")


@router.get("/sales/top_performers")
async def get_top_performers(
    period_type: str = "monthly",
    month: int = None,
    year: int = None,
    limit: int = 10,
    sort_by: str = "revenue",  # revenue, registrations, conversions, enquiries
    location_id: str = None,
    user=Depends(get_current_user)
):
    """Get top performing front desk users"""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        user_role = user.get("role") or ""
        # Allow front_desk users to see their own location's performers
        if user_role not in ["superadmin", "super_admin", "admin", "operations", "front_desk"]:
            raise HTTPException(status_code=403, detail="Access denied")
        
        supabase = get_client()
        today = datetime.utcnow().date()
        
        if not year:
            year = today.year
        if not month:
            month = today.month
        
        # Calculate period dates
        if period_type == "monthly":
            period_start = date(year, month, 1)
            if month == 12:
                period_end = date(year + 1, 1, 1) - timedelta(days=1)
            else:
                period_end = date(year, month + 1, 1) - timedelta(days=1)
        else:
            period_start = date(year, 1, 1)
            period_end = date(year, 12, 31)
        
        period_start_str = period_start.isoformat()
        period_end_str = period_end.isoformat()
        
        # Get all front desk users
        front_desk_query = supabase.table("users").select("id, name, email, location_id").eq("role", "front_desk").eq("is_active", True)
        
        # Determine location filter
        if user_role in ["superadmin", "super_admin"]:
            # Super admin can filter by location_id parameter or see all
            if location_id:
                front_desk_query = front_desk_query.eq("location_id", location_id)
        else:
            # Location admin or front_desk sees only their location
            location_filter = get_location_filter(user)
            if location_filter:
                front_desk_query = front_desk_query.eq("location_id", location_filter)
        
        front_desk_result = front_desk_query.execute()
        front_desk_users = front_desk_result.data if front_desk_result.data else []
        
        # Get performance for each user
        performers = []
        for fd_user in front_desk_users:
            user_id = fd_user["id"]
            
            try:
                # Get enquiries created
                enquiries_query = supabase.table("enquiries").select("id", count="exact").eq("created_by", user_id)
                if period_type != "yearly":
                    enquiries_query = enquiries_query.gte("created_at", period_start_str).lte("created_at", period_end_str)
                enquiries_result = enquiries_query.execute()
                enquiries_count = enquiries_result.count if hasattr(enquiries_result, 'count') else len(enquiries_result.data or [])
            except Exception as e:
                logger.warning(f"Error fetching enquiries for user {user_id}: {e}")
                enquiries_count = 0
            
            try:
                # Get members registered
                members_query = supabase.table("members").select("id, enquiry_id", count="exact").eq("created_by", user_id)
                if period_type != "yearly":
                    members_query = members_query.gte("created_at", period_start_str).lte("created_at", period_end_str)
                members_result = members_query.execute()
                members_data = members_result.data if members_result.data else []
                registrations_count = members_result.count if hasattr(members_result, 'count') else len(members_data)
            except Exception as e:
                logger.warning(f"Error fetching members for user {user_id}: {e}")
                members_data = []
                registrations_count = 0
            
            try:
                # Calculate revenue from payments table (completed payments created by this user in period)
                payments_query = supabase.table("payments").select("amount").eq("created_by", user_id).eq("status", "completed")
                if period_type != "yearly":
                    payments_query = payments_query.gte("payment_date", period_start_str).lte("payment_date", period_end_str)
                payments_result = payments_query.execute()
                payments_data = payments_result.data if payments_result.data else []
                total_revenue = sum(float(p.get("amount") or 0) for p in payments_data)
            except Exception as e:
                logger.warning(f"Error fetching payments for user {user_id}: {e}")
                total_revenue = 0
            
            # Count conversions (members that came from enquiries)
            conversions_count = 0
            conversion_rate = 0
            try:
                conversions_count = sum(1 for m in members_data if m.get("enquiry_id"))
                conversion_rate = (conversions_count / enquiries_count * 100) if enquiries_count > 0 else 0
            except Exception as e:
                logger.warning(f"Error calculating conversions for user {user_id}: {e}")
                conversions_count = 0
                conversion_rate = 0
            
            performers.append({
                "user_id": user_id,
                "name": fd_user.get("name") or fd_user.get("email", "Unknown"),
                "email": fd_user.get("email"),
                "location_id": fd_user.get("location_id"),
                "enquiries_created": enquiries_count,
                "members_registered": registrations_count,
                "conversions": conversions_count,
                "revenue": total_revenue,
                "conversion_rate": round(conversion_rate, 2)
            })
        
        # Sort by specified metric
        if sort_by == "revenue":
            performers.sort(key=lambda x: x["revenue"], reverse=True)
        elif sort_by == "registrations":
            performers.sort(key=lambda x: x["members_registered"], reverse=True)
        elif sort_by == "conversions":
            performers.sort(key=lambda x: x["conversions"], reverse=True)
        elif sort_by == "enquiries":
            performers.sort(key=lambda x: x["enquiries_created"], reverse=True)
        
        # Get location names
        location_ids = list(set([p["location_id"] for p in performers if p["location_id"]]))
        locations_map = {}
        if location_ids:
            try:
                locations_result = supabase.table("locations").select("id, name").in_("id", location_ids).execute()
                if locations_result.data:
                    locations_map = {loc["id"]: loc["name"] for loc in locations_result.data}
            except Exception as e:
                logger.warning(f"Error fetching location names: {e}")
        
        # Add location names to performers
        for performer in performers:
            performer["location_name"] = locations_map.get(performer["location_id"], "Unknown")
        
        return {
            "period": {
                "type": period_type,
                "month": month,
                "year": year
            },
            "top_performers": performers[:limit]
        }
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error in get_top_performers: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to fetch top performers: {str(e)}")


@router.get("/sales/location_stats")
async def get_location_sales_stats(
    period_type: str = "monthly",
    month: int = None,
    year: int = None,
    user=Depends(get_current_user)
):
    """Get sales statistics by location"""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        user_role = user.get("role") or ""
        # Allow front_desk users to see their own location's stats
        if user_role not in ["superadmin", "super_admin", "admin", "front_desk"]:
            raise HTTPException(status_code=403, detail="Access denied")
        
        # For front_desk users, only show their location
        if user_role == "front_desk":
            location_filter = get_location_filter(user)
            if location_filter:
                # Return stats for only their location
                # This will be handled in the loop below
                pass
        
        supabase = get_client()
        today = datetime.utcnow().date()
        
        if not year:
            year = today.year
        if not month:
            month = today.month
        
        # Calculate period dates
        if period_type == "monthly":
            period_start = date(year, month, 1)
            if month == 12:
                period_end = date(year + 1, 1, 1) - timedelta(days=1)
            else:
                period_end = date(year, month + 1, 1) - timedelta(days=1)
        else:
            period_start = date(year, 1, 1)
            period_end = date(year, 12, 31)
        
        period_start_str = period_start.isoformat()
        period_end_str = period_end.isoformat()
        
        # Get locations based on user role
        try:
            if user_role == "front_desk":
                # Front desk users only see their location
                location_filter = get_location_filter(user)
                if location_filter:
                    locations_result = supabase.table("locations").select("id, name").eq("id", location_filter).eq("is_active", True).execute()
                else:
                    locations_result = supabase.table("locations").select("id, name").eq("is_active", True).execute()
            else:
                # Super admins and admins see all locations
                locations_result = supabase.table("locations").select("id, name").eq("is_active", True).execute()
            locations = locations_result.data if locations_result.data else []
        except Exception as e:
            logger.warning(f"Error fetching locations: {e}")
            locations = []
        
        location_stats = []
        for location in locations:
            try:
                location_id = location["id"]
                location_name = location["name"]
                
                # Get enquiries for this location
                try:
                    enquiries_query = supabase.table("enquiries").select("id", count="exact").eq("location_id", location_id)
                    if period_type != "yearly":
                        enquiries_query = enquiries_query.gte("created_at", period_start_str).lte("created_at", period_end_str)
                    enquiries_result = enquiries_query.execute()
                    enquiries_count = enquiries_result.count if hasattr(enquiries_result, 'count') else len(enquiries_result.data or [])
                except Exception as e:
                    logger.warning(f"Error fetching enquiries for location {location_id}: {e}")
                    enquiries_count = 0
                
                # Get members for this location
                try:
                    members_query = supabase.table("members").select("id, amount, enquiry_id", count="exact").eq("location_id", location_id)
                    if period_type != "yearly":
                        members_query = members_query.gte("created_at", period_start_str).lte("created_at", period_end_str)
                    members_result = members_query.execute()
                    members_data = members_result.data if members_result.data else []
                    registrations_count = members_result.count if hasattr(members_result, 'count') else len(members_data)
                except Exception as e:
                    logger.warning(f"Error fetching members for location {location_id}: {e}")
                    members_data = []
                    registrations_count = 0
                
                # Calculate revenue and conversions
                total_revenue = sum(float(m.get("amount") or 0) for m in members_data)
                conversions_count = sum(1 for m in members_data if m.get("enquiry_id"))
                conversion_rate = (conversions_count / enquiries_count * 100) if enquiries_count > 0 else 0
                
                location_stats.append({
                    "location_id": location_id,
                    "location_name": location_name,
                    "enquiries_created": enquiries_count,
                    "members_registered": registrations_count,
                    "conversions": conversions_count,
                    "revenue": total_revenue,
                    "conversion_rate": round(conversion_rate, 2)
                })
            except Exception as e:
                logger.warning(f"Error processing location {location.get('id', 'unknown')}: {e}")
                continue
        
        # Sort by revenue
        location_stats.sort(key=lambda x: x["revenue"], reverse=True)
        
        return {
            "period": {
                "type": period_type,
                "month": month,
                "year": year
            },
            "location_stats": location_stats
        }
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error in get_location_sales_stats: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to fetch location sales stats: {str(e)}")


@router.get("/performance/all_users")
async def get_all_users_performance(
    period_type: str = "monthly",
    month: int = None,
    year: int = None,
    user=Depends(get_current_user)
):
    """Get performance data for all front desk users (admin/operations manager only)"""
    # Check if user has permission
    user_role = user.get("role")
    if user_role not in ["admin", "superadmin", "super_admin", "operations"]:
        raise HTTPException(status_code=403, detail="Only admins and operations managers can view all users' performance")
    
    supabase = get_client()
    today = datetime.utcnow().date()
    
    # Default to current month/year if not specified
    if not year:
        year = today.year
    if not month:
        month = today.month
    
    # Get all front desk users
    front_desk_query = supabase.table("users").select("id, name, email").eq("role", "front_desk").eq("is_active", True)
    location_filter = get_location_filter(user)
    if location_filter:
        front_desk_query = front_desk_query.eq("location_id", location_filter)
    front_desk_result = front_desk_query.execute()
    front_desk_users = front_desk_result.data if front_desk_result.data else []
    
    # Calculate period dates
    if period_type == "monthly":
        period_start = date(year, month, 1)
        if month == 12:
            period_end = date(year + 1, 1, 1) - timedelta(days=1)
        else:
            period_end = date(year, month + 1, 1) - timedelta(days=1)
    else:
        period_start = date(year, 1, 1)
        period_end = date(year, 12, 31)
    
    period_start_str = period_start.isoformat()
    period_end_str = period_end.isoformat()
    
    # Get performance for each user
    all_performance = []
    for fd_user in front_desk_users:
        user_id = fd_user["id"]
        
        # Get enquiries created
        enquiries_query = supabase.table("enquiries").select("id", count="exact").eq("created_by", user_id)
        if period_type != "yearly":
            enquiries_query = enquiries_query.gte("created_at", period_start_str).lte("created_at", period_end_str)
        enquiries_result = enquiries_query.execute()
        enquiries_count = enquiries_result.count if hasattr(enquiries_result, 'count') else len(enquiries_result.data or [])
        
        # Get members registered
        members_query = supabase.table("members").select("id, amount, enquiry_id", count="exact").eq("created_by", user_id)
        if period_type != "yearly":
            members_query = members_query.gte("created_at", period_start_str).lte("created_at", period_end_str)
        members_result = members_query.execute()
        members_data = members_result.data if members_result.data else []
        registrations_count = members_result.count if hasattr(members_result, 'count') else len(members_data)
        
        # Calculate revenue and conversions
        total_revenue = sum(float(m.get("amount") or 0) for m in members_data)
        conversions_count = sum(1 for m in members_data if m.get("enquiry_id"))
        conversion_rate = (conversions_count / enquiries_count * 100) if enquiries_count > 0 else 0
        
        # Get targets
        target_query = supabase.table("front_desk_targets").select("*").eq("user_id", user_id).eq("target_period", period_type).eq("target_year", year)
        if period_type in ["monthly", "quarterly", "yearly"]:
            target_query = target_query.eq("target_month", month)
        target_result = target_query.execute()
        target = target_result.data[0] if target_result.data else None
        
        all_performance.append({
            "user": {
                "id": user_id,
                "name": fd_user.get("name"),
                "email": fd_user.get("email")
            },
            "stats": {
                "enquiries_created": enquiries_count,
                "members_registered": registrations_count,
                "enquiries_converted": conversions_count,
                "total_revenue": total_revenue,
                "conversion_rate": round(conversion_rate, 2)
            },
            "targets": target,
            "progress": {
                "enquiries": round((enquiries_count / target.get("target_enquiries", 1) * 100) if target and target.get("target_enquiries", 0) > 0 else 0, 1),
                "registrations": round((registrations_count / target.get("target_registrations", 1) * 100) if target and target.get("target_registrations", 0) > 0 else 0, 1),
                "revenue": round((total_revenue / float(target.get("target_revenue", 1)) * 100) if target and target.get("target_revenue", 0) > 0 else 0, 1)
            }
        })
    
    return {
        "period": {
            "type": period_type,
            "month": month,
            "year": year,
            "start": period_start_str,
            "end": period_end_str
        },
        "users_performance": all_performance
    }


# ============================================
# FESTIVAL & NATIONAL DAYS WISHES
# ============================================

@router.get("/festival_national_days")
async def get_festival_national_days(
    day_type: str = None,
    is_active: bool = True,
    user=Depends(get_current_user)
):
    """Get festival and national days"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    query = supabase.table("festival_national_days").select("*").eq("is_active", is_active).order("date")
    
    if day_type:
        query = query.eq("day_type", day_type)
    if location_filter:
        query = query.or_(f"location_id.eq.{location_filter},location_id.is.null")
    
    result = query.execute()
    return result.data if result.data else []


@router.post("/festival_national_days")
async def create_festival_national_day(payload: dict, user=Depends(get_current_user)):
    """Create festival or national day"""
    supabase = get_client()
    location_id = user.get("location_id")
    
    event_data = {
        "name": payload.get("name"),
        "day_type": payload.get("day_type", "festival"),
        "date": payload.get("date"),
        "is_recurring": payload.get("is_recurring", True),
        "year": payload.get("year"),
        "message_template": payload.get("message_template", ""),
        "is_active": payload.get("is_active", True),
        "location_id": location_id if payload.get("location_specific", False) else None
    }
    
    result = supabase.table("festival_national_days").insert(event_data).execute()
    if result.data:
        return {"id": result.data[0]["id"], "message": "Festival/National day created successfully"}
    raise HTTPException(status_code=400, detail="Failed to create event")


@router.get("/festival_national_days/wishes")
async def get_festival_national_days_wishes(
    date: str = None,
    user=Depends(get_current_user)
):
    """Get festival and national days wishes for a specific date"""
    from app.services.automation_service import get_festival_national_days_wishes
    
    if date:
        target_date = datetime.fromisoformat(date)
    else:
        target_date = datetime.now()
    
    wishes = await get_festival_national_days_wishes(target_date)
    return wishes


@router.post("/festival_national_days/send_wishes")
async def send_festival_national_days_wishes(
    event_id: str = None,
    date: str = None,
    user=Depends(get_current_user)
):
    """Send festival/national days wishes to all eligible members"""
    from app.services.automation_service import get_festival_national_days_wishes
    
    if date:
        target_date = datetime.fromisoformat(date)
    else:
        target_date = datetime.now()
    
    wishes = await get_festival_national_days_wishes(target_date)
    
    # Filter by event_id if provided
    if event_id:
        supabase = get_client()
        event_result = supabase.table("festival_national_days").select("name, day_type").eq("id", event_id).execute()
        if event_result.data:
            event = event_result.data[0]
            wishes = [w for w in wishes if w.get("event_name") == event["name"]]
    
    # Birthday wishes are now handled by automated notifications
    # No need to store in thank_you_messages table as that functionality has been removed
    sent_count = len(wishes)
    
    return {
        "message": f"Processed {sent_count} wishes successfully",
        "count": sent_count,
        "wishes": wishes
    }


# ============================================
# AUTOMATION ENDPOINTS
# ============================================

@router.post("/automation/check_referral_calls")
async def check_referral_call_automation(user=Depends(get_current_user)):
    """Check and auto-transfer referral calls past 30-minute deadline"""
    from app.services.automation_service import check_referral_call_deadlines
    
    # Only operations, admin, or superadmin can trigger
    user_role = user.get("role")
    if user_role not in ["admin", "superadmin", "super_admin", "operations"]:
        raise HTTPException(status_code=403, detail="Only admins can trigger automation")
    
    transfers = await check_referral_call_deadlines()
    return {
        "message": f"Checked referral calls. {len(transfers)} transfers made.",
        "transfers": transfers
    }


@router.post("/automation/schedule_massage_notifications")
async def schedule_massage_notifications_automation(user=Depends(get_current_user)):
    """Schedule massage notifications based on timings"""
    from app.services.automation_service import schedule_massage_notifications
    
    # Only operations, admin, or superadmin can trigger
    user_role = user.get("role")
    if user_role not in ["admin", "superadmin", "super_admin", "operations", "pt_manager"]:
        raise HTTPException(status_code=403, detail="Only admins and PT managers can trigger automation")
    
    scheduled_count = await schedule_massage_notifications()
    return {
        "message": f"Scheduled {scheduled_count} massage notifications",
        "count": scheduled_count
    }


@router.post("/automation/transfer_phone_enquiry")
async def transfer_phone_enquiry_automation(
    enquiry_id: str,
    visited_at: str = None,
    user=Depends(get_current_user)
):
    """Transfer phone enquiry from morning to evening consultant"""
    from app.services.automation_service import transfer_phone_enquiry_to_shift
    
    if visited_at:
        visited_datetime = datetime.fromisoformat(visited_at)
    else:
        visited_datetime = datetime.now()
    
    result = await transfer_phone_enquiry_to_shift(enquiry_id, visited_datetime)
    
    if result:
        return {
            "message": "Enquiry transferred successfully",
            "transfer": result
        }
    else:
        return {
            "message": "No transfer needed",
            "transfer": None
        }
