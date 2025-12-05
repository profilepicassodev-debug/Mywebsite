from datetime import datetime, timedelta, date
from fastapi import APIRouter, Depends, HTTPException
from app.services.supabase import create_doc, get_doc, list_docs, update_doc
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/front_desk", tags=["front_desk"])

@router.get("/counsellor_profile")
async def get_counsellor_profile(user=Depends(get_current_user)):
    profile = get_doc("counsellor_profiles", user.get("uid"))
    if not profile:
        return {"uid": user.get("uid")}
    return profile

@router.patch("/counsellor_profile")
async def update_counsellor_profile(payload: dict, user=Depends(get_current_user)):
    uid = user.get("uid")
    existing = get_doc("counsellor_profiles", uid)
    if existing:
        update_doc("counsellor_profiles", uid, payload)
    else:
        payload["uid"] = uid
        create_doc("counsellor_profiles", payload, doc_id=uid)
    return {"ok": True}

@router.post("/enquiry/initial_call")
async def create_initial_call(enquiry_id: str, notes: str, user=Depends(get_current_user)):
    call_id = create_doc("enquiry_calls", {
        "enquiry_id": enquiry_id,
        "call_type": "initial",
        "notes": notes,
        "called_by": user.get("uid"),
        "called_at": datetime.utcnow().isoformat()
    })
    return {"id": call_id}

@router.post("/enquiry/followup_call")
async def create_followup_call(enquiry_id: str, notes: str, user=Depends(get_current_user)):
    call_id = create_doc("enquiry_calls", {
        "enquiry_id": enquiry_id,
        "call_type": "followup",
        "notes": notes,
        "called_by": user.get("uid"),
        "called_at": datetime.utcnow().isoformat()
    })
    return {"id": call_id}

@router.get("/enquiry/followup_due")
async def get_followup_due(user=Depends(get_current_user)):
    enquiries = list_docs("enquiries", limit=500, where=[("status", "==", "followup")])
    return enquiries

@router.get("/new_member_checklist")
async def get_new_member_checklist(user=Depends(get_current_user)):
    return list_docs("new_member_checklist", limit=500)

@router.post("/new_member_checklist")
async def create_new_member_checklist(payload: dict, user=Depends(get_current_user)):
    payload["created_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    checklist_id = create_doc("new_member_checklist", payload)
    return {"id": checklist_id}

@router.get("/bonus_calls")
async def get_bonus_calls(user=Depends(get_current_user)):
    return list_docs("bonus_calls", limit=500)

@router.post("/bonus_calls")
async def create_bonus_call(payload: dict, user=Depends(get_current_user)):
    payload["called_by"] = user.get("uid")
    payload["called_at"] = datetime.utcnow().isoformat()
    call_id = create_doc("bonus_calls", payload)
    return {"id": call_id}

@router.post("/whatsapp/birthday")
async def send_birthday_wish(member_id: str, user=Depends(get_current_user)):
    wish_id = create_doc("whatsapp_greetings", {
        "member_id": member_id,
        "type": "birthday",
        "sent_by": user.get("uid"),
        "sent_at": datetime.utcnow().isoformat()
    })
    return {"id": wish_id}

@router.post("/whatsapp/anniversary")
async def send_anniversary_wish(member_id: str, user=Depends(get_current_user)):
    wish_id = create_doc("whatsapp_greetings", {
        "member_id": member_id,
        "type": "anniversary",
        "sent_by": user.get("uid"),
        "sent_at": datetime.utcnow().isoformat()
    })
    return {"id": wish_id}

@router.post("/whatsapp/festival")
async def send_festival_wish(member_id: str, festival_name: str, user=Depends(get_current_user)):
    wish_id = create_doc("whatsapp_greetings", {
        "member_id": member_id,
        "type": "festival",
        "festival_name": festival_name,
        "sent_by": user.get("uid"),
        "sent_at": datetime.utcnow().isoformat()
    })
    return {"id": wish_id}

@router.get("/call_assignments")
async def get_call_assignments(user=Depends(get_current_user)):
    """Get call assignments for front desk staff"""
    return list_docs("call_assignments", limit=500)

@router.post("/call_assignments")
async def create_call_assignment(payload: dict, user=Depends(get_current_user)):
    """Assign follow-up call to front desk staff"""
    payload["assigned_by"] = user.get("uid")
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
    payload["followed_by"] = user.get("uid")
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
        "transferred_by": user.get("uid"),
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
        "called_by": user.get("uid"),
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
    payload["given_by"] = user.get("uid")
    payload["given_at"] = datetime.utcnow().isoformat()
    accessory_id = create_doc("membership_accessories", payload)
    return {"id": accessory_id}


# ============================================
# BUDDY REFERRAL EXTENSION (1 month)
# ============================================

@router.post("/buddy_referral_extension")
async def create_buddy_referral_extension(payload: dict, user=Depends(get_current_user)):
    """Record buddy referral 1-month extension reward"""
    payload["processed_by"] = user.get("uid")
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
