from datetime import datetime, date
from fastapi import APIRouter, Depends, HTTPException, UploadFile, File
from app.models.schemas import NutritionPlan, BCCounselling, NutritionAppointment, SupplementStock, SupplementSale
from app.services.firestore import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user

router = APIRouter(prefix="/nutrition", tags=["nutrition"])


@router.get("/profile")
async def get_nutritionist_profile(user=Depends(get_current_user)):
    """Get nutritionist profile"""
    profile = get_doc("nutritionist_profiles", user.get("uid"))
    if not profile:
        return {"uid": user.get("uid"), "shift_timings": {}}
    return profile


@router.patch("/profile")
async def update_nutritionist_profile(payload: dict, user=Depends(get_current_user)):
    """Update nutritionist profile with shift timings"""
    uid = user.get("uid")
    existing = get_doc("nutritionist_profiles", uid)
    if existing:
        update_doc("nutritionist_profiles", uid, payload)
    else:
        payload["uid"] = uid
        create_doc("nutritionist_profiles", payload, doc_id=uid)
    return {"ok": True}


@router.get("/pending_members")
async def get_pending_members(user=Depends(get_current_user)):
    """Get members pending nutrition plan"""
    plans = list_docs("nutrition_plans", limit=500, where=[("status", "==", "pending")])
    return plans


@router.post("/plan")
async def create_nutrition_plan(payload: NutritionPlan, user=Depends(get_current_user)):
    """Create nutrition plan"""
    data = payload.model_dump()
    data.update({
        "created_by": user.get("uid"),
        "created_at": datetime.utcnow().isoformat()
    })
    plan_id = create_doc("nutrition_plans", data)
    return {"id": plan_id}


@router.post("/plan/{plan_id}/approve")
async def approve_nutrition_plan(plan_id: str, user=Depends(get_current_user)):
    """Approve nutrition plan before sending to member"""
    plan = get_doc("nutrition_plans", plan_id)
    if not plan:
        raise HTTPException(status_code=404, detail="Plan not found")
    
    update_doc("nutrition_plans", plan_id, {
        "approved": True,
        "approved_by": user.get("uid"),
        "approved_at": datetime.utcnow().isoformat(),
        "status": "approved"
    })
    return {"ok": True}


@router.get("/bc_counselling")
async def get_bc_counselling_list(user=Depends(get_current_user)):
    """Get BC counselling list"""
    return list_docs("bc_counselling", limit=500)


@router.post("/bc_counselling")
async def create_bc_counselling(payload: BCCounselling, user=Depends(get_current_user)):
    """Create BC counselling session"""
    data = payload.model_dump()
    data.update({
        "created_by": user.get("uid"),
        "created_at": datetime.utcnow().isoformat()
    })
    counselling_id = create_doc("bc_counselling", data)
    return {"id": counselling_id}


@router.get("/appointments")
async def get_appointments(status: str = None, user=Depends(get_current_user)):
    """Get nutrition appointments"""
    where = [("status", "==", status)] if status else None
    return list_docs("nutrition_appointments", limit=500, where=where)


@router.post("/appointments")
async def create_appointment(payload: NutritionAppointment, user=Depends(get_current_user)):
    """Create nutrition appointment"""
    data = payload.model_dump()
    data.update({"created_at": datetime.utcnow().isoformat()})
    appointment_id = create_doc("nutrition_appointments", data)
    return {"id": appointment_id}


@router.patch("/appointments/{appointment_id}")
async def update_appointment(appointment_id: str, payload: dict, user=Depends(get_current_user)):
    """Update appointment"""
    update_doc("nutrition_appointments", appointment_id, payload)
    return {"ok": True}


@router.get("/followups")
async def get_followups(user=Depends(get_current_user)):
    """Get nutrition follow-ups (2 times/week)"""
    return list_docs("nutrition_followups", limit=500)


@router.post("/followups")
async def create_followup(member_id: str, notes: str = None, user=Depends(get_current_user)):
    """Create nutrition follow-up"""
    followup_id = create_doc("nutrition_followups", {
        "member_id": member_id,
        "nutritionist_id": user.get("uid"),
        "notes": notes,
        "created_at": datetime.utcnow().isoformat()
    })
    return {"id": followup_id}


@router.get("/base_meals")
async def get_base_meals(user=Depends(get_current_user)):
    """Get base meal plans"""
    return list_docs("base_meals", limit=500)


@router.post("/base_meals")
async def create_base_meal(payload: dict, user=Depends(get_current_user)):
    """Create base meal plan"""
    payload["created_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    meal_id = create_doc("base_meals", payload)
    return {"id": meal_id}


@router.post("/result_sheet/upload")
async def upload_result_sheet(member_id: str, file_url: str, user=Depends(get_current_user)):
    """Upload nutrition result sheet to website"""
    sheet_id = create_doc("nutrition_result_sheets", {
        "member_id": member_id,
        "file_url": file_url,
        "uploaded_by": user.get("uid"),
        "uploaded_at": datetime.utcnow().isoformat()
    })
    return {"id": sheet_id, "url": file_url}


@router.get("/reports/new_members")
async def new_members_report(days: int = 30, user=Depends(get_current_user)):
    """Get new members report"""
    from app.deps import get_location_filter
    cutoff = (datetime.utcnow() - timedelta(days=days)).isoformat()
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    members = list_docs("members", limit=2000, where=where)
    new_members = [m for m in members if m.get("created_at", "") >= cutoff]
    return {"count": len(new_members), "members": new_members}


@router.get("/reports/bc_reports")
async def bc_reports(user=Depends(get_current_user)):
    """Get BC reports"""
    from app.deps import get_location_filter
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("bc_counselling", limit=500, where=where)


@router.get("/supplements/stock")
async def get_supplement_stock(user=Depends(get_current_user)):
    """Get supplement stock"""
    from app.deps import get_location_filter
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("supplements", limit=500, where=where)


@router.post("/supplements/stock")
async def add_supplement_stock(payload: SupplementStock, user=Depends(get_current_user)):
    """Add supplement stock"""
    data = payload.model_dump()
    data["last_updated"] = datetime.utcnow().isoformat()
    stock_id = create_doc("supplements", data)
    return {"id": stock_id}


@router.patch("/supplements/stock/{stock_id}")
async def update_supplement_stock(stock_id: str, payload: dict, user=Depends(get_current_user)):
    """Update supplement stock"""
    payload["last_updated"] = datetime.utcnow().isoformat()
    update_doc("supplements", stock_id, payload)
    return {"ok": True}


@router.post("/supplements/sale")
async def record_supplement_sale(payload: SupplementSale, user=Depends(get_current_user)):
    """Record supplement sale"""
    data = payload.model_dump()
    data["sold_by"] = user.get("uid")
    sale_id = create_doc("supplement_sales", data)
    
    # Update stock
    supplement = get_doc("supplements", payload.supplement_id)
    if supplement:
        new_qty = supplement.get("quantity", 0) - payload.quantity
        update_doc("supplements", payload.supplement_id, {"quantity": new_qty})
    
    return {"id": sale_id}


from datetime import timedelta

@router.get("/member_assignments")
async def get_member_assignments(nutritionist_id: str = None, user=Depends(get_current_user)):
    """Get member assignments to nutritionists"""
    where = [("nutritionist_id", "==", nutritionist_id)] if nutritionist_id else None
    return list_docs("nutrition_member_assignments", limit=500, where=where)

@router.post("/member_assignments")
async def assign_member_to_nutritionist(payload: dict, user=Depends(get_current_user)):
    """Assign member to nutritionist"""
    payload["assigned_by"] = user.get("uid")
    payload["assigned_at"] = datetime.utcnow().isoformat()
    assignment_id = create_doc("nutrition_member_assignments", payload)
    return {"id": assignment_id}

@router.get("/shift_timings")
async def get_shift_timings(nutritionist_id: str = None, user=Depends(get_current_user)):
    """Get shift timings for nutritionists"""
    if nutritionist_id:
        profile = get_doc("nutritionist_profiles", nutritionist_id)
        return {"shift_timings": profile.get("shift_timings", {})} if profile else {"shift_timings": {}}
    else:
        # Get current user's shift timings
        profile = get_doc("nutritionist_profiles", user.get("uid"))
        return {"shift_timings": profile.get("shift_timings", {})} if profile else {"shift_timings": {}}

@router.post("/shift_timings")
async def set_shift_timings(payload: dict, user=Depends(get_current_user)):
    """Set shift timings for nutritionist"""
    uid = user.get("uid")
    existing = get_doc("nutritionist_profiles", uid)
    if existing:
        update_doc("nutritionist_profiles", uid, {"shift_timings": payload.get("shift_timings", {})})
    else:
        create_doc("nutritionist_profiles", {"uid": uid, "shift_timings": payload.get("shift_timings", {})}, doc_id=uid)
    return {"ok": True}

@router.get("/followup_tracking")
async def get_followup_tracking(member_id: str = None, user=Depends(get_current_user)):
    """Get follow-up tracking for members"""
    where = [("member_id", "==", member_id)] if member_id else [("nutritionist_id", "==", user.get("uid"))]
    return list_docs("nutrition_followups", limit=500, where=where)
