from datetime import datetime, timedelta
from io import StringIO
import csv
from fastapi import APIRouter, Depends, Query
from app.models.schemas import ReportFilter
from app.services.supabase import list_docs
from app.services.supabase_client import get_client
from app.deps import get_current_user, get_location_filter
from fastapi.responses import StreamingResponse


router = APIRouter(prefix="/reports", tags=["reports"])


@router.get("/membership")
async def membership_report(
    dateFrom: str = Query(None, alias="dateFrom"),
    dateTo: str = Query(None, alias="dateTo"),
    user=Depends(get_current_user)
):
    """Get membership report"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    # Get all members
    members_query = supabase.table("members").select("id, first_name, last_name, email, phone, membership_status, status, membership_plan, start_date, end_date, created_at, location_id")
    if location_filter:
        members_query = members_query.eq("location_id", location_filter)
    members_result = members_query.execute()
    members = members_result.data or []
    
    # Filter by date range if provided
    if dateFrom or dateTo:
        filtered_members = []
        for m in members:
            created_at = m.get("created_at")
            if created_at:
                try:
                    if 'T' in created_at or '+' in created_at:
                        member_date = datetime.fromisoformat(created_at.replace('Z', '+00:00'))
                    else:
                        member_date = datetime.strptime(created_at, "%Y-%m-%d")
                    
                    if dateFrom:
                        start_date = datetime.strptime(dateFrom, "%Y-%m-%d") if 'T' not in dateFrom else datetime.fromisoformat(dateFrom.replace('Z', '+00:00'))
                        if member_date < start_date:
                            continue
                    
                    if dateTo:
                        end_date = datetime.strptime(dateTo, "%Y-%m-%d") if 'T' not in dateTo else datetime.fromisoformat(dateTo.replace('Z', '+00:00'))
                        end_date = end_date.replace(hour=23, minute=59, second=59)
                        if member_date > end_date:
                            continue
                    
                    filtered_members.append(m)
                except:
                    filtered_members.append(m)
        members = filtered_members
    
    total = len(members)
    active = sum(1 for m in members if (m.get("membership_status") == "active" or m.get("status") == "active"))
    frozen = sum(1 for m in members if (m.get("membership_status") == "frozen" or m.get("status") == "frozen"))
    expired = sum(1 for m in members if (m.get("membership_status") == "expired" or m.get("status") == "expired"))
    
    return {
        "summary": {"total": total, "active": active, "frozen": frozen, "expired": expired},
        "members": members[:100],  # Limit to first 100 for response size
        "generated_at": datetime.utcnow().isoformat()
    }


@router.get("/attendance")
async def attendance_report(
    dateFrom: str = Query(None, alias="dateFrom"),
    dateTo: str = Query(None, alias="dateTo"),
    user=Depends(get_current_user)
):
    """Get attendance report using eSSL data"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    if dateFrom:
        if 'T' in dateFrom or '+' in dateFrom:
            date_from = datetime.fromisoformat(dateFrom.replace('Z', '+00:00')).date().isoformat()
        else:
            date_from = dateFrom
    else:
        date_from = (datetime.utcnow() - timedelta(days=30)).date().isoformat()
    
    if dateTo:
        if 'T' in dateTo or '+' in dateTo:
            date_to = datetime.fromisoformat(dateTo.replace('Z', '+00:00')).date().isoformat()
        else:
            date_to = dateTo
    else:
        date_to = datetime.utcnow().date().isoformat()
    
    # Get attendance records with eSSL data
    query = supabase.table("attendance").select("id, check_in, essl_transactions(log_date_time, transaction_mode)").gte("check_in", f"{date_from} 00:00:00").lte("check_in", f"{date_to} 23:59:59")
    
    if location_filter:
        query = query.eq("location_id", location_filter)
    
    result = query.execute()
    attendance_records = result.data if result.data else []
    
    # Calculate stats
    total_checkins = len(attendance_records)
    
    # Calculate average daily attendance
    days = (datetime.fromisoformat(date_to) - datetime.fromisoformat(date_from)).days + 1
    average_daily = total_checkins / days if days > 0 else 0
    
    # Calculate peak hours (simplified - count by hour)
    hour_counts = {}
    for record in attendance_records:
        if record.get("check_in"):
            hour = datetime.fromisoformat(record["check_in"].replace("Z", "+00:00")).hour
            hour_counts[hour] = hour_counts.get(hour, 0) + 1
    
    peak_hours = sorted(hour_counts.items(), key=lambda x: x[1], reverse=True)[:3]
    peak_hours_list = [{"hour": h, "count": c} for h, c in peak_hours]
    
    # Member attendance summary
    member_attendance = {}
    for record in attendance_records:
        member_id = record.get("member_id")
        if member_id:
            if member_id not in member_attendance:
                member_attendance[member_id] = 0
            member_attendance[member_id] += 1
    
    member_attendance_list = [{"member_id": mid, "checkins": count} for mid, count in member_attendance.items()]
    
    return {
        "totalCheckIns": total_checkins,
        "total_check_ins": total_checkins,
        "averageDailyAttendance": round(average_daily, 1),
        "average_daily_attendance": round(average_daily, 1),
        "peakHours": peak_hours_list,
        "peak_hours": peak_hours_list,
        "memberAttendance": member_attendance_list,
        "member_attendance": member_attendance_list,
        "generated_at": datetime.utcnow().isoformat()
    }


@router.get("/export/memberships.csv")
async def export_memberships_csv(user=Depends(get_current_user)):
    # Apply location filter (unless superadmin)
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    members = list_docs("members", limit=5000, where=where)
    headers = ["id", "name", "phone", "email", "membership_type", "status", "start_date"]
    buf = StringIO()
    writer = csv.DictWriter(buf, fieldnames=headers)
    writer.writeheader()
    for m in members:
        writer.writerow({k: m.get(k, "") for k in headers})
    buf.seek(0)
    return StreamingResponse(buf, media_type="text/csv", headers={"Content-Disposition": "attachment; filename=memberships.csv"})


@router.get("/export/bookings.csv")
async def export_bookings_csv(user=Depends(get_current_user)):
    # Apply location filter (unless superadmin)
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    bookings = list_docs("bookings", limit=5000, where=where)
    headers = ["id", "member_id", "service", "start_time", "end_time", "status", "staff_id"]
    buf = StringIO()
    writer = csv.DictWriter(buf, fieldnames=headers)
    writer.writeheader()
    for b in bookings:
        writer.writerow({k: b.get(k, "") for k in headers})
    buf.seek(0)
    return StreamingResponse(buf, media_type="text/csv", headers={"Content-Disposition": "attachment; filename=bookings.csv"})


@router.get("/export/attendance.csv")
async def export_attendance_csv(user=Depends(get_current_user)):
    # Apply location filter (unless superadmin)
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    logs = list_docs("attendance", limit=20000, where=where)
    headers = ["id", "member_id", "ts", "type"]
    buf = StringIO()
    writer = csv.DictWriter(buf, fieldnames=headers)
    writer.writeheader()
    for l in logs:
        writer.writerow({k: l.get(k, "") for k in headers})
    buf.seek(0)
    return StreamingResponse(buf, media_type="text/csv", headers={"Content-Disposition": "attachment; filename=attendance.csv"})


@router.get("/financial")
async def financial_report(
    dateFrom: str = Query(None, alias="dateFrom"),
    dateTo: str = Query(None, alias="dateTo"),
    user=Depends(get_current_user)
):
    """Get financial report with revenue, expenses, and profit"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    # Parse dates or use defaults
    try:
        if dateFrom:
            if 'T' in dateFrom or '+' in dateFrom:
                start_date = datetime.fromisoformat(dateFrom.replace('Z', '+00:00'))
            else:
                start_date = datetime.strptime(dateFrom, "%Y-%m-%d")
        else:
            start_date = datetime.utcnow() - timedelta(days=30)
        
        if dateTo:
            if 'T' in dateTo or '+' in dateTo:
                end_date = datetime.fromisoformat(dateTo.replace('Z', '+00:00'))
            else:
                end_date = datetime.strptime(dateTo, "%Y-%m-%d")
            end_date = end_date.replace(hour=23, minute=59, second=59)
        else:
            end_date = datetime.utcnow()
    except Exception as e:
        start_date = datetime.utcnow() - timedelta(days=30)
        end_date = datetime.utcnow()
    
    start_iso = start_date.isoformat()
    end_iso = end_date.isoformat()
    
    # Revenue from payments
    payments_query = supabase.table("payments").select("amount, payment_type, payment_date").gte("payment_date", start_iso).lte("payment_date", end_iso)
    if location_filter:
        payments_query = payments_query.eq("location_id", location_filter)
    payments_result = payments_query.execute()
    payments = payments_result.data or []
    
    total_revenue = sum(float(p.get("amount") or 0) for p in payments)
    
    # Revenue by type
    revenue_by_type = {}
    for p in payments:
        ptype = p.get("payment_type") or "other"
        revenue_by_type[ptype] = revenue_by_type.get(ptype, 0) + float(p.get("amount") or 0)
    
    # Expenses
    expenses_query = supabase.table("expenses").select("amount, category, expense_date").gte("expense_date", start_iso).lte("expense_date", end_iso)
    if location_filter:
        expenses_query = expenses_query.eq("location_id", location_filter)
    expenses_result = expenses_query.execute()
    expenses = expenses_result.data or []
    
    total_expenses = sum(float(e.get("amount") or 0) for e in expenses)
    
    # Expenses by category
    expenses_by_category = {}
    for e in expenses:
        category = e.get("category") or "other"
        expenses_by_category[category] = expenses_by_category.get(category, 0) + float(e.get("amount") or 0)
    
    net_profit = total_revenue - total_expenses
    profit_margin = (net_profit / total_revenue * 100) if total_revenue > 0 else 0
    
    return {
        "totalRevenue": total_revenue,
        "total_revenue": total_revenue,
        "totalExpenses": total_expenses,
        "total_expenses": total_expenses,
        "netProfit": net_profit,
        "net_profit": net_profit,
        "profitMargin": round(profit_margin, 2),
        "profit_margin": round(profit_margin, 2),
        "revenueByType": revenue_by_type,
        "revenue_by_type": revenue_by_type,
        "expensesByCategory": expenses_by_category,
        "expenses_by_category": expenses_by_category,
        "dateFrom": start_date.date().isoformat(),
        "dateTo": end_date.date().isoformat(),
        "generated_at": datetime.utcnow().isoformat()
    }


