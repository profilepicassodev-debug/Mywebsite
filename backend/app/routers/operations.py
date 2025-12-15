from datetime import datetime, date, timedelta
from fastapi import APIRouter, Depends, HTTPException
from app.services.supabase import create_doc, get_doc, list_docs, update_doc
from app.services.supabase_client import get_client
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/operations", tags=["operations"])


# ============================================
# LEAVE MANAGEMENT
# ============================================

@router.get("/leaves/pending")
async def get_pending_leaves(status: str = "pending", user=Depends(get_current_user)):
    """Get leave applications pending Operations Manager approval"""
    user_role = user.get("role")
    if user_role not in ["operations", "admin", "superadmin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Only operations managers can view pending leaves")
    
    where = [("status", "==", status)]
    leaves = list_docs("trainer_leave", limit=500, where=where)
    
    # Get trainer details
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


@router.get("/leaves/approved")
async def get_approved_leaves(user=Depends(get_current_user)):
    """Get all approved leaves (for operations manager to view)"""
    user_role = user.get("role")
    if user_role not in ["operations", "admin", "superadmin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Only operations managers can view approved leaves")
    
    where = [("status", "==", "approved")]
    leaves = list_docs("trainer_leave", limit=500, where=where)
    
    # Get trainer details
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


# ============================================
# FRONT OFFICE TARGETS (Already exists in front_desk_enhanced.py)
# These endpoints are already implemented at /front_desk/performance/targets
# Front office targets include: enquiries, registrations, conversions, revenue
# ============================================


# ============================================
# BACK OFFICE TARGETS
# ============================================

@router.get("/back_office/targets")
async def get_back_office_targets(
    user_id: str = None,
    period_type: str = "monthly",
    month: int = None,
    year: int = None,
    user=Depends(get_current_user)
):
    """Get back office targets (operations manager can view all, back office users see their own)"""
    supabase = get_client()
    current_user_id = user.get("userId") or user.get("id")
    user_role = user.get("role")
    
    today = datetime.utcnow().date()
    if not year:
        year = today.year
    if not month:
        month = today.month
    
    query = supabase.table("back_office_targets").select("*").eq("target_period", period_type).eq("target_year", year)
    
    # Operations manager can view all, back office users see only their own
    if user_role in ["operations", "admin", "superadmin", "super_admin"]:
        if user_id:
            query = query.eq("user_id", user_id)
    else:
        query = query.eq("user_id", current_user_id)
    
    if period_type in ["monthly", "quarterly", "yearly"]:
        query = query.eq("target_month", month)
    elif period_type == "weekly":
        week_num = today.isocalendar()[1]
        query = query.eq("target_week", week_num)
    
    result = query.execute()
    return result.data if result.data else []


@router.post("/back_office/targets")
async def create_back_office_target(payload: dict, user=Depends(get_current_user)):
    """Create or update back office target (operations manager only)"""
    user_role = user.get("role")
    if user_role not in ["operations", "admin", "superadmin", "super_admin"]:
        raise HTTPException(status_code=403, detail="Only operations managers can set back office targets")
    
    supabase = get_client()
    target_user_id = payload.get("user_id")
    period_type = payload.get("target_period", "monthly")
    target_year = payload.get("target_year")
    target_month = payload.get("target_month")
    target_week = payload.get("target_week")
    
    if not target_user_id or not target_year:
        raise HTTPException(status_code=400, detail="user_id and target_year are required")
    
    current_user_id = user.get("userId") or user.get("id")
    
    # Check if target already exists
    check_query = supabase.table("back_office_targets").select("*").eq("user_id", target_user_id).eq("target_period", period_type).eq("target_year", target_year)
    if period_type in ["monthly", "quarterly", "yearly"]:
        check_query = check_query.eq("target_month", target_month)
    elif period_type == "weekly":
        check_query = check_query.eq("target_week", target_week)
    
    existing = check_query.execute()
    
    target_data = {
        "user_id": target_user_id,
        "target_period": period_type,
        "target_year": target_year,
        "target_month": target_month,
        "target_week": target_week,
        "target_followups": payload.get("target_followups", 0),
        "target_expired_conversions": payload.get("target_expired_conversions", 0),
        "target_revenue": payload.get("target_revenue", 0),
        "created_by": current_user_id,
        "updated_at": datetime.utcnow().isoformat()
    }
    
    if existing.data and len(existing.data) > 0:
        # Update existing
        result = supabase.table("back_office_targets").update(target_data).eq("id", existing.data[0]["id"]).execute()
        return {"id": existing.data[0]["id"], "updated": True}
    else:
        # Create new
        target_data["created_at"] = datetime.utcnow().isoformat()
        result = supabase.table("back_office_targets").insert(target_data).execute()
        return {"id": result.data[0]["id"], "created": True}


@router.get("/back_office/performance")
async def get_back_office_performance(
    user_id: str = None,
    period_type: str = "monthly",
    month: int = None,
    year: int = None,
    week: int = None,
    user=Depends(get_current_user)
):
    """
    Get back office performance stats.
    If user_id is provided and user is admin/operations, return that user's performance.
    If no user_id and user is admin/operations, return all users' performance for their location.
    """
    supabase = get_client()
    current_user_id = user.get("userId") or user.get("id")
    user_role = user.get("role")
    
    today = datetime.utcnow().date()
    if not year:
        year = today.year
    if not month:
        month = today.month
    if not week and period_type == "weekly":
        week = today.isocalendar()[1]
    
    # Check if user is admin/operations manager requesting all users
    is_admin_or_ops = user_role in ["admin", "superadmin", "super_admin", "operations"]
    
    if is_admin_or_ops and not user_id:
        # Admin/Operations: Get all back office users' performance
        location_filter = get_location_filter(user)
        
        # Get all back office users
        back_office_query = supabase.table("users").select("id, name, email, location_id").eq("role", "back_office").eq("is_active", True)
        if location_filter and user_role not in ["superadmin", "super_admin"]:
            back_office_query = back_office_query.eq("location_id", location_filter)
        back_office_result = back_office_query.execute()
        back_office_users = back_office_result.data if back_office_result.data else []
        
        # Calculate period dates
        if period_type == "monthly":
            start_date = date(year, month, 1)
            if month == 12:
                end_date = date(year + 1, 1, 1) - timedelta(days=1)
            else:
                end_date = date(year, month + 1, 1) - timedelta(days=1)
        elif period_type == "weekly":
            days_since_monday = today.weekday()
            start_date = today - timedelta(days=days_since_monday)
            end_date = start_date + timedelta(days=6)
        else:
            start_date = date(year, 1, 1)
            end_date = date(year, 12, 31)
        
        start_date_str = start_date.isoformat()
        end_date_str = end_date.isoformat()
        
        # Get all followups and members for calculation
        followups = list_docs("followups", limit=5000)
        members = list_docs("members", limit=5000)
        payments = list_docs("payments", limit=5000)
        
        all_performance = []
        for bo_user in back_office_users:
            user_id_val = bo_user["id"]
            
            # Get target
            target_query = supabase.table("back_office_targets").select("*").eq("user_id", user_id_val).eq("target_period", period_type).eq("target_year", year)
            if period_type in ["monthly", "quarterly", "yearly"]:
                target_query = target_query.eq("target_month", month)
            elif period_type == "weekly":
                week_num = week or today.isocalendar()[1]
                target_query = target_query.eq("target_week", week_num)
            target_result = target_query.execute()
            target = target_result.data[0] if target_result.data else None
            
            # Calculate performance for this user
            user_followups = [f for f in followups if f.get("created_by") == user_id_val]
            period_followups = [f for f in user_followups if start_date <= datetime.fromisoformat(f.get("created_at", "")[:10]).date() <= end_date]
            followups_completed = len([f for f in period_followups if f.get("status") == "completed"])
            
            expired_members = [m for m in members if m.get("membership_expiry") and datetime.fromisoformat(str(m.get("membership_expiry"))[:10]).date() < today]
            converted_expired = [m for m in expired_members if m.get("created_by") == user_id_val and start_date <= datetime.fromisoformat(m.get("created_at", "")[:10]).date() <= end_date]
            expired_conversions = len(converted_expired)
            
            conversion_payments = [p for p in payments if p.get("member_id") in [m.get("id") for m in converted_expired] and start_date <= datetime.fromisoformat(p.get("created_at", "")[:10]).date() <= end_date]
            total_revenue = sum(float(p.get("amount", 0)) for p in conversion_payments)
            
            conversion_rate = (expired_conversions / len(expired_members) * 100) if expired_members else 0
            
            all_performance.append({
                "user": {
                    "id": user_id_val,
                    "name": bo_user.get("name"),
                    "email": bo_user.get("email")
                },
                "target": target,
                "followups_completed": followups_completed,
                "expired_conversions": expired_conversions,
                "total_revenue": total_revenue,
                "conversion_rate": round(conversion_rate, 2),
                "progress": {
                    "followups": round((followups_completed / target.get("target_followups", 1)) * 100, 2) if target and target.get("target_followups") else 0,
                    "conversions": round((expired_conversions / target.get("target_expired_conversions", 1)) * 100, 2) if target and target.get("target_expired_conversions") else 0,
                    "revenue": round((total_revenue / target.get("target_revenue", 1)) * 100, 2) if target and target.get("target_revenue") else 0
                }
            })
        
        return {
            "period": {
                "type": period_type,
                "month": month,
                "year": year,
                "start": start_date_str,
                "end": end_date_str
            },
            "users_performance": all_performance
        }
    else:
        # Single user performance (back office user or admin viewing specific user)
        query_user_id = user_id if is_admin_or_ops and user_id else current_user_id
        
        # Get target
        target_query = supabase.table("back_office_targets").select("*").eq("user_id", query_user_id).eq("target_period", period_type).eq("target_year", year)
        if period_type in ["monthly", "quarterly", "yearly"]:
            target_query = target_query.eq("target_month", month)
        elif period_type == "weekly":
            week_num = week or today.isocalendar()[1]
            target_query = target_query.eq("target_week", week_num)
        
        target_result = target_query.execute()
        target = target_result.data[0] if target_result.data else None
        
        # Calculate period dates
        if period_type == "monthly":
            start_date = date(year, month, 1)
            if month == 12:
                end_date = date(year + 1, 1, 1) - timedelta(days=1)
            else:
                end_date = date(year, month + 1, 1) - timedelta(days=1)
        elif period_type == "weekly":
            days_since_monday = today.weekday()
            start_date = today - timedelta(days=days_since_monday)
            end_date = start_date + timedelta(days=6)
        else:
            start_date = date(year, 1, 1)
            end_date = date(year, 12, 31)
        
        # Get followups completed
        followups = list_docs("followups", limit=5000)
        user_followups = [f for f in followups if f.get("created_by") == query_user_id]
        period_followups = [f for f in user_followups if start_date <= datetime.fromisoformat(f.get("created_at", "")[:10]).date() <= end_date]
        followups_completed = len([f for f in period_followups if f.get("status") == "completed"])
        
        # Get expired membership conversions
        members = list_docs("members", limit=5000)
        expired_members = [m for m in members if m.get("membership_expiry") and datetime.fromisoformat(str(m.get("membership_expiry"))[:10]).date() < today]
        converted_expired = [m for m in expired_members if m.get("created_by") == query_user_id and start_date <= datetime.fromisoformat(m.get("created_at", "")[:10]).date() <= end_date]
        expired_conversions = len(converted_expired)
        
        # Calculate revenue from conversions
        payments = list_docs("payments", limit=5000)
        conversion_payments = [p for p in payments if p.get("member_id") in [m.get("id") for m in converted_expired] and start_date <= datetime.fromisoformat(p.get("created_at", "")[:10]).date() <= end_date]
        total_revenue = sum(float(p.get("amount", 0)) for p in conversion_payments)
        
        conversion_rate = (expired_conversions / len(expired_members) * 100) if expired_members else 0
        
        return {
            "user_id": query_user_id,
            "period_type": period_type,
            "target": target,
            "followups_completed": followups_completed,
            "expired_conversions": expired_conversions,
            "total_revenue": total_revenue,
            "conversion_rate": round(conversion_rate, 2),
            "progress": {
                "followups": round((followups_completed / target.get("target_followups", 1)) * 100, 2) if target and target.get("target_followups") else 0,
                "conversions": round((expired_conversions / target.get("target_expired_conversions", 1)) * 100, 2) if target and target.get("target_expired_conversions") else 0,
                "revenue": round((total_revenue / target.get("target_revenue", 1)) * 100, 2) if target and target.get("target_revenue") else 0
            }
        }


# ============================================
# SALES MANAGEMENT (Moved from accountant)
# ============================================

@router.get("/monthly_sales")
async def get_monthly_sales(month: int = None, year: int = None, user=Depends(get_current_user)):
    """Get monthly sales sheet"""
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


@router.get("/merchandise/items")
async def get_merchandise_items(user=Depends(get_current_user)):
    """Get merchandise items"""
    return list_docs("merchandise", limit=500)


@router.post("/merchandise/items")
async def create_merchandise_item(payload: dict, user=Depends(get_current_user)):
    """Create merchandise item"""
    payload["created_at"] = datetime.utcnow().isoformat()
    product_id = create_doc("merchandise", payload)
    return {"id": product_id}


@router.get("/merchandise/sales")
async def get_merchandise_sales(dateFrom: str = None, dateTo: str = None, user=Depends(get_current_user)):
    """Get merchandise sales"""
    where = []
    if dateFrom:
        where.append(("sold_at", ">=", dateFrom))
    if dateTo:
        where.append(("sold_at", "<=", dateTo))
    return list_docs("merchandise_sales", limit=500, where=where or None)


@router.post("/merchandise/sales")
async def create_merchandise_sale(payload: dict, user=Depends(get_current_user)):
    """Record merchandise sale"""
    payload["sold_at"] = datetime.utcnow().isoformat()
    sale_id = create_doc("merchandise_sales", payload)
    return {"id": sale_id}


@router.get("/sales")
async def get_sales(dateFrom: str = None, dateTo: str = None, saleType: str = None, user=Depends(get_current_user)):
    """Get sales tracking"""
    where = []
    if dateFrom:
        where.append(("sale_date", ">=", dateFrom))
    if dateTo:
        where.append(("sale_date", "<=", dateTo))
    if saleType:
        where.append(("sale_type", "==", saleType))
    return list_docs("sales", limit=500, where=where or None)


@router.post("/sales")
async def create_sale(payload: dict, user=Depends(get_current_user)):
    """Record sale"""
    payload["created_at"] = datetime.utcnow().isoformat()
    sale_id = create_doc("sales", payload)
    return {"id": sale_id}


@router.get("/department_sales_report")
async def get_department_sales_report(month: int = None, year: int = None, user=Depends(get_current_user)):
    """Get department-wise sales report"""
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

