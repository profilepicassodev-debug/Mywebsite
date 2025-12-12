from datetime import datetime
from fastapi import APIRouter, Depends
from app.services.supabase import create_doc, list_docs, update_doc
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/hrm", tags=["hrm"])

@router.get("/offer_letters")
async def get_offer_letters(user=Depends(get_current_user)):
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("offer_letters", limit=500, where=where)

@router.post("/offer_letters")
async def create_offer_letter(payload: dict, user=Depends(get_current_user)):
    payload["created_at"] = datetime.utcnow().isoformat()
    letter_id = create_doc("offer_letters", payload)
    return {"id": letter_id}

@router.get("/appointment_letters")
async def get_appointment_letters(user=Depends(get_current_user)):
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("appointment_letters", limit=500, where=where)

@router.post("/appointment_letters")
async def create_appointment_letter(payload: dict, user=Depends(get_current_user)):
    payload["created_at"] = datetime.utcnow().isoformat()
    letter_id = create_doc("appointment_letters", payload)
    return {"id": letter_id}

@router.get("/salary")
async def get_salary_records(user=Depends(get_current_user)):
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("salary_records", limit=500, where=where)

@router.post("/salary")
async def create_salary_record(payload: dict, user=Depends(get_current_user)):
    payload["created_at"] = datetime.utcnow().isoformat()
    record_id = create_doc("salary_records", payload)
    return {"id": record_id}

@router.patch("/salary/{employee_id}")
async def update_salary(employee_id: str, payload: dict, user=Depends(get_current_user)):
    update_doc("salary_records", employee_id, payload)
    return {"ok": True}

@router.get("/promotions")
async def get_promotions(user=Depends(get_current_user)):
    """Get promotion records"""
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("promotions", limit=500, where=where)

@router.post("/promotions")
async def create_promotion(payload: dict, user=Depends(get_current_user)):
    """Create promotion record"""
    user_id = user.get("userId") or user.get("id")
    payload["created_by"] = user_id
    payload["created_at"] = datetime.utcnow().isoformat()
    promotion_id = create_doc("promotions", payload)
    return {"id": promotion_id}

@router.get("/warning_letters")
async def get_warning_letters(user=Depends(get_current_user)):
    """Get warning letters"""
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("warning_letters", limit=500, where=where)

@router.post("/warning_letters")
async def create_warning_letter(payload: dict, user=Depends(get_current_user)):
    """Create warning letter"""
    user_id = user.get("userId") or user.get("id")
    payload["issued_by"] = user_id
    payload["created_at"] = datetime.utcnow().isoformat()
    letter_id = create_doc("warning_letters", payload)
    return {"id": letter_id}

@router.get("/termination_letters")
async def get_termination_letters(user=Depends(get_current_user)):
    """Get termination letters"""
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("termination_letters", limit=500, where=where)

@router.post("/termination_letters")
async def create_termination_letter(payload: dict, user=Depends(get_current_user)):
    """Create termination letter"""
    user_id = user.get("userId") or user.get("id")
    payload["issued_by"] = user_id
    payload["created_at"] = datetime.utcnow().isoformat()
    letter_id = create_doc("termination_letters", payload)
    return {"id": letter_id}


# ============================================
# NOTICE TO STAFF
# ============================================

@router.get("/notices")
async def get_staff_notices(active_only: bool = True, user=Depends(get_current_user)):
    """Get notices to staff"""
    location_filter = get_location_filter(user)
    where = []
    if active_only:
        where.append(("is_active", "==", True))
    if location_filter:
        where.append(("location_id", "==", location_filter))
    return list_docs("staff_notices", limit=500, where=where or None)


@router.post("/notices")
async def create_staff_notice(payload: dict, user=Depends(get_current_user)):
    """Create notice to staff"""
    user_id = user.get("userId") or user.get("id")
    payload["issued_by"] = user_id
    payload["created_at"] = datetime.utcnow().isoformat()
    payload["is_active"] = True
    notice_id = create_doc("staff_notices", payload)
    return {"id": notice_id}


@router.patch("/notices/{notice_id}")
async def update_staff_notice(notice_id: str, payload: dict, user=Depends(get_current_user)):
    """Update staff notice"""
    update_doc("staff_notices", notice_id, payload)
    return {"ok": True}


# ============================================
# RULES & REGULATIONS
# ============================================

@router.get("/rules")
async def get_rules_regulations(department: str = None, user=Depends(get_current_user)):
    """Get rules and regulations"""
    where = [("department", "==", department)] if department else None
    return list_docs("rules_regulations", limit=500, where=where)


@router.post("/rules")
async def create_rule(payload: dict, user=Depends(get_current_user)):
    """Create rule/regulation"""
    user_id = user.get("userId") or user.get("id")
    payload["created_by"] = user_id
    payload["created_at"] = datetime.utcnow().isoformat()
    rule_id = create_doc("rules_regulations", payload)
    return {"id": rule_id}


@router.patch("/rules/{rule_id}")
async def update_rule(rule_id: str, payload: dict, user=Depends(get_current_user)):
    """Update rule/regulation"""
    update_doc("rules_regulations", rule_id, payload)
    return {"ok": True}


# ============================================
# STAFF ONBOARDING
# ============================================

@router.get("/onboarding")
async def get_onboarding_records(status: str = None, user=Depends(get_current_user)):
    """Get staff onboarding records"""
    location_filter = get_location_filter(user)
    where = []
    if status:
        where.append(("status", "==", status))
    if location_filter:
        where.append(("location_id", "==", location_filter))
    return list_docs("staff_onboarding", limit=500, where=where or None)


@router.post("/onboarding")
async def create_onboarding(payload: dict, user=Depends(get_current_user)):
    """Create new staff onboarding"""
    user_id = user.get("userId") or user.get("id")
    payload["created_by"] = user_id
    payload["created_at"] = datetime.utcnow().isoformat()
    payload["status"] = payload.get("status", "pending")
    onboarding_id = create_doc("staff_onboarding", payload)
    return {"id": onboarding_id}


@router.patch("/onboarding/{onboarding_id}")
async def update_onboarding(onboarding_id: str, payload: dict, user=Depends(get_current_user)):
    """Update onboarding status/details"""
    update_doc("staff_onboarding", onboarding_id, payload)
    return {"ok": True}


# ============================================
# EMPLOYMENT DETAILS & TERMS
# ============================================

@router.get("/employment/{staff_id}")
async def get_employment_details(staff_id: str, user=Depends(get_current_user)):
    """Get staff employment details and terms"""
    from app.services.supabase import get_doc
    staff = get_doc("staff", staff_id)
    employment = get_doc("employment_terms", staff_id)
    return {
        "staff": staff,
        "employment_terms": employment
    }


@router.post("/employment")
async def create_employment_terms(payload: dict, user=Depends(get_current_user)):
    """Create employment terms for staff"""
    user_id = user.get("userId") or user.get("id")
    payload["created_by"] = user_id
    payload["created_at"] = datetime.utcnow().isoformat()
    terms_id = create_doc("employment_terms", payload, doc_id=payload.get("staff_id"))
    return {"id": terms_id}


@router.patch("/employment/{staff_id}")
async def update_employment_terms(staff_id: str, payload: dict, user=Depends(get_current_user)):
    """Update employment terms"""
    update_doc("employment_terms", staff_id, payload)
    return {"ok": True}


# ============================================
# LEAVE MANAGEMENT
# ============================================

@router.get("/leaves")
async def get_approved_leaves(
    status: str = "approved",
    trainer_id: str = None,
    start_date: str = None,
    end_date: str = None,
    user=Depends(get_current_user)
):
    """Get approved leave applications (visible to HRM after Operations Manager approval)"""
    from app.services.supabase import list_docs
    from app.services.supabase_client import get_client
    
    location_filter = get_location_filter(user)
    
    where = [("status", "==", status)]  # Default to approved leaves
    
    if trainer_id:
        where.append(("trainer_id", "==", trainer_id))
    
    if start_date:
        where.append(("start_date", ">=", start_date))
    
    if end_date:
        where.append(("end_date", "<=", end_date))
    
    leaves = list_docs("trainer_leave", limit=500, where=where)
    
    # Filter by location if needed (through trainer location_id)
    if location_filter:
        supabase = get_client()
        # Get all trainers/staff in this location
        trainers_result = supabase.table("users").select("id").eq("location_id", location_filter).execute()
        trainer_ids = [t["id"] for t in (trainers_result.data or [])]
        if trainer_ids:
            leaves = [l for l in leaves if l.get("trainer_id") in trainer_ids]
        else:
            leaves = []  # No trainers in this location
    
    # Get trainer details for each leave
    from app.services.supabase import get_doc
    result = []
    for leave in leaves:
        trainer_info = {}
        if leave.get("trainer_id"):
            trainer = get_doc("staff", leave.get("trainer_id"))
            if trainer:
                trainer_info = {
                    "name": f"{trainer.get('first_name', '')} {trainer.get('last_name', '')}".strip(),
                    "email": trainer.get("email", ""),
                    "employee_id": trainer.get("employee_id", "")
                }
        
        result.append({
            **leave,
            "trainer": trainer_info
        })
    
    return result


@router.get("/leaves/stats")
async def get_leave_stats(user=Depends(get_current_user)):
    """Get leave statistics for HRM dashboard"""
    from app.services.supabase import list_docs
    from app.services.supabase_client import get_client
    from datetime import datetime, timedelta
    
    location_filter = get_location_filter(user)
    
    all_leaves = list_docs("trainer_leave", limit=5000)
    
    # Filter by location if needed (through trainer location_id)
    if location_filter:
        supabase = get_client()
        # Get all trainers/staff in this location
        trainers_result = supabase.table("users").select("id").eq("location_id", location_filter).execute()
        trainer_ids = [t["id"] for t in (trainers_result.data or [])]
        if trainer_ids:
            all_leaves = [l for l in all_leaves if l.get("trainer_id") in trainer_ids]
        else:
            all_leaves = []  # No trainers in this location
    
    today = datetime.utcnow().date()
    this_month_start = today.replace(day=1)
    next_month_start = (this_month_start + timedelta(days=32)).replace(day=1)
    
    # Filter leaves
    approved_leaves = [l for l in all_leaves if l.get("status") == "approved"]
    pending_leaves = [l for l in all_leaves if l.get("status") == "pending"]
    
    # Current month approved leaves
    current_month_leaves = [
        l for l in approved_leaves
        if l.get("start_date") and this_month_start <= datetime.fromisoformat(str(l.get("start_date"))[:10]).date() < next_month_start
    ]
    
    # Upcoming leaves (next 30 days)
    upcoming_leaves = [
        l for l in approved_leaves
        if l.get("start_date") and today <= datetime.fromisoformat(str(l.get("start_date"))[:10]).date() <= (today + timedelta(days=30))
    ]
    
    return {
        "total_approved": len(approved_leaves),
        "pending_approval": len(pending_leaves),
        "current_month": len(current_month_leaves),
        "upcoming_30_days": len(upcoming_leaves),
        "recent_approvals": sorted(
            [l for l in approved_leaves if l.get("operations_manager_approved_at")],
            key=lambda x: x.get("operations_manager_approved_at", ""),
            reverse=True
        )[:10]
    }
