from datetime import datetime, date
from fastapi import APIRouter, Depends, HTTPException, UploadFile, File
from app.models.schemas import NutritionPlan, BCCounselling, NutritionAppointment, SupplementStock, SupplementSale
from app.services.supabase import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user

router = APIRouter(prefix="/nutrition", tags=["nutrition"])


@router.get("/profile")
async def get_nutritionist_profile(user=Depends(get_current_user)):
    """Get nutritionist profile"""
    user_id = user.get("userId") or user.get("id")
    profile = get_doc("nutritionist_profiles", user_id)
    if not profile:
        return {"uid": user_id, "shift_timings": {}}
    return profile


@router.patch("/profile")
async def update_nutritionist_profile(payload: dict, user=Depends(get_current_user)):
    """Update nutritionist profile with shift timings"""
    uid = user.get("userId") or user.get("id")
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
    from app.deps import get_location_filter
    from app.services.supabase_client import get_client
    
    location_filter = get_location_filter(user)
    where = [("status", "==", "pending")]
    
    if location_filter:
        # Filter by member location
        supabase = get_client()
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            where.append(("member_id", "in", member_ids))
        else:
            return []
    
    plans = list_docs("nutrition_plans", limit=500, where=where)
    return plans


@router.get("/plans")
async def get_nutrition_plans(status: str = None, goal: str = None, user=Depends(get_current_user)):
    """Get all nutrition plans"""
    from app.deps import get_location_filter
    location_filter = get_location_filter(user)
    where = []
    if status:
        where.append(("status", "==", status))
    if goal:
        where.append(("goal", "==", goal))
    if location_filter:
        # Filter by member location
        from app.services.supabase_client import get_client
        supabase = get_client()
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            where.append(("member_id", "in", member_ids))
        else:
            return []
    return list_docs("nutrition_plans", limit=500, where=where if where else None)


@router.get("/plan/{plan_id}")
async def get_nutrition_plan(plan_id: str, user=Depends(get_current_user)):
    """Get nutrition plan by ID"""
    plan = get_doc("nutrition_plans", plan_id)
    if not plan:
        raise HTTPException(status_code=404, detail="Plan not found")
    return plan


@router.post("/plan")
async def create_nutrition_plan(payload: NutritionPlan, user=Depends(get_current_user)):
    """Create nutrition plan"""
    from app.deps import get_location_filter
    from app.services.supabase_client import get_client
    
    data = payload.model_dump()
    
    # Auto-set location_id from member's location if not provided
    if not data.get("location_id") and data.get("member_id"):
        supabase = get_client()
        member_result = supabase.table("members").select("location_id").eq("id", data["member_id"]).execute()
        if member_result.data and member_result.data[0].get("location_id"):
            data["location_id"] = member_result.data[0]["location_id"]
        else:
            # Fallback to user's location
            location_id = get_location_filter(user)
            if location_id:
                data["location_id"] = location_id
    
    data.update({
        "created_by": user.get("uid") or user.get("userId") or user.get("id"),
        "nutritionist_id": user.get("uid") or user.get("userId") or user.get("id"),
        "created_at": datetime.utcnow().isoformat()
    })
    plan_id = create_doc("nutrition_plans", data)
    return {"id": plan_id}


@router.patch("/plan/{plan_id}")
async def update_nutrition_plan(plan_id: str, payload: dict, user=Depends(get_current_user)):
    """Update nutrition plan"""
    payload["updated_at"] = datetime.utcnow().isoformat()
    update_doc("nutrition_plans", plan_id, payload)
    return {"ok": True}


@router.delete("/plan/{plan_id}")
async def delete_nutrition_plan(plan_id: str, user=Depends(get_current_user)):
    """Delete nutrition plan"""
    delete_doc("nutrition_plans", plan_id)
    return {"ok": True}


@router.get("/plans/pending-approval")
async def get_pending_plans_for_approval(user=Depends(get_current_user)):
    """Get nutrition plans pending manager approval"""
    from app.deps import get_location_filter
    from app.services.supabase_client import get_client
    
    location_filter = get_location_filter(user)
    where = [("status", "==", "pending_approval")]
    
    if location_filter:
        # Filter by member location
        supabase = get_client()
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            where.append(("member_id", "in", member_ids))
        else:
            return []
    
    return list_docs("nutrition_plans", limit=500, where=where)


@router.post("/plan/{plan_id}/approve")
async def approve_nutrition_plan(plan_id: str, payload: dict = None, user=Depends(get_current_user)):
    """Approve or reject nutrition plan before sending to member"""
    plan = get_doc("nutrition_plans", plan_id)
    if not plan:
        raise HTTPException(status_code=404, detail="Plan not found")
    
    action = payload.get("action", "approve") if payload else "approve"
    notes = payload.get("notes") if payload else None
    
    update_data = {
        "approved": action == "approve",
        "approved_by": user.get("uid") or user.get("userId") or user.get("id"),
        "approved_at": datetime.utcnow().isoformat() if action == "approve" else None,
        "status": "approved" if action == "approve" else "rejected"
    }
    
    if notes:
        update_data["rejection_reason"] = notes if action == "reject" else None
        update_data["approval_notes"] = notes if action == "approve" else None
    
    update_doc("nutrition_plans", plan_id, update_data)
    return {"ok": True}


@router.get("/bc_counselling")
async def get_bc_counselling_list(user=Depends(get_current_user)):
    """Get BC counselling list"""
    from app.deps import get_location_filter
    from app.services.supabase_client import get_client
    
    location_filter = get_location_filter(user)
    
    if location_filter:
        # Filter by member location
        supabase = get_client()
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            where = [("member_id", "in", member_ids)]
        else:
            return []
    else:
        where = None
    
    return list_docs("bc_counselling", limit=500, where=where)


@router.post("/bc_counselling")
async def create_bc_counselling(payload: BCCounselling, user=Depends(get_current_user)):
    """Create BC counselling session"""
    from app.deps import get_location_filter
    data = payload.model_dump()
    
    # Auto-set location_id from user context if not provided
    if not data.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            data["location_id"] = location_id
    
    data.update({
        "created_by": user.get("uid"),
        "created_at": datetime.utcnow().isoformat()
    })
    counselling_id = create_doc("bc_counselling", data)
    return {"id": counselling_id}


@router.patch("/bc_counselling/{counselling_id}")
async def update_bc_counselling(counselling_id: str, payload: dict, user=Depends(get_current_user)):
    """Update BC counselling session (including checklist)"""
    update_doc("bc_counselling", counselling_id, payload)
    return {"ok": True}


@router.get("/appointments")
async def get_appointments(status: str = None, user=Depends(get_current_user)):
    """Get nutrition appointments"""
    from app.deps import get_location_filter
    from app.services.supabase_client import get_client
    
    location_filter = get_location_filter(user)
    where = []
    
    if status:
        where.append(("status", "==", status))
    
    if location_filter:
        # Filter by member location
        supabase = get_client()
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            where.append(("member_id", "in", member_ids))
        else:
            return []
    
    return list_docs("nutrition_appointments", limit=500, where=where if where else None)


@router.post("/appointments")
async def create_appointment(payload: NutritionAppointment, user=Depends(get_current_user)):
    """Create nutrition appointment"""
    from app.deps import get_location_filter
    from app.services.supabase_client import get_client
    
    data = payload.model_dump()
    
    # Auto-set location_id from member's location if not provided
    if not data.get("location_id") and data.get("member_id"):
        supabase = get_client()
        member_result = supabase.table("members").select("location_id").eq("id", data["member_id"]).execute()
        if member_result.data and member_result.data[0].get("location_id"):
            data["location_id"] = member_result.data[0]["location_id"]
        else:
            # Fallback to user's location
            location_id = get_location_filter(user)
            if location_id:
                data["location_id"] = location_id
    
    data.update({
        "created_at": datetime.utcnow().isoformat(),
        "nutritionist_id": user.get("uid") or user.get("userId") or user.get("id")
    })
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
    from app.deps import get_location_filter
    from app.services.supabase_client import get_client
    
    location_filter = get_location_filter(user)
    
    if location_filter:
        # Filter by member location
        supabase = get_client()
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            where = [("member_id", "in", member_ids)]
        else:
            return []
    else:
        where = None
    
    return list_docs("nutrition_followups", limit=500, where=where)


@router.post("/followups")
async def create_followup(member_id: str, notes: str = None, user=Depends(get_current_user)):
    """Create nutrition follow-up"""
    from app.deps import get_location_filter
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
    
    followup_data = {
        "member_id": member_id,
        "nutritionist_id": user.get("uid") or user.get("userId") or user.get("id"),
        "notes": notes,
        "created_at": datetime.utcnow().isoformat()
    }
    
    if location_id:
        followup_data["location_id"] = location_id
    
    followup_id = create_doc("nutrition_followups", followup_data)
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


@router.get("/result_sheets")
async def get_result_sheets(member_id: str = None, user=Depends(get_current_user)):
    """Get nutrition result sheets"""
    from app.services.supabase_client import get_client
    from app.deps import get_location_filter
    
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    query = supabase.table("nutrition_result_sheets").select(
        "*, members(first_name, last_name, email, phone)"
    ).order("uploaded_at", desc=True)
    
    if member_id:
        query = query.eq("member_id", member_id)
    if location_filter:
        # Filter by member location
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            query = query.in_("member_id", member_ids)
        else:
            return []
    
    result = query.execute()
    return result.data if result.data else []


@router.post("/result_sheet/upload")
async def upload_result_sheet(
    member_id: str,
    file_url: str,
    website_url: str = None,
    notes: str = None,
    user=Depends(get_current_user)
):
    """Upload nutrition result sheet and optionally sync to website"""
    from app.services.supabase_client import get_client
    from app.deps import get_location_filter
    
    supabase = get_client()
    user_id = user.get("userId") or user.get("id") or user.get("uid")
    location_filter = get_location_filter(user)
    
    # Verify member exists and is in user's location
    member_result = supabase.table("members").select("location_id").eq("id", member_id).execute()
    if not member_result.data:
        raise HTTPException(status_code=404, detail="Member not found")
    
    member_location = member_result.data[0].get("location_id")
    if location_filter and member_location != location_filter:
        raise HTTPException(status_code=403, detail="Member not in your location")
    
    sheet_data = {
        "member_id": member_id,
        "location_id": member_location,  # Set location_id from member
        "sheet_url": file_url,
        "website_url": website_url,  # URL where sheet is published on website
        "notes": notes,
        "uploaded_by": user_id,
        "uploaded_at": datetime.utcnow().isoformat(),
        "website_synced": bool(website_url),
        "website_synced_at": datetime.utcnow().isoformat() if website_url else None
    }
    
    result = supabase.table("nutrition_result_sheets").insert(sheet_data).execute()
    
    if result.data:
        # If website_url is provided, you can add webhook/API call here to sync with website
        # Example: await sync_to_website(member_id, file_url, website_url)
        
        return {
            "id": result.data[0]["id"],
            "message": "Result sheet uploaded successfully",
            "website_synced": bool(website_url)
        }
    
    raise HTTPException(status_code=400, detail="Failed to upload result sheet")


@router.post("/result_sheet/{sheet_id}/sync_website")
async def sync_result_sheet_to_website(sheet_id: str, website_url: str, user=Depends(get_current_user)):
    """Sync existing result sheet to website"""
    from app.services.supabase_client import get_client
    
    supabase = get_client()
    
    # Get sheet
    sheet_result = supabase.table("nutrition_result_sheets").select("*").eq("id", sheet_id).execute()
    if not sheet_result.data:
        raise HTTPException(status_code=404, detail="Result sheet not found")
    
    # Update with website URL
    supabase.table("nutrition_result_sheets").update({
        "website_url": website_url,
        "website_synced": True,
        "website_synced_at": datetime.utcnow().isoformat()
    }).eq("id", sheet_id).execute()
    
    # Here you can add webhook/API call to sync with website
    # Example: await sync_to_website(sheet_result.data[0]["member_id"], sheet_result.data[0]["sheet_url"], website_url)
    
    return {
        "id": sheet_id,
        "message": "Result sheet synced to website successfully",
        "website_url": website_url
    }


@router.delete("/result_sheet/{sheet_id}")
async def delete_result_sheet(sheet_id: str, user=Depends(get_current_user)):
    """Delete result sheet"""
    from app.services.supabase_client import get_client
    
    supabase = get_client()
    
    # Verify sheet exists
    sheet_result = supabase.table("nutrition_result_sheets").select("member_id").eq("id", sheet_id).execute()
    if not sheet_result.data:
        raise HTTPException(status_code=404, detail="Result sheet not found")
    
    # Delete sheet
    supabase.table("nutrition_result_sheets").delete().eq("id", sheet_id).execute()
    
    return {"ok": True, "message": "Result sheet deleted successfully"}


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
    from app.deps import get_location_filter
    data = payload.model_dump()
    
    # Auto-set location_id from user context if not provided
    if not data.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            data["location_id"] = location_id
    
    data["last_updated"] = datetime.utcnow().isoformat()
    stock_id = create_doc("supplements", data)
    return {"id": stock_id}


@router.patch("/supplements/stock/{stock_id}")
async def update_supplement_stock(stock_id: str, payload: dict, user=Depends(get_current_user)):
    """Update supplement stock"""
    payload["last_updated"] = datetime.utcnow().isoformat()
    update_doc("supplements", stock_id, payload)
    return {"ok": True}


@router.get("/supplements/sales")
async def get_supplement_sales(user=Depends(get_current_user)):
    """Get supplement sales records"""
    from app.deps import get_location_filter
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("supplement_sales", limit=500, where=where)


@router.post("/supplements/sale")
async def record_supplement_sale(payload: SupplementSale, user=Depends(get_current_user)):
    """Record supplement sale"""
    from app.deps import get_location_filter
    from app.services.supabase_client import get_client
    
    data = payload.model_dump()
    
    # Auto-set location_id from member's location or supplement's location
    if not data.get("location_id"):
        if data.get("member_id"):
            supabase = get_client()
            member_result = supabase.table("members").select("location_id").eq("id", data["member_id"]).execute()
            if member_result.data and member_result.data[0].get("location_id"):
                data["location_id"] = member_result.data[0]["location_id"]
        elif payload.supplement_id:
            supplement = get_doc("supplements", payload.supplement_id)
            if supplement and supplement.get("location_id"):
                data["location_id"] = supplement["location_id"]
        else:
            # Fallback to user's location
            location_id = get_location_filter(user)
            if location_id:
                data["location_id"] = location_id
    
    data["sold_by"] = user.get("userId") or user.get("id") or user.get("uid")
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
    from app.deps import get_location_filter
    from app.services.supabase_client import get_client
    
    location_filter = get_location_filter(user)
    where = []
    
    if nutritionist_id:
        where.append(("nutritionist_id", "==", nutritionist_id))
    
    if location_filter:
        # Filter by member location
        supabase = get_client()
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            where.append(("member_id", "in", member_ids))
        else:
            return []
    
    return list_docs("nutrition_member_assignments", limit=500, where=where if where else None)

@router.post("/member_assignments")
async def assign_member_to_nutritionist(payload: dict, user=Depends(get_current_user)):
    """Assign member to nutritionist"""
    from app.deps import get_location_filter
    from app.services.supabase_client import get_client
    
    # Get member's location_id
    if payload.get("member_id"):
        supabase = get_client()
        member_result = supabase.table("members").select("location_id").eq("id", payload["member_id"]).execute()
        if member_result.data and member_result.data[0].get("location_id"):
            payload["location_id"] = member_result.data[0]["location_id"]
        else:
            # Fallback to user's location
            location_id = get_location_filter(user)
            if location_id:
                payload["location_id"] = location_id
    
    payload["assigned_by"] = user.get("userId") or user.get("id") or user.get("uid")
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
        profile = get_doc("nutritionist_profiles", user.get("userId") or user.get("id"))
        return {"shift_timings": profile.get("shift_timings", {})} if profile else {"shift_timings": {}}

@router.post("/shift_timings")
async def set_shift_timings(payload: dict, user=Depends(get_current_user)):
    """Set shift timings for nutritionist"""
    uid = user.get("userId") or user.get("id")
    existing = get_doc("nutritionist_profiles", uid)
    if existing:
        update_doc("nutritionist_profiles", uid, {"shift_timings": payload.get("shift_timings", {})})
    else:
        create_doc("nutritionist_profiles", {"uid": uid, "shift_timings": payload.get("shift_timings", {})}, doc_id=uid)
    return {"ok": True}

@router.get("/followup_tracking")
async def get_followup_tracking(member_id: str = None, user=Depends(get_current_user)):
    """Get follow-up tracking for members"""
    from app.deps import get_location_filter
    from app.services.supabase_client import get_client
    
    location_filter = get_location_filter(user)
    where = []
    
    if member_id:
        where.append(("member_id", "==", member_id))
    else:
        where.append(("nutritionist_id", "==", user.get("userId") or user.get("id")))
    
    if location_filter:
        # Filter by member location
        supabase = get_client()
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            where.append(("member_id", "in", member_ids))
        else:
            return []
    
    return list_docs("nutrition_followups", limit=500, where=where if where else None)


# ============================================
# 45-DAY FOLLOW-UP CALLS
# ============================================

@router.get("/followups/45_day_due")
async def get_45_day_followup_due(user=Depends(get_current_user)):
    """Get members due for 45-day follow-up after nutrition plan completion"""
    from app.deps import get_location_filter
    from app.services.supabase_client import get_client
    
    location_filter = get_location_filter(user)
    
    # Get all plans and filter by member location
    all_plans = list_docs("nutrition_plans", limit=2000)
    followups = list_docs("nutrition_followups", limit=5000)
    
    # Filter plans by member location if needed
    if location_filter:
        supabase = get_client()
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            plans = [p for p in all_plans if p.get("member_id") in member_ids]
        else:
            plans = []
    else:
        plans = all_plans
    
    today = datetime.utcnow().date()
    due_members = []
    
    # Get member's last 45-day followup
    member_45day_calls = {}
    for f in followups:
        if f.get("followup_type") == "45_day":
            mid = f.get("member_id")
            if mid not in member_45day_calls:
                member_45day_calls[mid] = f
            elif f.get("created_at", "") > member_45day_calls[mid].get("created_at", ""):
                member_45day_calls[mid] = f
    
    for plan in plans:
        if plan.get("status") != "completed":
            continue
        
        end_date_str = plan.get("end_date")
        if not end_date_str:
            continue
        
        try:
            end_date = date.fromisoformat(str(end_date_str))
            days_since_completion = (today - end_date).days
            
            # Check if 45 days have passed
            if 45 <= days_since_completion <= 60:
                member_id = plan.get("member_id")
                
                # Check if 45-day call was already made for this plan
                last_call = member_45day_calls.get(member_id)
                if last_call:
                    call_date = datetime.fromisoformat(last_call.get("created_at", "1970-01-01").replace("Z", "")).date()
                    if call_date > end_date:
                        continue  # Already made after this plan ended
                
                due_members.append({
                    "member_id": member_id,
                    "plan_id": plan.get("id"),
                    "plan_end_date": end_date_str,
                    "days_since_completion": days_since_completion
                })
        except:
            continue
    
    return due_members


@router.post("/followups/45_day")
async def create_45_day_followup(payload: dict, user=Depends(get_current_user)):
    """Create 45-day follow-up call"""
    payload["followup_type"] = "45_day"
    payload["nutritionist_id"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    followup_id = create_doc("nutrition_followups", payload)
    return {"id": followup_id}


# ============================================
# NEXT BC APPOINTMENTS
# ============================================

@router.get("/bc_appointments/next")
async def get_next_bc_appointments(user=Depends(get_current_user)):
    """Get upcoming BC appointments"""
    location_filter = get_location_filter(user)
    where = [("status", "==", "scheduled")]
    if location_filter:
        where.append(("location_id", "==", location_filter))
    
    counsellings = list_docs("bc_counselling", limit=500, where=where)
    upcoming = []
    today = datetime.utcnow().date()
    
    for c in counsellings:
        next_apt = c.get("next_appointment")
        if not next_apt:
            continue
        try:
            apt_date = date.fromisoformat(str(next_apt))
            if apt_date >= today:
                c["days_until"] = (apt_date - today).days
                upcoming.append(c)
        except:
            continue
    
    upcoming.sort(key=lambda x: x.get("days_until", 999))
    return upcoming


# ============================================
# BIRTHDAY/ANNIVERSARY WISH CALLS
# ============================================

@router.get("/birthday_anniversary_calls")
async def get_birthday_anniversary_calls_due(days_ahead: int = 7, user=Depends(get_current_user)):
    """Get members with upcoming birthdays/anniversaries for nutrition team to call"""
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    
    # Get members assigned to nutrition
    assignments = list_docs("nutrition_member_assignments", limit=500)
    assigned_member_ids = set(a.get("member_id") for a in assignments)
    
    members = list_docs("members", limit=2000, where=where)
    today = datetime.utcnow().date()
    upcoming = []
    
    for member in members:
        if member.get("id") not in assigned_member_ids:
            continue
        
        if member.get("birthday"):
            try:
                bday = datetime.fromisoformat(str(member["birthday"]).replace("Z", "")).date()
                bday_this_year = bday.replace(year=today.year)
                days_until = (bday_this_year - today).days
                if 0 <= days_until <= days_ahead:
                    upcoming.append({
                        **member,
                        "event_type": "birthday",
                        "days_until": days_until,
                        "event_date": str(bday_this_year)
                    })
            except:
                pass
        
        if member.get("anniversary"):
            try:
                anniv = datetime.fromisoformat(str(member["anniversary"]).replace("Z", "")).date()
                anniv_this_year = anniv.replace(year=today.year)
                days_until = (anniv_this_year - today).days
                if 0 <= days_until <= days_ahead:
                    upcoming.append({
                        **member,
                        "event_type": "anniversary",
                        "days_until": days_until,
                        "event_date": str(anniv_this_year)
                    })
            except:
                pass
    
    upcoming.sort(key=lambda x: x.get("days_until", 999))
    return upcoming


@router.post("/birthday_anniversary_calls")
async def record_birthday_anniversary_call(payload: dict, user=Depends(get_current_user)):
    """Record birthday/anniversary call made by nutrition team"""
    payload["called_by"] = user.get("uid")
    payload["called_at"] = datetime.utcnow().isoformat()
    payload["department"] = "nutrition"
    call_id = create_doc("wish_calls", payload)
    return {"id": call_id}


# ============================================
# TWICE A WEEK FOLLOW-UP (Nutrition Tracking)
# ============================================

@router.get("/weekly_followups/due")
async def get_weekly_followups_due(user=Depends(get_current_user)):
    """Get members due for twice-a-week nutrition tracking follow-up"""
    from app.deps import get_location_filter
    from app.services.supabase_client import get_client
    
    location_filter = get_location_filter(user)
    
    # Get active nutrition plans
    all_plans = list_docs("nutrition_plans", limit=500, where=[("status", "==", "active")])
    followups = list_docs("nutrition_followups", limit=5000)
    
    # Filter plans by member location if needed
    if location_filter:
        supabase = get_client()
        members_query = supabase.table("members").select("id").eq("location_id", location_filter).execute()
        member_ids = [m["id"] for m in (members_query.data or [])]
        if member_ids:
            plans = [p for p in all_plans if p.get("member_id") in member_ids]
        else:
            plans = []
    else:
        plans = all_plans
    
    today = datetime.utcnow().date()
    due_members = []
    
    # Get last followup for each member
    member_last_followup = {}
    for f in followups:
        if f.get("followup_type") != "weekly":
            continue
        mid = f.get("member_id")
        if mid not in member_last_followup:
            member_last_followup[mid] = f
        elif f.get("created_at", "") > member_last_followup[mid].get("created_at", ""):
            member_last_followup[mid] = f
    
    for plan in plans:
        member_id = plan.get("member_id")
        last_followup = member_last_followup.get(member_id)
        
        if last_followup:
            try:
                last_date = datetime.fromisoformat(last_followup.get("created_at", "").replace("Z", "")).date()
                days_since = (today - last_date).days
                
                # Due if more than 3 days since last follow-up (twice a week = every 3-4 days)
                if days_since >= 3:
                    due_members.append({
                        "member_id": member_id,
                        "plan_id": plan.get("id"),
                        "days_since_last_followup": days_since,
                        "last_followup_date": str(last_date)
                    })
            except:
                pass
        else:
            # No follow-up yet
            due_members.append({
                "member_id": member_id,
                "plan_id": plan.get("id"),
                "days_since_last_followup": None,
                "last_followup_date": None
            })
    
    return due_members


@router.post("/weekly_followups")
async def create_weekly_followup(payload: dict, user=Depends(get_current_user)):
    """Create weekly nutrition tracking follow-up"""
    payload["followup_type"] = "weekly"
    payload["nutritionist_id"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    followup_id = create_doc("nutrition_followups", payload)
    return {"id": followup_id}


# ============================================
# NON-MEMBER PAID BC
# ============================================

@router.get("/non_member_bc")
async def get_non_member_bc(user=Depends(get_current_user)):
    """Get non-member paid BC sessions"""
    from app.deps import get_location_filter
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("non_member_bc", limit=500, where=where)


@router.post("/non_member_bc")
async def create_non_member_bc(payload: dict, user=Depends(get_current_user)):
    """Create non-member paid BC session"""
    from app.deps import get_location_filter
    
    # Auto-set location_id from user context if not provided
    if not payload.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            payload["location_id"] = location_id
    
    payload["created_by"] = user.get("uid") or user.get("userId") or user.get("id")
    payload["created_at"] = datetime.utcnow().isoformat()
    bc_id = create_doc("non_member_bc", payload)
    return {"id": bc_id}


# ============================================
# SUPPLEMENT ORDER FORM
# ============================================

@router.get("/supplement_orders")
async def get_supplement_orders(status: str = None, user=Depends(get_current_user)):
    """Get supplement orders"""
    from app.deps import get_location_filter
    location_filter = get_location_filter(user)
    where = []
    if status:
        where.append(("status", "==", status))
    if location_filter:
        where.append(("location_id", "==", location_filter))
    return list_docs("supplement_orders", limit=500, where=where if where else None)


@router.post("/supplement_orders")
async def create_supplement_order(payload: dict, user=Depends(get_current_user)):
    """Create supplement order request"""
    from app.deps import get_location_filter
    
    # Auto-set location_id from user context if not provided
    if not payload.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            payload["location_id"] = location_id
    
    payload["ordered_by"] = user.get("uid") or user.get("userId") or user.get("id")
    payload["ordered_at"] = datetime.utcnow().isoformat()
    payload["status"] = "pending"
    order_id = create_doc("supplement_orders", payload)
    return {"id": order_id}


@router.patch("/supplement_orders/{order_id}")
async def update_supplement_order(order_id: str, payload: dict, user=Depends(get_current_user)):
    """Update supplement order status"""
    update_doc("supplement_orders", order_id, payload)
    return {"ok": True}
