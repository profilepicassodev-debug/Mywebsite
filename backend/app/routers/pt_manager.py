from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException
from app.services.supabase import create_doc, get_doc, list_docs, update_doc
from app.deps import get_current_user
from app.utils.location_filter import get_location_filter

router = APIRouter(prefix="/pt_manager", tags=["pt_manager"])

@router.get("/profile")
async def get_pt_manager_profile(user=Depends(get_current_user)):
    """Get PT Manager profile"""
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    profile = get_doc("pt_manager_profiles", user_id)
    if not profile:
        return {"uid": user_id}
    return profile

@router.patch("/profile")
async def update_pt_manager_profile(payload: dict, user=Depends(get_current_user)):
    """Update PT Manager profile"""
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    existing = get_doc("pt_manager_profiles", user_id)
    if existing:
        update_doc("pt_manager_profiles", user_id, payload)
    else:
        payload["uid"] = user_id
        create_doc("pt_manager_profiles", payload, doc_id=user_id)
    return {"ok": True}

@router.get("/massage_therapists")
async def get_massage_therapists(user=Depends(get_current_user)):
    return list_docs("massage_therapists", limit=500)

@router.post("/massage_therapists")
async def create_massage_therapist(payload: dict, user=Depends(get_current_user)):
    payload["created_at"] = datetime.utcnow().isoformat()
    therapist_id = create_doc("massage_therapists", payload)
    return {"id": therapist_id}

@router.get("/appointment_slots")
async def get_appointment_slots(
    date_filter: str = None, 
    therapist_id: str = None,
    location_id: str = None,
    user=Depends(get_current_user)
):
    """Get appointment slots with optional filters"""
    from app.deps import get_location_filter
    location_filter = get_location_filter(user)
    
    where = []
    if date_filter:
        where.append(("date", "==", date_filter))
    if therapist_id:
        where.append(("therapist_id", "==", therapist_id))
    # Use provided location_id or user's location
    final_location = location_id or location_filter
    if final_location:
        where.append(("location_id", "==", final_location))
    
    where = where if where else None
    return list_docs("appointment_slots", limit=500, where=where)

@router.post("/appointment_slots")
async def create_appointment_slot(payload: dict, user=Depends(get_current_user)):
    """Create appointment slot. Sets location_id from user context if not provided."""
    from app.deps import get_location_filter
    from datetime import datetime
    
    location_filter = get_location_filter(user)
    if not payload.get("location_id") and location_filter:
        payload["location_id"] = location_filter
    
    if not payload.get("created_at"):
        payload["created_at"] = datetime.utcnow().isoformat()
    
    slot_id = create_doc("appointment_slots", payload)
    return {"id": slot_id}

@router.patch("/appointment_slots/{slot_id}")
async def update_appointment_slot(slot_id: str, payload: dict, user=Depends(get_current_user)):
    """Update appointment slot"""
    from app.services.supabase import update_doc
    update_doc("appointment_slots", slot_id, payload)
    return {"ok": True}

@router.post("/massage_notification")
async def send_massage_notification(payload: dict, user=Depends(get_current_user)):
    notification_id = create_doc("massage_notifications", {
        **payload,
        "sent_by": user.get("uid"),
        "sent_at": datetime.utcnow().isoformat()
    })
    return {"id": notification_id}

@router.get("/massage_feedback")
async def get_massage_feedback(user=Depends(get_current_user)):
    return list_docs("massage_feedback", limit=500)

@router.post("/massage_feedback")
async def create_massage_feedback(payload: dict, user=Depends(get_current_user)):
    payload["created_at"] = datetime.utcnow().isoformat()
    feedback_id = create_doc("massage_feedback", payload)
    return {"id": feedback_id}

@router.get("/stock_checklist")
async def get_stock_checklist(user=Depends(get_current_user)):
    return list_docs("massage_stock_checklist", limit=500)

@router.get("/stock_requisition")
async def get_stock_requisition(user=Depends(get_current_user)):
    return list_docs("massage_stock_requisition", limit=500)

@router.post("/stock_requisition")
async def create_stock_requisition(payload: dict, user=Depends(get_current_user)):
    payload["requested_by"] = user.get("uid")
    payload["requested_at"] = datetime.utcnow().isoformat()
    requisition_id = create_doc("massage_stock_requisition", payload)
    return {"id": requisition_id}

@router.get("/pt_trials")
async def get_pt_trials(status: str = None, user=Depends(get_current_user)):
    """Get PT trial sessions"""
    where = [("status", "==", status)] if status else None
    return list_docs("pt_trials", limit=500, where=where)

@router.post("/pt_trials")
async def create_pt_trial(payload: dict, user=Depends(get_current_user)):
    """Create PT trial session"""
    payload["created_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    payload["status"] = payload.get("status", "pending")
    trial_id = create_doc("pt_trials", payload)
    return {"id": trial_id}

@router.post("/pt_trials/{trial_id}/continue")
async def continue_pt_trial(trial_id: str, user=Depends(get_current_user)):
    """Convert PT trial to full PT session"""
    trial = get_doc("pt_trials", trial_id)
    if not trial:
        from fastapi import HTTPException
        raise HTTPException(status_code=404, detail="Trial not found")
    
    # Update trial status
    update_doc("pt_trials", trial_id, {
        "status": "converted",
        "converted_at": datetime.utcnow().isoformat(),
        "converted_by": user.get("uid")
    })
    
    # Create full PT session from trial
    pt_session = {
        "member_id": trial.get("member_id"),
        "trainer_id": trial.get("trainer_id"),
        "session_date": trial.get("trial_date"),
        "status": "active",
        "created_from_trial": trial_id,
        "created_at": datetime.utcnow().isoformat()
    }
    session_id = create_doc("pt_sessions", pt_session)
    
    return {"ok": True, "pt_session_id": session_id}

@router.get("/pt_targets")
async def get_pt_targets(trainer_id: str = None, user=Depends(get_current_user)):
    """Get PT targets"""
    where = [("trainer_id", "==", trainer_id)] if trainer_id else None
    return list_docs("pt_targets", limit=500, where=where)

@router.post("/pt_targets")
async def create_pt_target(payload: dict, user=Depends(get_current_user)):
    """Create PT target for trainer"""
    payload["created_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    target_id = create_doc("pt_targets", payload)
    return {"id": target_id}

@router.patch("/pt_targets/{target_id}")
async def update_pt_target(target_id: str, payload: dict, user=Depends(get_current_user)):
    """Update PT target"""
    update_doc("pt_targets", target_id, payload)
    return {"ok": True}

@router.get("/sessions")
async def get_pt_sessions(trainer_id: str = None, status: str = None, user=Depends(get_current_user)):
    """Get all PT sessions"""
    where = []
    if trainer_id:
        where.append(("trainer_id", "==", trainer_id))
    if status:
        where.append(("status", "==", status))
    # Apply location filter (unless superadmin)
    location_filter = get_location_filter(user)
    if location_filter:
        where.append(("location_id", "==", location_filter))
    return list_docs("pt_sessions", limit=500, where=where if where else None)

@router.post("/sessions")
async def create_pt_session(payload: dict, user=Depends(get_current_user)):
    """Create PT session"""
    # Set location_id from user context if not provided
    if not payload.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            payload["location_id"] = location_id
        elif user.get("role") != "superadmin":
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    payload["created_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    session_id = create_doc("pt_sessions", payload)
    return {"id": session_id}

@router.patch("/sessions/{session_id}")
async def update_pt_session(session_id: str, payload: dict, user=Depends(get_current_user)):
    """Update PT session"""
    update_doc("pt_sessions", session_id, payload)
    return {"ok": True}


# ============================================
# 2ND LEVEL LEAVE APPROVAL FOR PT MANAGER
# ============================================

@router.get("/leave_applications/pending")
async def get_pending_leave_applications(user=Depends(get_current_user)):
    """Get trainer leaves pending 2nd level (Manager) approval"""
    filters = [("status", "eq", "pending_manager_approval")]
    
    # Apply location filter unless superadmin
    location_filter = get_location_filter(user)
    if location_filter:
        filters.append(("location_id", "eq", location_filter))
    
    leaves = list_docs("trainer_leave", limit=500, where=filters)
    return leaves


@router.get("/leave_applications/all")
async def get_all_leave_applications(status: str = None, user=Depends(get_current_user)):
    """Get all trainer leave applications"""
    filters = []
    
    if status:
        filters.append(("status", "eq", status))
    
    # Apply location filter unless superadmin
    location_filter = get_location_filter(user)
    if location_filter:
        filters.append(("location_id", "eq", location_filter))
    
    leaves = list_docs("trainer_leave", limit=500, where=filters if filters else None)
    return leaves


@router.patch("/leave_applications/{leave_id}/approve")
async def manager_approve_leave(leave_id: str, payload: dict, user=Depends(get_current_user)):
    """Second level approval by PT Manager"""
    leave = get_doc("trainer_leave", leave_id)
    if not leave:
        raise HTTPException(status_code=404, detail="Leave application not found")
    
    if leave.get("status") != "pending_manager_approval":
        raise HTTPException(status_code=400, detail="Leave must be approved by Floor Supervisor first")
    
    approved = payload.get("approved", True)
    update_data = {
        "status": "approved" if approved else "rejected_by_manager",
        "manager_approved": approved,
        "manager_id": user.get("uid"),
        "manager_approved_at": datetime.utcnow().isoformat(),
        "manager_remarks": payload.get("remarks", "")
    }
    update_doc("trainer_leave", leave_id, update_data)
    
    status_msg = "approved" if approved else "rejected"
    return {"ok": True, "message": f"Leave {status_msg} by Manager"}


@router.patch("/leave_applications/{leave_id}/reject")
async def manager_reject_leave(leave_id: str, payload: dict, user=Depends(get_current_user)):
    """Reject leave application by PT Manager"""
    leave = get_doc("trainer_leave", leave_id)
    if not leave:
        raise HTTPException(status_code=404, detail="Leave application not found")
    
    update_data = {
        "status": "rejected_by_manager",
        "manager_approved": False,
        "manager_id": user.get("uid"),
        "manager_rejected_at": datetime.utcnow().isoformat(),
        "manager_rejection_reason": payload.get("reason", "")
    }
    update_doc("trainer_leave", leave_id, update_data)
    return {"ok": True, "message": "Leave rejected by Manager"}
