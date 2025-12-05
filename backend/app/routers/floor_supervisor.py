from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException
from app.services.supabase import create_doc, get_doc, list_docs, update_doc
from app.deps import get_current_user

router = APIRouter(prefix="/floor_supervisor", tags=["floor_supervisor"])

@router.get("/leave_applications")
async def get_leave_applications_for_approval(status: str = None, user=Depends(get_current_user)):
    """Get leave applications pending first-level approval (Floor Supervisor)"""
    where = [("status", "==", "pending"), ("first_approval", "==", False)] if not status else [("status", "==", status)]
    leaves = list_docs("trainer_leave", limit=500, where=where)
    return leaves

@router.patch("/leave_applications/{leave_id}/approve")
async def approve_leave_first_level(leave_id: str, payload: dict, user=Depends(get_current_user)):
    """First-level approval by Floor Supervisor"""
    leave = get_doc("trainer_leave", leave_id)
    if not leave:
        raise HTTPException(status_code=404, detail="Leave application not found")
    
    update_data = {
        "first_approval": True,
        "first_approved_by": user.get("uid"),
        "first_approved_at": datetime.utcnow().isoformat(),
        "first_approval_reason": payload.get("approval_reason", ""),
        "status": "pending"  # Still needs second approval from club manager
    }
    
    if payload.get("rejection_reason"):
        update_data.update({
            "first_approval": False,
            "status": "rejected",
            "rejection_reason": payload.get("rejection_reason")
        })
    
    update_doc("trainer_leave", leave_id, update_data)
    return {"ok": True}

@router.get("/trainers")
async def get_trainers(user=Depends(get_current_user)):
    """Get all trainers under floor supervisor"""
    # Get all staff with trainer role
    staff = list_docs("staff", limit=500, where=[("role", "==", "trainer")])
    return staff

@router.get("/reports")
async def get_floor_supervisor_reports(user=Depends(get_current_user)):
    """Get floor supervisor reports"""
    leaves = list_docs("trainer_leave", limit=500)
    return {
        "total_leaves": len(leaves),
        "pending_approvals": len([l for l in leaves if l.get("status") == "pending" and not l.get("first_approval")]),
        "approved_today": len([l for l in leaves if l.get("first_approved_at", "").startswith(datetime.utcnow().date().isoformat())])
    }


# ============================================
# RENEWAL TARGETS
# ============================================

@router.get("/renewal_targets")
async def get_renewal_targets(month: int = None, year: int = None, user=Depends(get_current_user)):
    """Get renewal targets distribution to trainers"""
    where = []
    if month:
        where.append(("target_month", "==", month))
    if year:
        where.append(("target_year", "==", year))
    return list_docs("renewal_targets", limit=500, where=where or None)


@router.post("/renewal_targets")
async def create_renewal_target(payload: dict, user=Depends(get_current_user)):
    """Assign renewal target to trainer"""
    payload["created_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    target_id = create_doc("renewal_targets", payload)
    return {"id": target_id}


@router.patch("/renewal_targets/{target_id}")
async def update_renewal_target(target_id: str, payload: dict, user=Depends(get_current_user)):
    """Update renewal target"""
    update_doc("renewal_targets", target_id, payload)
    return {"ok": True}


@router.get("/renewal_targets/trainer/{trainer_id}")
async def get_trainer_renewal_target(trainer_id: str, user=Depends(get_current_user)):
    """Get individual trainer's renewal target"""
    targets = list_docs("renewal_targets", limit=100, where=[("trainer_id", "==", trainer_id)])
    return targets


# ============================================
# RENEWAL FOLLOW-UP CALLS
# ============================================

@router.get("/renewal_followup_calls")
async def get_renewal_followup_calls(trainer_id: str = None, user=Depends(get_current_user)):
    """Get renewal follow-up calls"""
    where = [("trainer_id", "==", trainer_id)] if trainer_id else None
    return list_docs("renewal_followup_calls", limit=500, where=where)


@router.post("/renewal_followup_calls")
async def create_renewal_followup_call(payload: dict, user=Depends(get_current_user)):
    """Record renewal follow-up call"""
    payload["called_by"] = user.get("uid")
    payload["called_at"] = datetime.utcnow().isoformat()
    call_id = create_doc("renewal_followup_calls", payload)
    return {"id": call_id}


@router.get("/expected_renewals")
async def get_expected_renewals(user=Depends(get_current_user)):
    """Get expected renewals for the current month"""
    from datetime import timedelta
    from app.deps import get_location_filter
    
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    members = list_docs("members", limit=5000, where=where)
    
    today = datetime.utcnow().date()
    month_end = (today.replace(day=1) + timedelta(days=32)).replace(day=1) - timedelta(days=1)
    
    expected = []
    for member in members:
        expiry = member.get("membership_expiry") or member.get("next_payment_date")
        if not expiry:
            continue
        try:
            if "T" in str(expiry):
                expiry_date = datetime.fromisoformat(str(expiry).replace("Z", "")).date()
            else:
                from datetime import date
                expiry_date = date.fromisoformat(str(expiry))
            
            if today <= expiry_date <= month_end:
                expected.append({**member, "expiry_date": str(expiry_date)})
        except:
            continue
    
    return expected


# ============================================
# RULES & REGULATIONS (Floor specific)
# ============================================

@router.get("/rules_regulations")
async def get_floor_rules(user=Depends(get_current_user)):
    """Get floor rules and regulations"""
    return list_docs("rules_regulations", limit=500, where=[("department", "==", "fitness_floor")])


@router.post("/rules_regulations")
async def create_floor_rule(payload: dict, user=Depends(get_current_user)):
    """Create floor rule/regulation"""
    payload["department"] = "fitness_floor"
    payload["created_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    rule_id = create_doc("rules_regulations", payload)
    return {"id": rule_id}


# ============================================
# WARNINGS & DISCIPLINARY ACTIONS
# ============================================

@router.get("/disciplinary_actions")
async def get_disciplinary_actions(trainer_id: str = None, user=Depends(get_current_user)):
    """Get warnings and disciplinary actions"""
    where = [("trainer_id", "==", trainer_id)] if trainer_id else None
    return list_docs("disciplinary_actions", limit=500, where=where)


@router.post("/disciplinary_actions")
async def create_disciplinary_action(payload: dict, user=Depends(get_current_user)):
    """Create warning/disciplinary action for trainer"""
    payload["issued_by"] = user.get("uid")
    payload["issued_at"] = datetime.utcnow().isoformat()
    action_id = create_doc("disciplinary_actions", payload)
    return {"id": action_id}

