from datetime import datetime
from io import StringIO
import csv
from fastapi import APIRouter, Depends
from app.models.schemas import ReportFilter
from app.services.firestore import list_docs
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
    # Apply location filter (unless superadmin)
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    logs = list_docs("attendance", limit=10000, where=where)
    checkins = [l for l in logs if l.get("type") == "checkin"]
    return {"summary": {"checkins": len(checkins)}, "generated_at": datetime.utcnow().isoformat()}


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


