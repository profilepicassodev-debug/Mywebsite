from datetime import datetime, date
from fastapi import APIRouter, Depends, HTTPException
from app.models.schemas import CafeMenu, CafeStock, StaffAttendance, CafeOrder
from app.services.supabase import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/cafe", tags=["cafe"])


@router.get("/menu")
async def get_menu(visible_only: bool = False, user=Depends(get_current_user)):
    """Get cafe menu items"""
    where = []
    if visible_only:
        where.append(("visible", "==", True))
    location_filter = get_location_filter(user)
    if location_filter:
        where.append(("location_id", "==", location_filter))
    return list_docs("cafe_menu", limit=500, where=where or None)


@router.post("/menu")
async def create_menu_item(payload: CafeMenu, user=Depends(get_current_user)):
    """Create new menu item"""
    data = payload.model_dump()
    # Set location_id from user context if not provided
    if not data.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            data["location_id"] = location_id
        elif user.get("role") != "superadmin":
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    data.update({"created_at": datetime.utcnow().isoformat()})
    menu_id = create_doc("cafe_menu", data)
    return {"id": menu_id}


@router.patch("/menu/{menu_id}")
async def update_menu_item(menu_id: str, payload: dict, user=Depends(get_current_user)):
    """Update menu item visibility and details"""
    update_doc("cafe_menu", menu_id, payload)
    return {"ok": True}


@router.delete("/menu/{menu_id}")
async def delete_menu_item(menu_id: str, user=Depends(get_current_user)):
    """Delete menu item"""
    delete_doc("cafe_menu", menu_id)
    return {"ok": True}


@router.get("/staff_attendance")
async def get_staff_attendance(date_filter: str = None, location_id: str = None, user=Depends(get_current_user)):
    """Get cafe staff attendance"""
    location_filter = get_location_filter(user)
    where = []
    if date_filter:
        where.append(("date", "==", date_filter))
    # Use explicit location_id if provided, otherwise use user's location
    location_to_filter = location_id or location_filter
    if location_to_filter:
        where.append(("location_id", "==", location_to_filter))
    return list_docs("cafe_staff_attendance", limit=500, where=where if where else None)


@router.post("/staff_attendance")
async def mark_staff_attendance(payload: StaffAttendance, user=Depends(get_current_user)):
    """Mark cafe staff attendance"""
    data = payload.model_dump()
    # Set location_id from user context if not provided
    if not data.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            data["location_id"] = location_id
        elif user.get("role") != "superadmin":
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    attendance_id = create_doc("cafe_staff_attendance", data)
    return {"id": attendance_id}


@router.get("/stock")
async def get_stock(low_stock: bool = False, user=Depends(get_current_user)):
    """Get cafe stock items"""
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    stock_items = list_docs("cafe_stock", limit=500, where=where)
    if low_stock:
        stock_items = [s for s in stock_items if s.get("quantity", 0) <= s.get("reorder_level", 0)]
    return stock_items


@router.post("/stock")
async def add_stock(payload: CafeStock, user=Depends(get_current_user)):
    """Add stock item"""
    data = payload.model_dump()
    data.update({"last_updated": datetime.utcnow().isoformat()})
    stock_id = create_doc("cafe_stock", data)
    return {"id": stock_id}


@router.patch("/stock/{stock_id}")
async def update_stock(stock_id: str, payload: dict, user=Depends(get_current_user)):
    """Update stock item"""
    payload["last_updated"] = datetime.utcnow().isoformat()
    update_doc("cafe_stock", stock_id, payload)
    return {"ok": True}


@router.post("/stock/checkout")
async def checkout_stock(stock_id: str, quantity: int, user=Depends(get_current_user)):
    """Checkout stock item"""
    stock = get_doc("cafe_stock", stock_id)
    if not stock:
        raise HTTPException(status_code=404, detail="Stock item not found")
    
    current_qty = stock.get("quantity", 0)
    if current_qty < quantity:
        raise HTTPException(status_code=400, detail="Insufficient stock")
    
    new_qty = current_qty - quantity
    update_doc("cafe_stock", stock_id, {
        "quantity": new_qty,
        "last_updated": datetime.utcnow().isoformat()
    })
    
    # Log checkout
    create_doc("cafe_stock_checkouts", {
        "stock_id": stock_id,
        "quantity": quantity,
        "checked_out_by": user.get("uid"),
        "timestamp": datetime.utcnow().isoformat()
    })
    
    return {"ok": True, "new_quantity": new_qty}


@router.get("/orders")
async def get_orders(status: str = None, user=Depends(get_current_user)):
    """Get cafe orders"""
    where = []
    if status:
        where.append(("status", "==", status))
    location_filter = get_location_filter(user)
    if location_filter:
        where.append(("location_id", "==", location_filter))
    return list_docs("cafe_orders", limit=500, where=where or None)


@router.post("/orders")
async def create_order(payload: CafeOrder, user=Depends(get_current_user)):
    """Create cafe order"""
    data = payload.model_dump()
    # Set location_id from user context if not provided
    if not data.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            data["location_id"] = location_id
        elif user.get("role") != "superadmin":
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    data.update({"created_at": datetime.utcnow().isoformat()})
    order_id = create_doc("cafe_orders", data)
    return {"id": order_id}


@router.patch("/orders/{order_id}")
async def update_order(order_id: str, payload: dict, user=Depends(get_current_user)):
    """Update order status"""
    update_doc("cafe_orders", order_id, payload)
    return {"ok": True}


@router.get("/audit/monthly")
async def monthly_audit(month: int, year: int, user=Depends(get_current_user)):
    """Get monthly audit report"""
    orders = list_docs("cafe_orders", limit=5000)
    checkouts = list_docs("cafe_stock_checkouts", limit=5000)
    
    # Filter by month/year
    target_month = f"{year}-{month:02d}"
    monthly_orders = [o for o in orders if o.get("created_at", "").startswith(target_month)]
    monthly_checkouts = [c for c in checkouts if c.get("timestamp", "").startswith(target_month)]
    
    total_revenue = sum(o.get("total_amount", 0) for o in monthly_orders)
    total_orders = len(monthly_orders)
    
    return {
        "month": month,
        "year": year,
        "total_orders": total_orders,
        "total_revenue": total_revenue,
        "stock_checkouts": len(monthly_checkouts),
        "generated_at": datetime.utcnow().isoformat()
    }

@router.get("/asset_checklist")
async def get_asset_checklist(location_id: str = None, user=Depends(get_current_user)):
    """Get cafe asset checklist"""
    location_filter = get_location_filter(user)
    where = []
    # Use explicit location_id if provided, otherwise use user's location
    location_to_filter = location_id or location_filter
    if location_to_filter:
        where.append(("location_id", "==", location_to_filter))
    return list_docs("cafe_asset_checklist", limit=500, where=where if where else None)

@router.post("/asset_checklist")
async def create_asset_checklist(payload: dict, user=Depends(get_current_user)):
    """Create cafe asset checklist"""
    # Set location_id from user context if not provided
    if not payload.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            payload["location_id"] = location_id
        elif user.get("role") != "superadmin":
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    payload["created_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    checklist_id = create_doc("cafe_asset_checklist", payload)
    return {"id": checklist_id}

@router.get("/monthly_audit")
async def get_monthly_audits(month: int = None, year: int = None, location_id: str = None, user=Depends(get_current_user)):
    """Get monthly audit records"""
    location_filter = get_location_filter(user)
    where = []
    # Use explicit location_id if provided, otherwise use user's location
    location_to_filter = location_id or location_filter
    if location_to_filter:
        where.append(("location_id", "==", location_to_filter))
    audits = list_docs("cafe_monthly_audits", limit=500, where=where if where else None)
    if month and year:
        audits = [a for a in audits if a.get("audit_month") == month and a.get("audit_year") == year]
    return audits

@router.post("/monthly_audit")
async def create_monthly_audit(payload: dict, user=Depends(get_current_user)):
    """Create monthly audit record"""
    # Set location_id from user context if not provided
    if not payload.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            payload["location_id"] = location_id
        elif user.get("role") != "superadmin":
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    payload["audited_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    audit_id = create_doc("cafe_monthly_audits", payload)
    return {"id": audit_id}


# ============================================
# MEMBER NUTRITION PLAN VISIBILITY
# ============================================

@router.get("/member_nutrition_plans")
async def get_member_nutrition_plans(member_id: str = None, user=Depends(get_current_user)):
    """
    Get member nutrition plans visible to cafe staff
    Every member's nutrition plan should be visible to cafe app
    """
    where = []
    if member_id:
        where.append(("member_id", "==", member_id))
    where.append(("status", "in", ["active", "approved"]))
    
    plans = list_docs("nutrition_plans", limit=500, where=where if len(where) > 1 else [where[0]] if where else None)
    
    # Format for cafe display
    cafe_plans = []
    for plan in plans:
        cafe_plans.append({
            "member_id": plan.get("member_id"),
            "plan_type": plan.get("plan_type"),
            "meals": plan.get("meals", []),
            "dietary_restrictions": plan.get("dietary_restrictions", []),
            "allergies": plan.get("allergies", []),
            "calories_target": plan.get("calories_target"),
            "protein_target": plan.get("protein_target"),
            "start_date": plan.get("start_date"),
            "end_date": plan.get("end_date"),
            "special_instructions": plan.get("special_instructions")
        })
    
    return cafe_plans


@router.get("/member_nutrition_plan/{member_id}")
async def get_member_nutrition_plan_detail(member_id: str, user=Depends(get_current_user)):
    """Get specific member's active nutrition plan for cafe reference"""
    plans = list_docs("nutrition_plans", limit=1, where=[
        ("member_id", "==", member_id),
        ("status", "==", "active")
    ])
    
    if not plans:
        return {"message": "No active nutrition plan found", "member_id": member_id}
    
    plan = plans[0]
    
    # Get member details
    member = get_doc("members", member_id)
    
    return {
        "member": {
            "id": member_id,
            "name": member.get("name") if member else "Unknown",
            "photo_url": member.get("photo_url") if member else None
        },
        "nutrition_plan": {
            "plan_type": plan.get("plan_type"),
            "meals": plan.get("meals", []),
            "dietary_restrictions": plan.get("dietary_restrictions", []),
            "allergies": plan.get("allergies", []),
            "calories_target": plan.get("calories_target"),
            "protein_target": plan.get("protein_target"),
            "carbs_target": plan.get("carbs_target"),
            "fat_target": plan.get("fat_target"),
            "special_instructions": plan.get("special_instructions"),
            "approved_foods": plan.get("approved_foods", []),
            "restricted_foods": plan.get("restricted_foods", [])
        }
    }


# ============================================
# STAFF SHIFT TIMINGS
# ============================================

@router.get("/staff_shift_timings")
async def get_staff_shift_timings(user=Depends(get_current_user)):
    """Get cafe staff shift timings"""
    location_filter = get_location_filter(user)
    where = [("department", "==", "cafe")]
    if location_filter:
        where.append(("location_id", "==", location_filter))
    
    staff = list_docs("staff", limit=100, where=where)
    shift_timings = []
    
    for s in staff:
        shift_timings.append({
            "staff_id": s.get("id"),
            "name": s.get("name"),
            "shift_start": s.get("shift_start"),
            "shift_end": s.get("shift_end"),
            "working_days": s.get("working_days", [])
        })
    
    return shift_timings


@router.post("/staff_shift_timings")
async def update_staff_shift_timing(payload: dict, user=Depends(get_current_user)):
    """Update cafe staff shift timing"""
    staff_id = payload.get("staff_id")
    update_doc("staff", staff_id, {
        "shift_start": payload.get("shift_start"),
        "shift_end": payload.get("shift_end"),
        "working_days": payload.get("working_days")
    })
    return {"ok": True}


# ============================================
# STOCK TAKING
# ============================================

@router.get("/stock_taking")
async def get_stock_taking_records(user=Depends(get_current_user)):
    """Get stock taking records"""
    return list_docs("cafe_stock_taking", limit=500)


@router.post("/stock_taking")
async def create_stock_taking(payload: dict, user=Depends(get_current_user)):
    """Create stock taking record"""
    payload["taken_by"] = user.get("uid")
    payload["taken_at"] = datetime.utcnow().isoformat()
    record_id = create_doc("cafe_stock_taking", payload)
    return {"id": record_id}
