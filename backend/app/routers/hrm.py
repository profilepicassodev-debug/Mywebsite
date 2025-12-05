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
    return list_docs("promotions", limit=500)

@router.post("/promotions")
async def create_promotion(payload: dict, user=Depends(get_current_user)):
    """Create promotion record"""
    payload["created_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    promotion_id = create_doc("promotions", payload)
    return {"id": promotion_id}

@router.get("/warning_letters")
async def get_warning_letters(user=Depends(get_current_user)):
    """Get warning letters"""
    return list_docs("warning_letters", limit=500)

@router.post("/warning_letters")
async def create_warning_letter(payload: dict, user=Depends(get_current_user)):
    """Create warning letter"""
    payload["issued_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    letter_id = create_doc("warning_letters", payload)
    return {"id": letter_id}

@router.get("/termination_letters")
async def get_termination_letters(user=Depends(get_current_user)):
    """Get termination letters"""
    return list_docs("termination_letters", limit=500)

@router.post("/termination_letters")
async def create_termination_letter(payload: dict, user=Depends(get_current_user)):
    """Create termination letter"""
    payload["issued_by"] = user.get("uid")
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
    payload["issued_by"] = user.get("uid")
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
    payload["created_by"] = user.get("uid")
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
    where = [("status", "==", status)] if status else None
    return list_docs("staff_onboarding", limit=500, where=where)


@router.post("/onboarding")
async def create_onboarding(payload: dict, user=Depends(get_current_user)):
    """Create new staff onboarding"""
    payload["created_by"] = user.get("uid")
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
    payload["created_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    terms_id = create_doc("employment_terms", payload, doc_id=payload.get("staff_id"))
    return {"id": terms_id}


@router.patch("/employment/{staff_id}")
async def update_employment_terms(staff_id: str, payload: dict, user=Depends(get_current_user)):
    """Update employment terms"""
    update_doc("employment_terms", staff_id, payload)
    return {"ok": True}
