from datetime import datetime
from fastapi import APIRouter, Depends
from app.services.supabase import create_doc, get_doc, list_docs, update_doc
from app.deps import get_current_user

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
