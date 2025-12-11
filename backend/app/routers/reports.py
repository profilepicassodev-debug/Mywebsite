from datetime import datetime, timedelta
from io import StringIO
import csv
from fastapi import APIRouter, Depends
from app.models.schemas import ReportFilter
from app.services.supabase import list_docs
from app.services.supabase_client import get_client
from app.deps import get_current_user, get_location_filter
from fastapi.responses import StreamingResponse


router = APIRouter(prefix="/reports", tags=["reports"])


@router.post("/membership")
async def membership_report(filters: ReportFilter, user=Depends(get_current_user)):
    # Apply location filter (unless superadmin)
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    members = list_docs("members", limit=2000, where=where)
    total = len(members)
    active = sum(1 for m in members if m.get("status") == "active")
    frozen = sum(1 for m in members if m.get("status") == "frozen")
    expired = sum(1 for m in members if m.get("status") == "expired")
    return {"summary": {"total": total, "active": active, "frozen": frozen, "expired": expired}, "generated_at": datetime.utcnow().isoformat()}


@router.post("/attendance")
async def attendance_report(filters: ReportFilter, user=Depends(get_current_user)):
    """Get attendance report using eSSL data"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    date_from = filters.dateFrom if hasattr(filters, 'dateFrom') and filters.dateFrom else (datetime.utcnow() - timedelta(days=30)).date().isoformat()
    date_to = filters.dateTo if hasattr(filters, 'dateTo') and filters.dateTo else datetime.utcnow().date().isoformat()
    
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


