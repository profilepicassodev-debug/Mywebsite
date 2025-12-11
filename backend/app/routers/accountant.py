from datetime import datetime, date
from fastapi import APIRouter, Depends
from app.services.supabase import create_doc, get_doc, list_docs, update_doc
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
async def get_approved_leaves(
    status: str = "approved",
    trainer_id: str = None,
    start_date: str = None,
    end_date: str = None,
    user=Depends(get_current_user)
):
    """Get approved leave applications (visible to Accountant after Operations Manager approval)"""
    where = [("status", "==", status)]  # Default to approved leaves
    
    if trainer_id:
        where.append(("trainer_id", "==", trainer_id))
    
    if start_date:
        where.append(("start_date", ">=", start_date))
    
    if end_date:
        where.append(("end_date", "<=", end_date))
    
    leaves = list_docs("trainer_leave", limit=500, where=where)
    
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
    """Get leave statistics for Accountant dashboard"""
    from datetime import datetime, timedelta
    
    all_leaves = list_docs("trainer_leave", limit=5000)
    
    today = datetime.utcnow().date()
    this_month_start = today.replace(day=1)
    next_month_start = (this_month_start + timedelta(days=32)).replace(day=1)
    
    # Filter leaves
    approved_leaves = [l for l in all_leaves if l.get("status") == "approved"]
    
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
        "current_month": len(current_month_leaves),
        "upcoming_30_days": len(upcoming_leaves),
        "recent_approvals": sorted(
            [l for l in approved_leaves if l.get("operations_manager_approved_at")],
            key=lambda x: x.get("operations_manager_approved_at", ""),
            reverse=True
        )[:10]
    }


# ============================================
# DEPARTMENT-WISE SALES REPORT
# ============================================

@router.get("/department_sales_report")
async def get_department_sales_report(month: int = None, year: int = None, user=Depends(get_current_user)):
    """
    Get department-wise sales report:
    - New Memberships
    - Renewals
    - Nutrition Sales (Supplements)
    - Merchandising (T-shirts, Bags, Bottles)
    - PT Sessions
    - Cafe Sales
    - Miscellaneous
    """
    from datetime import datetime
    
    # Default to current month if not specified
    if not month:
        month = datetime.utcnow().month
    if not year:
        year = datetime.utcnow().year
    
    target_month = f"{year}-{month:02d}"
    location_filter = get_location_filter(user)
    
    # Fetch all relevant data
    members = list_docs("members", limit=5000)
    payments = list_docs("payments", limit=5000)
    supplement_sales = list_docs("supplement_sales", limit=5000)
    merchandise_sales = list_docs("merchandise_sales", limit=5000)
    pt_sessions = list_docs("pt_sessions", limit=5000)
    cafe_orders = list_docs("cafe_orders", limit=5000)
    
    # Filter by month
    def filter_by_month(items, date_field="created_at"):
        return [i for i in items if str(i.get(date_field, "")).startswith(target_month)]
    
    monthly_members = filter_by_month(members)
    monthly_payments = filter_by_month(payments)
    monthly_supplements = filter_by_month(supplement_sales, "sold_at")
    monthly_merchandise = filter_by_month(merchandise_sales, "sold_at")
    monthly_pt = filter_by_month(pt_sessions)
    monthly_cafe = filter_by_month(cafe_orders)
    
    # Calculate totals
    new_membership_revenue = sum(
        p.get("amount", 0) for p in monthly_payments 
        if p.get("payment_type") == "new_membership"
    )
    renewal_revenue = sum(
        p.get("amount", 0) for p in monthly_payments 
        if p.get("payment_type") == "renewal"
    )
    nutrition_revenue = sum(s.get("total_price", 0) for s in monthly_supplements)
    merchandise_revenue = sum(s.get("total_amount", 0) for s in monthly_merchandise)
    pt_revenue = sum(p.get("amount", 0) for p in monthly_pt if p.get("paid"))
    cafe_revenue = sum(o.get("total_amount", 0) for o in monthly_cafe)
    
    # Miscellaneous - any payments not categorized above
    categorized_types = {"new_membership", "renewal", "pt", "nutrition", "merchandise", "cafe"}
    misc_revenue = sum(
        p.get("amount", 0) for p in monthly_payments 
        if p.get("payment_type") not in categorized_types
    )
    
    total_revenue = (
        new_membership_revenue + renewal_revenue + nutrition_revenue + 
        merchandise_revenue + pt_revenue + cafe_revenue + misc_revenue
    )
    
    return {
        "month": month,
        "year": year,
        "departments": {
            "new_memberships": {
                "count": len([m for m in monthly_members if m.get("status") == "active"]),
                "revenue": new_membership_revenue
            },
            "renewals": {
                "count": len([p for p in monthly_payments if p.get("payment_type") == "renewal"]),
                "revenue": renewal_revenue
            },
            "nutrition_supplements": {
                "count": len(monthly_supplements),
                "revenue": nutrition_revenue
            },
            "merchandising": {
                "count": len(monthly_merchandise),
                "revenue": merchandise_revenue,
                "breakdown": {
                    "tshirts": sum(1 for s in monthly_merchandise if "tshirt" in str(s.get("product_name", "")).lower()),
                    "bags": sum(1 for s in monthly_merchandise if "bag" in str(s.get("product_name", "")).lower()),
                    "bottles": sum(1 for s in monthly_merchandise if "bottle" in str(s.get("product_name", "")).lower()),
                    "supplements": sum(1 for s in monthly_merchandise if "supplement" in str(s.get("product_name", "")).lower())
                }
            },
            "pt_sessions": {
                "count": len(monthly_pt),
                "revenue": pt_revenue
            },
            "cafe": {
                "orders": len(monthly_cafe),
                "revenue": cafe_revenue
            },
            "miscellaneous": {
                "revenue": misc_revenue
            }
        },
        "total_revenue": total_revenue,
        "generated_at": datetime.utcnow().isoformat()
    }


@router.get("/monthly_sales_sheet")
async def get_monthly_sales_sheet(month: int = None, year: int = None, user=Depends(get_current_user)):
    """Get monthly sales sheet with all transactions"""
    from datetime import datetime
    
    if not month:
        month = datetime.utcnow().month
    if not year:
        year = datetime.utcnow().year
    
    target_month = f"{year}-{month:02d}"
    
    payments = list_docs("payments", limit=10000)
    monthly_payments = [p for p in payments if str(p.get("created_at", "")).startswith(target_month)]
    
    # Group by date
    daily_sales = {}
    for payment in monthly_payments:
        date_str = str(payment.get("created_at", ""))[:10]
        if date_str not in daily_sales:
            daily_sales[date_str] = {
                "date": date_str,
                "transactions": [],
                "total": 0
            }
        daily_sales[date_str]["transactions"].append(payment)
        daily_sales[date_str]["total"] += payment.get("amount", 0)
    
    # Sort by date
    sorted_sales = sorted(daily_sales.values(), key=lambda x: x["date"])
    
    return {
        "month": month,
        "year": year,
        "daily_sales": sorted_sales,
        "total_revenue": sum(d["total"] for d in sorted_sales),
        "total_transactions": sum(len(d["transactions"]) for d in sorted_sales)
    }


# ============================================
# SALARY SHEET
# ============================================

@router.get("/salary_sheet")
async def get_salary_sheet(month: int = None, year: int = None, user=Depends(get_current_user)):
    """Get salary sheet for all staff"""
    from datetime import datetime
    
    if not month:
        month = datetime.utcnow().month
    if not year:
        year = datetime.utcnow().year
    
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    
    staff = list_docs("staff", limit=500, where=where)
    salary_records = list_docs("salary_records", limit=500)
    attendance = list_docs("staff_attendance", limit=5000)
    
    target_month = f"{year}-{month:02d}"
    monthly_attendance = [a for a in attendance if str(a.get("date", "")).startswith(target_month)]
    
    salary_sheet = []
    for s in staff:
        staff_id = s.get("id")
        staff_attendance = [a for a in monthly_attendance if a.get("staff_id") == staff_id]
        salary_record = next((r for r in salary_records if r.get("staff_id") == staff_id), {})
        
        present_days = sum(1 for a in staff_attendance if a.get("status") == "present")
        late_days = sum(1 for a in staff_attendance if a.get("status") == "late")
        absent_days = sum(1 for a in staff_attendance if a.get("status") == "absent")
        
        salary_sheet.append({
            "staff_id": staff_id,
            "name": s.get("name"),
            "department": s.get("department"),
            "role": s.get("role"),
            "base_salary": salary_record.get("base_salary", 0),
            "present_days": present_days,
            "late_days": late_days,
            "absent_days": absent_days,
            "deductions": salary_record.get("deductions", 0),
            "bonuses": salary_record.get("bonuses", 0),
            "net_salary": (
                salary_record.get("base_salary", 0) + 
                salary_record.get("bonuses", 0) - 
                salary_record.get("deductions", 0)
            )
        })
    
    return {
        "month": month,
        "year": year,
        "staff_count": len(salary_sheet),
        "total_payroll": sum(s["net_salary"] for s in salary_sheet),
        "salary_sheet": salary_sheet
    }
