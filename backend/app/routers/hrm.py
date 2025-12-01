from datetime import datetime
from fastapi import APIRouter, Depends
from app.services.firestore import create_doc, list_docs, update_doc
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
