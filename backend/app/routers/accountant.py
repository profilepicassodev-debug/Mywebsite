from datetime import datetime, date
from fastapi import APIRouter, Depends
from app.services.firestore import create_doc, get_doc, list_docs, update_doc
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/accountant", tags=["accountant"])


@router.get("/pt_sessions")
async def get_pt_sessions(user=Depends(get_current_user)):
    """Get PT sessions/slots"""
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("pt_sessions", limit=500, where=where)


@router.post("/pt_sessions")
async def create_pt_session(payload: dict, user=Depends(get_current_user)):
    """Create PT session"""
    payload["created_at"] = datetime.utcnow().isoformat()
    session_id = create_doc("pt_sessions", payload)
    return {"id": session_id}


@router.get("/staff_attendance")
async def get_staff_attendance(date_filter: str = None, user=Depends(get_current_user)):
    """Get staff attendance"""
    where = []
    if date_filter:
        where.append(("date", "==", date_filter))
    location_filter = get_location_filter(user)
    if location_filter:
        where.append(("location_id", "==", location_filter))
    return list_docs("staff_attendance", limit=500, where=where or None)


@router.post("/staff_attendance")
async def mark_staff_attendance(payload: dict, user=Depends(get_current_user)):
    """Mark staff attendance"""
    attendance_id = create_doc("staff_attendance", payload)
    return {"id": attendance_id}


@router.get("/appointments")
async def get_appointments(user=Depends(get_current_user)):
    """Get appointments"""
    return list_docs("appointments", limit=500)


@router.post("/appointments")
async def create_appointment(payload: dict, user=Depends(get_current_user)):
    """Create appointment"""
    payload["created_at"] = datetime.utcnow().isoformat()
    appointment_id = create_doc("appointments", payload)
    return {"id": appointment_id}


@router.get("/gym_checklist")
async def get_gym_checklist(user=Depends(get_current_user)):
    """Get gym checklist"""
    return list_docs("gym_checklists", limit=500)


@router.post("/gym_checklist")
async def create_gym_checklist(payload: dict, user=Depends(get_current_user)):
    """Create gym checklist"""
    payload["created_at"] = datetime.utcnow().isoformat()
    checklist_id = create_doc("gym_checklists", payload)
    return {"id": checklist_id}


@router.get("/gym_stock")
async def get_gym_stock(user=Depends(get_current_user)):
    """Get gym stock and equipment"""
    return list_docs("gym_stock", limit=500)


@router.post("/gym_stock")
async def add_gym_stock(payload: dict, user=Depends(get_current_user)):
    """Add gym stock/equipment"""
    payload["added_at"] = datetime.utcnow().isoformat()
    stock_id = create_doc("gym_stock", payload)
    return {"id": stock_id}


@router.patch("/gym_stock/{stock_id}")
async def update_gym_stock(stock_id: str, payload: dict, user=Depends(get_current_user)):
    """Update gym stock"""
    update_doc("gym_stock", stock_id, payload)
    return {"ok": True}


@router.get("/expenses")
async def get_expenses(category: str = None, user=Depends(get_current_user)):
    """Get expenses"""
    where = [("category", "==", category)] if category else None
    return list_docs("expenses", limit=500, where=where)


@router.post("/expenses")
async def create_expense(payload: dict, user=Depends(get_current_user)):
    """Create expense entry"""
    payload["created_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    expense_id = create_doc("expenses", payload)
    return {"id": expense_id}


@router.post("/cash_handover")
async def cash_handover(payload: dict, user=Depends(get_current_user)):
    """Record cash handover"""
    payload["handed_over_by"] = user.get("uid")
    payload["timestamp"] = datetime.utcnow().isoformat()
    handover_id = create_doc("cash_handovers", payload)
    return {"id": handover_id}


@router.get("/cash_handover")
async def get_cash_handovers(user=Depends(get_current_user)):
    """Get cash handover records"""
    return list_docs("cash_handovers", limit=500)


@router.get("/monthly_cashbook")
async def get_monthly_cashbook(month: int, year: int, user=Depends(get_current_user)):
    """Get monthly cash book"""
    target_month = f"{year}-{month:02d}"
    handovers = list_docs("cash_handovers", limit=5000)
    expenses = list_docs("expenses", limit=5000)
    
    monthly_handovers = [h for h in handovers if h.get("timestamp", "").startswith(target_month)]
    monthly_expenses = [e for e in expenses if e.get("created_at", "").startswith(target_month)]
    
    total_cash_in = sum(h.get("amount", 0) for h in monthly_handovers)
    total_expenses = sum(e.get("amount", 0) for e in monthly_expenses)
    
    return {
        "month": month,
        "year": year,
        "total_cash_in": total_cash_in,
        "total_expenses": total_expenses,
        "balance": total_cash_in - total_expenses,
        "handovers": monthly_handovers,
        "expenses": monthly_expenses
    }


@router.get("/membership_rates")
async def get_membership_rates(user=Depends(get_current_user)):
    """Get membership rates"""
    return list_docs("membership_rates", limit=100)


@router.post("/membership_rates")
async def create_membership_rate(payload: dict, user=Depends(get_current_user)):
    """Create/update membership rate"""
    payload["updated_at"] = datetime.utcnow().isoformat()
    rate_id = create_doc("membership_rates", payload)
    return {"id": rate_id}


@router.get("/reports")
async def get_accountant_reports(report_type: str = None, user=Depends(get_current_user)):
    """Get miscellaneous reports"""
    if report_type == "revenue":
        # Revenue report
        members = list_docs("members", limit=5000)
        total_revenue = sum(m.get("membership_fee", 0) for m in members)
        return {"type": "revenue", "total": total_revenue}
    
    elif report_type == "expenses":
        # Expenses report
        expenses = list_docs("expenses", limit=5000)
        total_expenses = sum(e.get("amount", 0) for e in expenses)
        return {"type": "expenses", "total": total_expenses}
    
    return {"message": "Specify report_type: revenue, expenses"}

@router.get("/leaves")
async def get_all_leaves(status: str = None, user=Depends(get_current_user)):
    """Get all leave applications (for accountant to view)"""
    where = [("status", "==", status)] if status else None
    return list_docs("trainer_leave", limit=500, where=where)
