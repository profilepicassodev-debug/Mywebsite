from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException
from app.services.supabase import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.services.supabase_client import get_client
from app.deps import get_current_user
from app.utils.location_filter import get_location_filter

router = APIRouter(prefix="/trainer", tags=["trainer"])

@router.get("/profile")
async def get_trainer_profile(user=Depends(get_current_user)):
    profile = get_doc("trainer_profiles", user.get("uid"))
    if not profile:
        return {"uid": user.get("uid")}
    return profile

@router.patch("/profile")
async def update_trainer_profile(payload: dict, user=Depends(get_current_user)):
    uid = user.get("uid")
    existing = get_doc("trainer_profiles", uid)
    if existing:
        update_doc("trainer_profiles", uid, payload)
    else:
        payload["uid"] = uid
        create_doc("trainer_profiles", payload, doc_id=uid)
    return {"ok": True}

@router.get("/leave_applications")
async def get_leave_applications(status: str = None, user=Depends(get_current_user)):
    """Get leave applications. For Floor Supervisor/Operations Manager, returns all leaves filtered by status. For trainers, returns only their own leaves."""
    user_role = user.get("role", "").lower()
    user_id = user.get("userId") or user.get("id")
    
    # Floor Supervisor, Operations Manager, Admin, Superadmin can see all leaves
    if user_role in ["floor_supervisor", "operations", "admin", "superadmin", "super_admin"]:
        where = []
        if status:
            where.append(("status", "==", status))
        return list_docs("trainer_leave", limit=500, where=where if where else None)
    
    # Trainers can only see their own leaves
    where = [("trainer_id", "==", user_id)]
    if status:
        where.append(("status", "==", status))
    return list_docs("trainer_leave", limit=500, where=where)

@router.post("/leave_applications")
async def create_leave_application(payload: dict, user=Depends(get_current_user)):
    user_id = user.get("userId") or user.get("id")
    payload["trainer_id"] = user_id
    payload["status"] = "pending"
    payload["created_at"] = datetime.utcnow().isoformat()
    leave_id = create_doc("trainer_leave", payload)
    return {"id": leave_id}

@router.patch("/leave_applications/{leave_id}/approve")
async def approve_leave(leave_id: str, payload: dict, user=Depends(get_current_user)):
    """First level approval by Operations Manager (formerly Floor Supervisor)"""
    user_role = user.get("role")
    if user_role not in ["operations", "floor_supervisor", "admin", "superadmin", "super_admin"]:
        from fastapi import HTTPException
        raise HTTPException(status_code=403, detail="Only operations managers can approve leaves")
    
    leave = get_doc("trainer_leave", leave_id)
    if not leave:
        from fastapi import HTTPException
        raise HTTPException(status_code=404, detail="Leave application not found")
    
    user_id = user.get("userId") or user.get("id")
    
    # Check if rejecting
    if payload.get("approved") == False or payload.get("rejection_reason"):
        update_data = {
            "status": "rejected",
            "operations_manager_approved": False,
            "operations_manager_id": user_id,
            "operations_manager_approved_at": datetime.utcnow().isoformat(),
            "operations_manager_remarks": payload.get("remarks", "") or payload.get("rejection_reason", ""),
            "rejection_reason": payload.get("rejection_reason", "")
        }
        update_doc("trainer_leave", leave_id, update_data)
        return {"ok": True, "message": "Leave application rejected by Operations Manager"}
    
    # Approve leave - once approved by Operations Manager, it's final and visible to HRM/Accountant
    update_data = {
        "status": "approved",
        "operations_manager_approved": True,
        "operations_manager_id": user_id,
        "operations_manager_approved_at": datetime.utcnow().isoformat(),
        "operations_manager_remarks": payload.get("remarks", ""),
        "approved_by": user_id,
        "approved_at": datetime.utcnow().isoformat()
    }
    update_doc("trainer_leave", leave_id, update_data)
    return {"ok": True, "message": "Leave approved by Operations Manager. Now visible to HRM and Accountant."}


@router.patch("/leave_applications/{leave_id}/manager_approve")
async def manager_approve_leave(leave_id: str, payload: dict, user=Depends(get_current_user)):
    """Second level approval by PT Manager"""
    leave = get_doc("trainer_leave", leave_id)
    if not leave:
        from fastapi import HTTPException
        raise HTTPException(status_code=404, detail="Leave application not found")
    
    if leave.get("status") != "pending_manager_approval":
        from fastapi import HTTPException
        raise HTTPException(status_code=400, detail="Leave must be approved by Floor Supervisor first")
    
    approved = payload.get("approved", True)
    update_data = {
        "status": "approved" if approved else "rejected_by_manager",
        "manager_approved": approved,
        "manager_id": user.get("userId") or user.get("id"),
        "manager_approved_at": datetime.utcnow().isoformat(),
        "manager_remarks": payload.get("remarks", "")
    }
    update_doc("trainer_leave", leave_id, update_data)
    
    status_msg = "approved" if approved else "rejected"
    return {"ok": True, "message": f"Leave {status_msg} by Manager"}


@router.patch("/leave_applications/{leave_id}/reject")
async def reject_leave(leave_id: str, payload: dict, user=Depends(get_current_user)):
    """Reject leave application at any level"""
    leave = get_doc("trainer_leave", leave_id)
    if not leave:
        from fastapi import HTTPException
        raise HTTPException(status_code=404, detail="Leave application not found")
    
    user_id = user.get("userId") or user.get("id")
    update_data = {
        "status": "rejected",
        "rejected_by": user_id,
        "rejected_at": datetime.utcnow().isoformat(),
        "rejection_reason": payload.get("reason", "")
    }
    update_doc("trainer_leave", leave_id, update_data)
    return {"ok": True, "message": "Leave application rejected"}


@router.get("/leave_applications/pending_manager")
async def get_pending_manager_approval(user=Depends(get_current_user)):
    """Get leaves pending manager (2nd level) approval - for PT Manager"""
    leaves = list_docs("trainer_leave", limit=500, where=[
        ("status", "==", "pending_manager_approval")
    ])
    return leaves

@router.get("/pt_target")
async def get_pt_target(user=Depends(get_current_user)):
    targets = list_docs("pt_targets", limit=100, where=[("trainer_id", "==", user.get("uid"))])
    return targets

@router.get("/active_pt")
async def get_active_pt(user=Depends(get_current_user)):
    sessions = list_docs("pt_sessions", limit=500, where=[("trainer_id", "==", user.get("uid")), ("status", "==", "active")])
    return sessions

@router.get("/expiring_pt")
async def get_expiring_pt(user=Depends(get_current_user)):
    sessions = list_docs("pt_sessions", limit=500, where=[("trainer_id", "==", user.get("uid")), ("status", "==", "expiring")])
    return sessions


# ============================================
# PT NOTIFICATIONS
# ============================================

@router.get("/pt_notifications")
async def get_pt_notifications(user=Depends(get_current_user)):
    """Get PT notifications for trainer"""
    notifications = list_docs("pt_notifications", limit=100, where=[
        ("trainer_id", "==", user.get("uid")),
        ("read", "==", False)
    ])
    return notifications


@router.patch("/pt_notifications/{notification_id}/read")
async def mark_notification_read(notification_id: str, user=Depends(get_current_user)):
    """Mark PT notification as read"""
    update_doc("pt_notifications", notification_id, {"read": True})
    return {"ok": True}


# ============================================
# PT EXPIRY ALERTS
# ============================================

@router.get("/pt_expiry_alerts")
async def get_pt_expiry_alerts(user=Depends(get_current_user)):
    """Get PT sessions expiring soon for this trainer"""
    from datetime import timedelta
    
    sessions = list_docs("pt_sessions", limit=500, where=[
        ("trainer_id", "==", user.get("uid")),
        ("status", "==", "active")
    ])
    
    today = datetime.utcnow().date()
    alerts = []
    
    for session in sessions:
        end_date_str = session.get("end_date")
        if not end_date_str:
            continue
        
        try:
            if "T" in str(end_date_str):
                end_date = datetime.fromisoformat(str(end_date_str).replace("Z", "")).date()
            else:
                from datetime import date
                end_date = date.fromisoformat(str(end_date_str))
            
            days_until = (end_date - today).days
            
            if 0 <= days_until <= 7:  # Expiring within a week
                alerts.append({
                    **session,
                    "days_until_expiry": days_until,
                    "urgency": "high" if days_until <= 2 else "medium"
                })
        except:
            continue
    
    alerts.sort(key=lambda x: x.get("days_until_expiry", 999))
    return alerts


# ============================================
# PT SLOT MANAGEMENT
# ============================================

@router.get("/pt_slots")
async def get_trainer_pt_slots(user=Depends(get_current_user)):
    """Get trainer's PT slots"""
    slots = list_docs("pt_slots", limit=500, where=[("trainer_id", "==", user.get("uid"))])
    return slots


@router.post("/pt_slots")
async def create_pt_slot(payload: dict, user=Depends(get_current_user)):
    """Create PT slot"""
    payload["trainer_id"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    slot_id = create_doc("pt_slots", payload)
    return {"id": slot_id}


@router.patch("/pt_slots/{slot_id}")
async def update_pt_slot(slot_id: str, payload: dict, user=Depends(get_current_user)):
    """Update PT slot"""
    update_doc("pt_slots", slot_id, payload)
    return {"ok": True}


# ============================================
# EMPLOYMENT & TERMS
# ============================================

@router.get("/employment_details")
async def get_trainer_employment_details(user=Depends(get_current_user)):
    """Get trainer's employment details and terms"""
    uid = user.get("uid")
    staff = get_doc("staff", uid)
    terms = get_doc("employment_terms", uid)
    return {
        "staff": staff,
        "employment_terms": terms
    }


# ============================================
# RULES & REGULATIONS
# ============================================

@router.get("/rules_regulations")
async def get_trainer_rules(user=Depends(get_current_user)):
    """Get rules and regulations applicable to trainers"""
    rules = list_docs("rules_regulations", limit=500, where=[
        ("department", "in", ["fitness_floor", "all"])
    ])
    return rules


# ============================================
# PUBLIC PROFILE (Visible to all)
# ============================================

@router.get("/public_profile/{trainer_id}")
async def get_trainer_public_profile(trainer_id: str):
    """Get trainer's public profile (visible to members)"""
    profile = get_doc("trainer_profiles", trainer_id)
    staff = get_doc("staff", trainer_id)
    
    if not profile and not staff:
        from fastapi import HTTPException
        raise HTTPException(status_code=404, detail="Trainer not found")
    
    return {
        "id": trainer_id,
        "name": staff.get("name") if staff else profile.get("name"),
        "photo_url": profile.get("photo_url") if profile else None,
        "specializations": profile.get("specializations", []) if profile else [],
        "certifications": profile.get("certifications", []) if profile else [],
        "experience_years": profile.get("experience_years") if profile else None,
        "bio": profile.get("bio") if profile else None,
        "shift_timings": profile.get("shift_timings") if profile else None,
        "available_for_pt": profile.get("available_for_pt", True) if profile else True
    }


@router.get("/public_profiles")
async def get_all_trainer_public_profiles():
    """Get all trainers' public profiles"""
    profiles = list_docs("trainer_profiles", limit=500)
    staff_list = list_docs("staff", limit=500, where=[("role", "==", "trainer")])
    
    # Create a map of staff by ID
    staff_map = {s.get("id"): s for s in staff_list}
    
    public_profiles = []
    for profile in profiles:
        trainer_id = profile.get("uid")
        staff = staff_map.get(trainer_id, {})
        
        public_profiles.append({
            "id": trainer_id,
            "name": staff.get("name") or profile.get("name"),
            "photo_url": profile.get("photo_url"),
            "specializations": profile.get("specializations", []),
            "experience_years": profile.get("experience_years"),
            "available_for_pt": profile.get("available_for_pt", True)
        })
    
    return public_profiles


# ============================================
# PERSONAL TRAINING RECORD CARDS
# ============================================

@router.get("/personal_training_record_cards")
async def get_personal_training_record_cards(
    member_id: str = None,
    personal_trainer_id: str = None,
    search: str = None,
    user=Depends(get_current_user)
):
    """Get personal training record cards with visibility based on assignments and roles.
    
    Visibility rules:
    - Personal trainers: see cards for their assigned members
    - Trainers: see cards for members they're assigned to
    - Members: see their own cards
    - Nutritionists: see cards for their assigned members
    - Admins/Superadmins: see all cards in their location
    """
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    location_filter = get_location_filter(user)
    
    supabase = get_client()
    where = []
    
    # Build query based on role
    if user_role in ["superadmin", "super_admin", "admin"]:
        # Admins see all in their location
        if location_filter:
            where.append(("location_id", "eq", location_filter))
    elif user_role in ["pt_manager", "manager"]:
        # Managers see all in their location
        if location_filter:
            where.append(("location_id", "eq", location_filter))
    elif user_role == "personal_trainer" or user_role == "trainer":
        # Personal trainers and trainers see their own cards
        where.append(("personal_trainer_id", "eq", user_id))
        # Also check if they have assigned members
        assignments = supabase.table("personal_trainer_member_assignments").select("member_id").eq("personal_trainer_id", user_id).eq("is_active", True).execute()
        assigned_member_ids = [a["member_id"] for a in (assignments.data or [])]
        if assigned_member_ids:
            where.append(("member_id", "in", assigned_member_ids))
    elif user_role == "nutritionist":
        # Nutritionists see cards for their assigned members
        assignments = supabase.table("nutrition_member_assignments").select("member_id").eq("nutritionist_id", user_id).execute()
        assigned_member_ids = [a["member_id"] for a in (assignments.data or [])]
        if assigned_member_ids:
            where.append(("member_id", "in", assigned_member_ids))
        else:
            return []
    else:
        # Try to check if user is a member
        member_check = supabase.table("members").select("id").eq("id", user_id).execute()
        if member_check.data:
            # Members see only their own cards
            where.append(("member_id", "eq", user_id))
        else:
            raise HTTPException(status_code=403, detail="Access denied")
    
    # Apply filters
    if member_id:
        where.append(("member_id", "eq", member_id))
    if personal_trainer_id:
        where.append(("personal_trainer_id", "eq", personal_trainer_id))
    
    # Build query with joins for member and trainer info
    query = supabase.table("personal_training_record_cards").select(
        "*, members(id, first_name, last_name, member_id, profile_picture), "
        "users:personal_trainer_id(id, name, email)"
    ).order("created_at", desc=True)
    
    # Apply where conditions
    for condition in where:
        field, operator, value = condition
        if operator == "eq":
            query = query.eq(field, value)
        elif operator == "in":
            query = query.in_(field, value)
    
    # Search functionality
    if search:
        # Search in member names, trainer names, program
        member_results = supabase.table("members").select("id").or_(
            f"first_name.ilike.%{search}%,last_name.ilike.%{search}%,member_id.ilike.%{search}%"
        ).execute()
        member_ids = [m["id"] for m in (member_results.data or [])]
        
        trainer_results = supabase.table("users").select("id").or_(
            f"name.ilike.%{search}%,email.ilike.%{search}%"
        ).execute()
        trainer_ids = [t["id"] for t in (trainer_results.data or [])]
        
        # Filter by member or trainer IDs, or program
        search_conditions = []
        if member_ids:
            query = query.in_("member_id", member_ids)
        if trainer_ids:
            query = query.in_("personal_trainer_id", trainer_ids)
        # Note: Supabase doesn't easily support OR conditions with ilike, so we'll filter in Python if needed
    
    result = query.execute()
    cards = result.data or []
    
    # Additional filtering for search in program field (if needed)
    if search:
        filtered_cards = []
        for card in cards:
            if search.lower() in (card.get("program") or "").lower():
                filtered_cards.append(card)
            elif any(search.lower() in str(val).lower() for val in [card.get("member_name"), card.get("trainer_name")] if val):
                filtered_cards.append(card)
            elif card in cards:  # Already matched by member/trainer search
                filtered_cards.append(card)
        cards = list({card["id"]: card for card in filtered_cards}.values()) if filtered_cards else cards
    
    return cards


@router.get("/personal_training_record_cards/{card_id}")
async def get_personal_training_record_card(card_id: str, user=Depends(get_current_user)):
    """Get a specific personal training record card by ID with permission check"""
    card = get_doc("personal_training_record_cards", card_id)
    if not card:
        raise HTTPException(status_code=404, detail="Record card not found")
    
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    
    # Check permissions
    member_id = card.get("member_id")
    trainer_id = card.get("personal_trainer_id")
    
    if user_role in ["superadmin", "super_admin", "admin", "pt_manager", "manager"]:
        pass  # Admins can see all
    elif user_role in ["personal_trainer", "trainer"] and trainer_id == user_id:
        pass  # Trainer can see their own cards
    elif user_role == "nutritionist":
        # Check if nutritionist is assigned to this member
        supabase = get_client()
        assignment = supabase.table("nutrition_member_assignments").select("id").eq("nutritionist_id", user_id).eq("member_id", member_id).execute()
        if not assignment.data:
            raise HTTPException(status_code=403, detail="Access denied")
    elif member_id == user_id:
        pass  # Member can see their own card
    else:
        # Check if trainer is assigned to member
        supabase = get_client()
        assignment = supabase.table("personal_trainer_member_assignments").select("id").eq("personal_trainer_id", user_id).eq("member_id", member_id).eq("is_active", True).execute()
        if not assignment.data:
            raise HTTPException(status_code=403, detail="Access denied")
    
    return card


@router.post("/personal_training_record_cards")
async def create_personal_training_record_card(payload: dict, user=Depends(get_current_user)):
    """Create a personal training record card. Only personal trainers can create."""
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    
    # Only personal trainers and trainers can create
    if user_role not in ["personal_trainer", "trainer", "pt_manager", "admin", "superadmin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Only personal trainers can create record cards")
    
    member_id = payload.get("member_id")
    if not member_id:
        raise HTTPException(status_code=400, detail="member_id is required")
    
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    # Get member info
    member = supabase.table("members").select("id, first_name, last_name, member_id, location_id").eq("id", member_id).execute()
    if not member.data:
        raise HTTPException(status_code=404, detail="Member not found")
    
    member_data = member.data[0]
    
    # Verify location (unless superadmin)
    if location_filter and member_data.get("location_id") != location_filter and user_role != "superadmin":
        raise HTTPException(status_code=403, detail="Member not in your location")
    
    # Use provided trainer_id or default to current user
    trainer_id = payload.get("personal_trainer_id", user_id)
    
    # Verify trainer is assigned to member (unless admin)
    if user_role not in ["admin", "superadmin", "super_admin", "pt_manager"]:
        assignment = supabase.table("personal_trainer_member_assignments").select("id").eq("personal_trainer_id", trainer_id).eq("member_id", member_id).eq("is_active", True).execute()
        if not assignment.data:
            # Auto-create assignment if trainer creates a card
            supabase.table("personal_trainer_member_assignments").insert({
                "member_id": member_id,
                "personal_trainer_id": trainer_id,
                "location_id": member_data.get("location_id") or location_filter,
                "assigned_by": user_id,
                "is_active": True
            }).execute()
    
    # Prepare card data
    card_data = {
        "member_id": member_id,
        "personal_trainer_id": trainer_id,
        "member_name": payload.get("member_name") or f"{member_data.get('first_name')} {member_data.get('last_name')}".strip(),
        "member_no": payload.get("member_no") or member_data.get("member_id"),
        "trainer_name": payload.get("trainer_name", ""),
        "program": payload.get("program", ""),
        "start_date": payload.get("start_date"),
        "expiry_date": payload.get("expiry_date"),
        "sessions": payload.get("sessions", []),
        "location_id": member_data.get("location_id") or location_filter,
        "created_by": user_id,
        "updated_by": user_id,
        "created_at": datetime.utcnow().isoformat(),
        "updated_at": datetime.utcnow().isoformat()
    }
    
    card_id = create_doc("personal_training_record_cards", card_data)
    return {"id": card_id, "message": "Personal training record card created successfully"}


@router.patch("/personal_training_record_cards/{card_id}")
async def update_personal_training_record_card(card_id: str, payload: dict, user=Depends(get_current_user)):
    """Update a personal training record card. Only assigned trainer or admin can update."""
    card = get_doc("personal_training_record_cards", card_id)
    if not card:
        raise HTTPException(status_code=404, detail="Record card not found")
    
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    
    # Check permissions
    trainer_id = card.get("personal_trainer_id")
    
    if user_role not in ["superadmin", "super_admin", "admin", "pt_manager"]:
        if trainer_id != user_id:
            # Check if user is assigned to the member
            member_id = card.get("member_id")
            supabase = get_client()
            assignment = supabase.table("personal_trainer_member_assignments").select("id").eq("personal_trainer_id", user_id).eq("member_id", member_id).eq("is_active", True).execute()
            if not assignment.data:
                raise HTTPException(status_code=403, detail="Only assigned trainer can update this card")
    
    # Update card
    payload["updated_by"] = user_id
    payload["updated_at"] = datetime.utcnow().isoformat()
    update_doc("personal_training_record_cards", card_id, payload)
    return {"ok": True, "message": "Record card updated successfully"}


@router.delete("/personal_training_record_cards/{card_id}")
async def delete_personal_training_record_card(card_id: str, user=Depends(get_current_user)):
    """Delete a personal training record card. Only admins can delete."""
    user_role = user.get("role", "").lower()
    
    if user_role not in ["superadmin", "super_admin", "admin", "pt_manager"]:
        raise HTTPException(status_code=403, detail="Only admins can delete record cards")
    
    delete_doc("personal_training_record_cards", card_id)
    return {"ok": True, "message": "Record card deleted successfully"}


# ============================================
# PERSONAL TRAINER MEMBER ASSIGNMENTS
# ============================================

@router.get("/personal_trainer_assignments")
async def get_personal_trainer_assignments(
    member_id: str = None,
    personal_trainer_id: str = None,
    user=Depends(get_current_user)
):
    """Get personal trainer member assignments with visibility based on role"""
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    location_filter = get_location_filter(user)
    
    where = []
    
    # Apply role-based filtering
    if user_role in ["superadmin", "super_admin", "admin", "pt_manager", "manager"]:
        if location_filter:
            where.append(("location_id", "eq", location_filter))
    elif user_role in ["personal_trainer", "trainer"]:
        where.append(("personal_trainer_id", "eq", user_id))
    elif user_role == "nutritionist":
        # Nutritionists can see assignments for their assigned members
        supabase = get_client()
        assignments = supabase.table("nutrition_member_assignments").select("member_id").eq("nutritionist_id", user_id).execute()
        assigned_member_ids = [a["member_id"] for a in (assignments.data or [])]
        if assigned_member_ids:
            where.append(("member_id", "in", assigned_member_ids))
        else:
            return []
    
    # Apply filters
    if member_id:
        where.append(("member_id", "eq", member_id))
    if personal_trainer_id:
        where.append(("personal_trainer_id", "eq", personal_trainer_id))
    
    # Only show active assignments by default
    where.append(("is_active", "eq", True))
    
    assignments = list_docs("personal_trainer_member_assignments", limit=500, where=where if where else None)
    
    # Enrich with member and trainer info
    supabase = get_client()
    enriched = []
    for assignment in assignments:
        member_id = assignment.get("member_id")
        trainer_id = assignment.get("personal_trainer_id")
        
        member = supabase.table("members").select("id, first_name, last_name, member_id").eq("id", member_id).execute()
        trainer = supabase.table("users").select("id, name, email").eq("id", trainer_id).execute()
        
        enriched.append({
            **assignment,
            "member": member.data[0] if member.data else None,
            "trainer": trainer.data[0] if trainer.data else None
        })
    
    return enriched


@router.post("/personal_trainer_assignments")
async def assign_member_to_personal_trainer(payload: dict, user=Depends(get_current_user)):
    """Assign a member to a personal trainer"""
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    location_filter = get_location_filter(user)
    
    # Only admins, PT managers, or trainers can assign
    if user_role not in ["superadmin", "super_admin", "admin", "pt_manager", "personal_trainer", "trainer"]:
        raise HTTPException(status_code=403, detail="Access denied")
    
    member_id = payload.get("member_id")
    trainer_id = payload.get("personal_trainer_id")
    
    if not member_id or not trainer_id:
        raise HTTPException(status_code=400, detail="member_id and personal_trainer_id are required")
    
    supabase = get_client()
    
    # Get member's location
    member = supabase.table("members").select("location_id").eq("id", member_id).execute()
    if not member.data:
        raise HTTPException(status_code=404, detail="Member not found")
    
    member_location = member.data[0].get("location_id") or location_filter
    
    # Deactivate existing assignments for this member
    supabase.table("personal_trainer_member_assignments").update({
        "is_active": False,
        "unassigned_at": datetime.utcnow().isoformat(),
        "unassigned_by": user_id
    }).eq("member_id", member_id).eq("is_active", True).execute()
    
    # Create new assignment
    assignment_data = {
        "member_id": member_id,
        "personal_trainer_id": trainer_id,
        "location_id": member_location,
        "assigned_by": user_id,
        "assigned_at": datetime.utcnow().isoformat(),
        "is_active": True
    }
    
    assignment_id = create_doc("personal_trainer_member_assignments", assignment_data)
    return {"id": assignment_id, "message": "Member assigned to personal trainer successfully"}


@router.patch("/personal_trainer_assignments/{assignment_id}")
async def update_personal_trainer_assignment(assignment_id: str, payload: dict, user=Depends(get_current_user)):
    """Update or deactivate a personal trainer assignment"""
    assignment = get_doc("personal_trainer_member_assignments", assignment_id)
    if not assignment:
        raise HTTPException(status_code=404, detail="Assignment not found")
    
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    
    # If deactivating
    if payload.get("is_active") == False:
        payload["unassigned_at"] = datetime.utcnow().isoformat()
        payload["unassigned_by"] = user_id
    
    update_doc("personal_trainer_member_assignments", assignment_id, payload)
    return {"ok": True, "message": "Assignment updated successfully"}


# ============================================
# FITNESS SCHEDULES (Workout Routines)
# ============================================

@router.get("/fitness_schedules")
async def get_fitness_schedules(
    member_id: str = None,
    trainer_id: str = None,
    status: str = None,
    limit: int = 100,
    user=Depends(get_current_user)
):
    """Get fitness schedules. Trainers can only see schedules for their assigned members."""
    supabase = get_client()
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    location_filter = get_location_filter(user)
    
    query = supabase.table("fitness_schedules").select(
        "*, members(first_name, last_name, member_id, email, phone)"
    ).order("created_at", desc=True).limit(limit)
    
    # For members, only show their own schedules
    if user_role == "member":
        # Try to find member record matching user
        # First check if member_id is passed explicitly
        if member_id:
            # Verify this member_id belongs to the logged-in member
            member_check = supabase.table("members").select("id, email").eq("id", member_id).execute()
            if member_check.data:
                member_email = member_check.data[0].get("email")
                user_email = user.get("email")
                # If emails match or member_id matches user_id, allow access
                if member_email == user_email or member_id == user_id:
                    query = query.eq("member_id", member_id)
                else:
                    raise HTTPException(status_code=403, detail="Not authorized to view this schedule")
            else:
                raise HTTPException(status_code=404, detail="Member not found")
        else:
            # Try to find member by email or user_id
            member_result = supabase.table("members").select("id").or_(f"email.eq.{user.get('email')},id.eq.{user_id}").limit(1).execute()
            if member_result.data and len(member_result.data) > 0:
                member_record_id = member_result.data[0]["id"]
                query = query.eq("member_id", member_record_id)
            else:
                return []  # No member record found
    # For trainers, only show schedules for their assigned members
    elif user_role == "trainer":
        # Get assigned members
        assignments = supabase.table("personal_trainer_member_assignments").select("member_id").eq("personal_trainer_id", user_id).eq("is_active", True).execute()
        assigned_member_ids = [a["member_id"] for a in (assignments.data or [])]
        
        if not assigned_member_ids:
            return []  # No assigned members, return empty
        
        # Also include schedules created by this trainer
        query = query.in_("member_id", assigned_member_ids).or_(f"trainer_id.eq.{user_id},member_id.in.({','.join(assigned_member_ids)})")
    elif user_role in ["pt_manager", "admin", "superadmin", "super_admin"]:
        # PT Managers and admins can see all schedules
        if trainer_id:
            query = query.eq("trainer_id", trainer_id)
    else:
        # Other roles see only their own created schedules
        query = query.eq("created_by", user_id)
    
    if member_id and user_role != "member":  # Already handled for members above
        query = query.eq("member_id", member_id)
    if status:
        query = query.eq("status", status)
    if location_filter:
        query = query.eq("location_id", location_filter)
    
    result = query.execute()
    return result.data if result.data else []


@router.post("/fitness_schedules")
async def create_fitness_schedule(payload: dict, user=Depends(get_current_user)):
    """Create a fitness schedule. Only PT Managers and Trainers can create."""
    supabase = get_client()
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    location_id = user.get("location_id")
    
    # Only PT Managers and Trainers can create schedules
    if user_role not in ["pt_manager", "trainer", "admin", "superadmin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Only PT Managers and Trainers can create fitness schedules")
    
    member_id = payload.get("member_id")
    if not member_id:
        raise HTTPException(status_code=400, detail="member_id is required")
    
    # For trainers, verify they have access to this member
    if user_role == "trainer":
        assignment = supabase.table("personal_trainer_member_assignments").select("id").eq("personal_trainer_id", user_id).eq("member_id", member_id).eq("is_active", True).execute()
        if not assignment.data:
            # Auto-create assignment if trainer creates a schedule
            member_result = supabase.table("members").select("location_id").eq("id", member_id).execute()
            if member_result.data:
                member_location = member_result.data[0].get("location_id") or location_id
                supabase.table("personal_trainer_member_assignments").insert({
                    "member_id": member_id,
                    "personal_trainer_id": user_id,
                    "location_id": member_location,
                    "assigned_by": user_id,
                    "is_active": True
                }).execute()
    
    # Get member info
    member_result = supabase.table("members").select("first_name, last_name, member_id, location_id").eq("id", member_id).execute()
    if not member_result.data:
        raise HTTPException(status_code=404, detail="Member not found")
    
    member_data = member_result.data[0]
    member_location = member_data.get("location_id") or location_id
    
    # Verify location (unless superadmin)
    if location_id and member_location != location_id and user_role not in ["admin", "superadmin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Member not in your location")
    
    schedule_data = {
        "member_id": member_id,
        "trainer_id": user_id,
        "membership_no": payload.get("membership_no") or member_data.get("member_id"),
        "member_name": payload.get("member_name") or f"{member_data.get('first_name', '')} {member_data.get('last_name', '')}".strip(),
        "age": payload.get("age", ""),
        "weight": payload.get("weight", ""),
        "height": payload.get("height", ""),
        "facility": payload.get("facility", ""),
        "start_date": payload.get("start_date"),
        "end_date": payload.get("end_date"),
        "warmup": payload.get("warmup", ""),
        "section1": payload.get("section1", []),
        "section2": payload.get("section2", []),
        "section3": payload.get("section3", []),
        "section4": payload.get("section4", []),
        "cardio": payload.get("cardio", {}),
        "special_instructions": payload.get("special_instructions", {}),
        "cool_down": payload.get("cool_down", ""),
        # Paper template footer fields
        "gym_history": payload.get("gym_history"),
        "sports": payload.get("sports"),
        "eatout": payload.get("eatout"),
        "walks": payload.get("walks"),
        "lifestyle": payload.get("lifestyle"),
        "travel": payload.get("travel"),
        "target": payload.get("target"),
        "health_problems": payload.get("health_problems"),
        "precautions": payload.get("precautions"),
        "suggested_exercise": payload.get("suggested_exercise"),
        "next_bc_date": payload.get("next_bc_date"),
        "instructor_sign": payload.get("instructor_sign"),
        "member_sign": payload.get("member_sign"),
        "floor_manager_sign": payload.get("floor_manager_sign"),
        "status": payload.get("status", "active"),
        "location_id": member_location,
        "created_by": user_id,
        "updated_by": user_id,
        "created_at": datetime.utcnow().isoformat(),
        "updated_at": datetime.utcnow().isoformat()
    }
    
    result = supabase.table("fitness_schedules").insert(schedule_data).execute()
    if result.data:
        return {"id": result.data[0]["id"], "message": "Fitness schedule created successfully"}
    raise HTTPException(status_code=400, detail="Failed to create fitness schedule")


@router.get("/fitness_schedules/{schedule_id}")
async def get_fitness_schedule(schedule_id: str, user=Depends(get_current_user)):
    """Get a specific fitness schedule"""
    supabase = get_client()
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    
    result = supabase.table("fitness_schedules").select(
        "*, members(first_name, last_name, member_id, email, phone)"
    ).eq("id", schedule_id).execute()
    
    if not result.data:
        raise HTTPException(status_code=404, detail="Fitness schedule not found")
    
    schedule = result.data[0]
    
    # Check permissions
    if user_role == "member":
        # Members can only see their own schedules
        # Find member record for this user
        member_result = supabase.table("members").select("id, email").or_(f"email.eq.{user.get('email')},id.eq.{user_id}").limit(1).execute()
        if member_result.data and len(member_result.data) > 0:
            member_record_id = member_result.data[0]["id"]
            if schedule["member_id"] != member_record_id:
                raise HTTPException(status_code=403, detail="Not authorized to view this schedule")
        else:
            raise HTTPException(status_code=403, detail="Member record not found")
    elif user_role == "trainer":
        # Trainers can only see schedules for their assigned members or their own created schedules
        assignment = supabase.table("personal_trainer_member_assignments").select("id").eq("personal_trainer_id", user_id).eq("member_id", schedule["member_id"]).eq("is_active", True).execute()
        if not assignment.data and schedule["trainer_id"] != user_id and schedule["created_by"] != user_id:
            raise HTTPException(status_code=403, detail="Not authorized to view this schedule")
    
    return schedule


@router.patch("/fitness_schedules/{schedule_id}")
async def update_fitness_schedule(schedule_id: str, payload: dict, user=Depends(get_current_user)):
    """Update a fitness schedule. Only the creator or assigned trainer can update."""
    supabase = get_client()
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    
    # Get existing schedule
    result = supabase.table("fitness_schedules").select("*").eq("id", schedule_id).execute()
    if not result.data:
        raise HTTPException(status_code=404, detail="Fitness schedule not found")
    
    schedule = result.data[0]
    
    # Check permissions
    if user_role == "trainer":
        # Trainers can only update their own created schedules or schedules for assigned members
        assignment = supabase.table("personal_trainer_member_assignments").select("id").eq("personal_trainer_id", user_id).eq("member_id", schedule["member_id"]).eq("is_active", True).execute()
        if not assignment.data and schedule["trainer_id"] != user_id and schedule["created_by"] != user_id:
            raise HTTPException(status_code=403, detail="Not authorized to update this schedule")
    elif user_role not in ["pt_manager", "admin", "superadmin", "super_admin"]:
        # Only creator can update
        if schedule["created_by"] != user_id:
            raise HTTPException(status_code=403, detail="Not authorized to update this schedule")
    
    allowed_update_fields = {
        "membership_no", "member_name", "age", "weight", "height", "facility",
        "start_date", "end_date", "warmup",
        "section1", "section2", "section3", "section4",
        "cardio", "special_instructions", "cool_down",
        "status",
        # Paper template footer fields
        "gym_history", "sports", "eatout", "walks", "lifestyle", "travel", "target",
        "health_problems", "precautions", "suggested_exercise", "next_bc_date",
        "instructor_sign", "member_sign", "floor_manager_sign",
    }

    # Update schedule (whitelist to avoid unknown-column errors)
    update_data = {k: v for k, v in payload.items() if k in allowed_update_fields}
    update_data["updated_by"] = user_id
    update_data["updated_at"] = datetime.utcnow().isoformat()
    
    result = supabase.table("fitness_schedules").update(update_data).eq("id", schedule_id).execute()
    if result.data:
        return {"id": schedule_id, "message": "Fitness schedule updated successfully"}
    raise HTTPException(status_code=400, detail="Failed to update fitness schedule")


@router.delete("/fitness_schedules/{schedule_id}")
async def delete_fitness_schedule(schedule_id: str, user=Depends(get_current_user)):
    """Delete a fitness schedule. Only PT Managers and admins can delete."""
    supabase = get_client()
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    
    # Get existing schedule
    result = supabase.table("fitness_schedules").select("*").eq("id", schedule_id).execute()
    if not result.data:
        raise HTTPException(status_code=404, detail="Fitness schedule not found")
    
    schedule = result.data[0]
    
    # Check permissions - only PT Managers and admins can delete
    if user_role not in ["pt_manager", "admin", "superadmin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Not authorized to delete fitness schedules")
    
    result = supabase.table("fitness_schedules").delete().eq("id", schedule_id).execute()
    return {"ok": True, "message": "Fitness schedule deleted successfully"}


# ============================================
# PROGRESS CARDS
# ============================================

@router.get("/progress_cards")
async def get_progress_cards(
    member_id: str = None,
    trainer_id: str = None,
    limit: int = 100,
    user=Depends(get_current_user)
):
    """
    Get progress cards.
    - Trainers see cards for their assigned members.
    - PT Managers/Admins see all cards (or filtered by member/trainer).
    - Members see only their own cards.
    - Nutritionists see cards for their assigned members.
    """
    supabase = get_client()
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    location_filter = get_location_filter(user)
    
    query = supabase.table("progress_cards").select(
        "*, members(first_name, last_name, member_id, email, phone), users!trainer_id(name)"
    ).order("date", desc=True).limit(limit)
    
    # For trainers, only show cards for their assigned members or their own created cards
    if user_role == "trainer":
        # Get assigned members
        assignments_response = supabase.table("personal_trainer_member_assignments")\
            .select("member_id")\
            .eq("personal_trainer_id", user_id)\
            .eq("is_active", True)\
            .execute()
        assigned_member_ids = [a["member_id"] for a in (assignments_response.data or [])]
        
        if assigned_member_ids:
            # Include cards for assigned members OR cards created by this trainer
            query = query.or_(f"member_id.in.({','.join(assigned_member_ids)}),trainer_id.eq.{user_id}")
        else:
            # No assigned members, only show cards created by this trainer
            query = query.eq("trainer_id", user_id)
    elif user_role == "member":
        # Members can only see their own cards
        # Find member record for this user
        member_result = supabase.table("members").select("id, email").or_(f"email.eq.{user.get('email')},id.eq.{user_id}").limit(1).execute()
        if member_result.data and len(member_result.data) > 0:
            member_record_id = member_result.data[0]["id"]
            query = query.eq("member_id", member_record_id)
        else:
            return []  # No member record found
    elif user_role == "nutritionist":
        # Nutritionists can see cards for members they are assigned to
        assignments_response = supabase.table("nutrition_member_assignments")\
            .select("member_id")\
            .eq("nutritionist_id", user_id)\
            .execute()
        assigned_member_ids = [a["member_id"] for a in (assignments_response.data or [])]
        if not assigned_member_ids:
            return []  # No assigned members, no cards to show
        query = query.in_("member_id", assigned_member_ids)
    
    if member_id:
        query = query.eq("member_id", member_id)
    if trainer_id:
        query = query.eq("trainer_id", trainer_id)
    if location_filter:
        query = query.eq("location_id", location_filter)
    
    result = query.execute()
    return result.data if result.data else []


@router.post("/progress_cards")
async def create_progress_card(payload: dict, user=Depends(get_current_user)):
    """Create a progress card. Only PT Managers, Trainers, and Admins can create."""
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    location_id = user.get("location_id")
    
    if user_role not in ["pt_manager", "trainer", "admin", "superadmin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Only PT Managers and Trainers can create progress cards")
    
    member_id = payload.get("member_id")
    if not member_id:
        raise HTTPException(status_code=400, detail="member_id is required")
    
    if not payload.get("date"):
        raise HTTPException(status_code=400, detail="date is required")
    
    supabase = get_client()
    
    # Get member info to verify location
    member_response = supabase.table("members").select("id, first_name, last_name, member_id, location_id").eq("id", member_id).execute()
    if not member_response.data:
        raise HTTPException(status_code=404, detail="Member not found")
    member_data = member_response.data[0]
    
    if location_id and member_data.get("location_id") != location_id and user_role not in ["admin", "superadmin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Member not in your location")
    
    # Auto-assign trainer if not already assigned and user is a trainer
    if user_role == "trainer":
        assignment_response = supabase.table("personal_trainer_member_assignments")\
            .select("id")\
            .eq("personal_trainer_id", user_id)\
            .eq("member_id", member_id)\
            .eq("is_active", True)\
            .execute()
        if not assignment_response.data:
            # Create assignment
            supabase.table("personal_trainer_member_assignments").insert({
                "member_id": member_id,
                "personal_trainer_id": user_id,
                "location_id": member_data.get("location_id") or location_id,
                "assigned_by": user_id,
                "is_active": True
            }).execute()
    
    # Auto-calculate BMI if weight and height are provided
    weight = payload.get("weight")
    height = payload.get("height")
    if weight and height:
        try:
            weight_float = float(weight)
            height_float = float(height)
            if height_float > 0:
                height_in_meters = height_float / 100
                bmi = round(weight_float / (height_in_meters * height_in_meters), 2)
                payload["bmi"] = bmi
        except (ValueError, TypeError):
            pass  # Skip calculation if values are invalid
    
    # Auto-calculate WHR if waist and hips are provided
    waist = payload.get("waist")
    hips = payload.get("hips")
    if waist and hips:
        try:
            waist_float = float(waist)
            hips_float = float(hips)
            if hips_float > 0:
                whr = round(waist_float / hips_float, 2)
                payload["whr"] = whr
        except (ValueError, TypeError):
            pass  # Skip calculation if values are invalid
    
    # Whitelist columns to avoid Supabase errors on unknown keys
    allowed_fields = {
        # identity / header
        "reg_no", "program", "duration", "pin",
        # health notes
        "bp_pulse", "sugar", "cardiac_history", "thyroid_function",
        "alimentary_tract_ailments", "gynecological_problems",
        "joint_problems", "joint_problems_other",
        "surgeries", "due_to_injury", "due_to_injury_when",
        "major_illness", "major_illness_when",
        "medical", "medical_when", "surgical", "surgical_when",
        "medication", "past", "present", "follow_up",
        # footer-like fields (optional)
        "gym_history", "sports", "eatout", "walks", "lifestyle", "travel", "target",
        "precautions", "suggested_exercise", "next_bc_date",
        "trainer_sign", "member_sign", "floor_manager_sign",
        # measurements
        "weight", "height", "neck", "shoulder", "chest", "arm", "forearm",
        "waist", "hips", "thigh", "calf",
        "bmi", "whr", "muscle_control", "fat_control", "bmr", "fitness_score",
        "notes",
    }

    card_data = {
        "member_id": member_id,
        "trainer_id": user_id,
        "date": payload.get("date"),
        "location_id": member_data.get("location_id") or location_id,
        "created_by": user_id,
        "updated_by": user_id,
        "created_at": datetime.utcnow().isoformat(),
        "updated_at": datetime.utcnow().isoformat()
    }

    # Copy allowed fields from payload into card_data
    for k, v in payload.items():
        if k in allowed_fields:
            card_data[k] = v
    
    result = create_doc("progress_cards", card_data)
    return {"id": result, "message": "Progress card created successfully"}


@router.get("/progress_cards/{card_id}")
async def get_progress_card(card_id: str, user=Depends(get_current_user)):
    """Get a single progress card by ID with role-based access."""
    supabase = get_client()
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    location_filter = get_location_filter(user)
    
    card = get_doc("progress_cards", card_id)
    if not card:
        raise HTTPException(status_code=404, detail="Progress card not found")
    
    # Check location access
    if location_filter and card.get("location_id") != location_filter and user_role not in ["admin", "superadmin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Not authorized to view this progress card (location mismatch)")
    
    # Check role-based access
    if user_role == "member":
        # Member can only view their own card
        member_result = supabase.table("members").select("id, email").or_(f"email.eq.{user.get('email')},id.eq.{user_id}").limit(1).execute()
        if member_result.data and len(member_result.data) > 0:
            member_record_id = member_result.data[0]["id"]
            if card.get("member_id") != member_record_id:
                raise HTTPException(status_code=403, detail="You can only view your own progress cards")
        else:
            raise HTTPException(status_code=403, detail="Member record not found")
    elif user_role == "trainer":
        # Trainer must be assigned to the member or be the creator
        if card.get("trainer_id") != user_id:
            member_id = card.get("member_id")
            assignment_response = supabase.table("personal_trainer_member_assignments")\
                .select("id")\
                .eq("personal_trainer_id", user_id)\
                .eq("member_id", member_id)\
                .eq("is_active", True)\
                .execute()
            if not assignment_response.data:
                raise HTTPException(status_code=403, detail="Only assigned trainers can view this progress card")
    elif user_role == "nutritionist":
        # Nutritionist must be assigned to the member
        member_id = card.get("member_id")
        assignment_response = supabase.table("nutrition_member_assignments")\
            .select("id")\
            .eq("nutritionist_id", user_id)\
            .eq("member_id", member_id)\
            .execute()
        if not assignment_response.data:
            raise HTTPException(status_code=403, detail="Only assigned nutritionists can view this progress card")
    
    return card


@router.patch("/progress_cards/{card_id}")
async def update_progress_card(card_id: str, payload: dict, user=Depends(get_current_user)):
    """Update a progress card. Only PT Managers, Trainers, and Admins can update."""
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    location_filter = get_location_filter(user)
    
    if user_role not in ["pt_manager", "trainer", "admin", "superadmin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Only PT Managers and Trainers can update progress cards")
    
    existing_card = get_doc("progress_cards", card_id)
    if not existing_card:
        raise HTTPException(status_code=404, detail="Progress card not found")
    
    if location_filter and existing_card.get("location_id") != location_filter and user_role not in ["admin", "superadmin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Not authorized to update this progress card (location mismatch)")
    
    # If user is a trainer, ensure they are the creator or assigned to the member
    if user_role == "trainer":
        if existing_card.get("created_by") != user_id and existing_card.get("trainer_id") != user_id:
            supabase = get_client()
            member_id = existing_card.get("member_id")
            assignment_response = supabase.table("personal_trainer_member_assignments")\
                .select("id")\
                .eq("personal_trainer_id", user_id)\
                .eq("member_id", member_id)\
                .eq("is_active", True)\
                .execute()
            if not assignment_response.data:
                raise HTTPException(status_code=403, detail="Only the creator or assigned trainer can update this progress card")
    
    # Auto-recalculate BMI if weight or height changed
    weight = payload.get("weight") or existing_card.get("weight")
    height = payload.get("height") or existing_card.get("height")
    if weight and height:
        try:
            weight_float = float(weight)
            height_float = float(height)
            if height_float > 0:
                height_in_meters = height_float / 100
                bmi = round(weight_float / (height_in_meters * height_in_meters), 2)
                payload["bmi"] = bmi
        except (ValueError, TypeError):
            pass
    
    # Auto-recalculate WHR if waist or hips changed
    waist = payload.get("waist") or existing_card.get("waist")
    hips = payload.get("hips") or existing_card.get("hips")
    if waist and hips:
        try:
            waist_float = float(waist)
            hips_float = float(hips)
            if hips_float > 0:
                whr = round(waist_float / hips_float, 2)
                payload["whr"] = whr
        except (ValueError, TypeError):
            pass
    
    allowed_update_fields = {
        # header
        "date", "reg_no", "program", "duration", "pin",
        # health notes
        "bp_pulse", "sugar", "cardiac_history", "thyroid_function",
        "alimentary_tract_ailments", "gynecological_problems",
        "joint_problems", "joint_problems_other",
        "surgeries", "due_to_injury", "due_to_injury_when",
        "major_illness", "major_illness_when",
        "medical", "medical_when", "surgical", "surgical_when",
        "medication", "past", "present", "follow_up",
        # footer-like fields
        "gym_history", "sports", "eatout", "walks", "lifestyle", "travel", "target",
        "precautions", "suggested_exercise", "next_bc_date",
        "trainer_sign", "member_sign", "floor_manager_sign",
        # measurements
        "weight", "height", "neck", "shoulder", "chest", "arm", "forearm",
        "waist", "hips", "thigh", "calf",
        "bmi", "whr", "muscle_control", "fat_control", "bmr", "fitness_score",
        "notes",
    }

    update_payload = {k: v for k, v in payload.items() if k in allowed_update_fields}
    update_payload["updated_by"] = user_id
    update_payload["updated_at"] = datetime.utcnow().isoformat()

    update_doc("progress_cards", card_id, update_payload)
    return {"ok": True, "message": "Progress card updated successfully"}


@router.delete("/progress_cards/{card_id}")
async def delete_progress_card(card_id: str, user=Depends(get_current_user)):
    """Delete a progress card. Only PT Managers and Admins can delete."""
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    user_role = user.get("role", "").lower()
    location_filter = get_location_filter(user)
    
    if user_role not in ["pt_manager", "admin", "superadmin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Only PT Managers and Admins can delete progress cards")
    
    existing_card = get_doc("progress_cards", card_id)
    if not existing_card:
        raise HTTPException(status_code=404, detail="Progress card not found")
    
    if location_filter and existing_card.get("location_id") != location_filter and user_role not in ["admin", "superadmin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Not authorized to delete this progress card (location mismatch)")
    
    delete_doc("progress_cards", card_id)
    return {"ok": True, "message": "Progress card deleted successfully"}
