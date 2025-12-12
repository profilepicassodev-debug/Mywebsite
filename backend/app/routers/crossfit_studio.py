"""
CrossFit & Spinning Studio Module
Reporting Manager: Muzaffer (configurable per gym)

Handles:
- CrossFit classes scheduling
- Spinning/cycling sessions
- Equipment maintenance
- Instructor management
- Class bookings
- Studio-specific reports
"""

from datetime import datetime, date, timedelta
from typing import Optional, List
from fastapi import APIRouter, Depends, HTTPException, Query
from pydantic import BaseModel
from app.services.supabase import create_doc, list_docs, update_doc, delete_doc, get_doc
from app.deps import get_current_user
from app.utils.location_filter import get_location_filter

router = APIRouter(prefix="/crossfit_studio", tags=["crossfit_studio"])


# ==================== PYDANTIC MODELS ====================

class ClassSession(BaseModel):
    class_name: str  # e.g., "CrossFit WOD", "Spinning Advanced", "HIIT"
    class_type: str  # crossfit, spinning, hiit, functional
    instructor_id: str
    session_date: str
    start_time: str
    end_time: str
    max_capacity: int = 20
    difficulty_level: str = "intermediate"  # beginner, intermediate, advanced
    description: Optional[str] = None
    equipment_needed: Optional[List[str]] = None
    location_id: Optional[str] = None


class ClassBooking(BaseModel):
    class_session_id: str
    member_id: str
    notes: Optional[str] = None


class Instructor(BaseModel):
    name: str
    specialization: List[str]  # crossfit, spinning, hiit
    certification: Optional[str] = None
    shift_start: str
    shift_end: str
    phone: Optional[str] = None
    email: Optional[str] = None
    location_id: Optional[str] = None


class EquipmentMaintenance(BaseModel):
    equipment_name: str
    equipment_type: str  # bike, barbell, kettlebell, etc.
    issue_description: str
    priority: str = "medium"  # low, medium, high, critical
    location_id: Optional[str] = None


class StudioChecklist(BaseModel):
    date: str
    checklist_type: str  # opening, closing, equipment
    items: List[dict]
    completed_by: Optional[str] = None
    notes: Optional[str] = None


# ==================== CLASS SESSIONS ====================

@router.get("/classes")
async def get_class_sessions(
    class_type: Optional[str] = None,
    date_from: Optional[str] = None,
    date_to: Optional[str] = None,
    instructor_id: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Get CrossFit/Spinning class sessions"""
    location_filter = get_location_filter(user)
    filters = location_filter if location_filter else []
    
    if class_type:
        filters.append(("class_type", "eq", class_type))
    if date_from:
        filters.append(("session_date", "gte", date_from))
    if date_to:
        filters.append(("session_date", "lte", date_to))
    if instructor_id:
        filters.append(("instructor_id", "eq", instructor_id))
    
    return list_docs("studio_classes", limit=500, where=filters if filters else None, order_by="session_date")


@router.get("/classes/today")
async def get_todays_classes(user=Depends(get_current_user)):
    """Get today's classes"""
    today = date.today().isoformat()
    location_filter = get_location_filter(user)
    filters = location_filter if location_filter else []
    filters.append(("session_date", "eq", today))
    
    return list_docs("studio_classes", limit=100, where=filters if filters else None, order_by="start_time")


@router.get("/classes/{class_id}")
async def get_class_session(class_id: str, user=Depends(get_current_user)):
    """Get class session details"""
    session = get_doc("studio_classes", class_id)
    if not session:
        raise HTTPException(status_code=404, detail="Class session not found")
    
    # Get bookings for this class
    bookings = list_docs("studio_class_bookings", where=[("class_session_id", "eq", class_id)])
    session["bookings"] = bookings
    session["current_enrollment"] = len(bookings)
    
    return session


@router.post("/classes")
async def create_class_session(payload: ClassSession, user=Depends(get_current_user)):
    """Create a new class session"""
    data = payload.model_dump()
    data["created_by"] = user.get("uid") or user.get("id")
    data["created_at"] = datetime.utcnow().isoformat()
    data["status"] = "scheduled"
    data["current_enrollment"] = 0
    
    # Set location_id from user context if not provided
    if not data.get("location_id"):
        location_id = user.get("location_id")
        if location_id:
            data["location_id"] = location_id
        elif user.get("role") not in ("superadmin", "super_admin"):
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    
    class_id = create_doc("studio_classes", data)
    return {"id": class_id, "message": "Class session created successfully"}


@router.patch("/classes/{class_id}")
async def update_class_session(class_id: str, payload: dict, user=Depends(get_current_user)):
    """Update a class session"""
    payload["updated_at"] = datetime.utcnow().isoformat()
    payload["updated_by"] = user.get("uid")
    
    update_doc("studio_classes", class_id, payload)
    return {"message": "Class session updated successfully"}


@router.delete("/classes/{class_id}")
async def cancel_class_session(class_id: str, user=Depends(get_current_user)):
    """Cancel a class session"""
    update_doc("studio_classes", class_id, {
        "status": "cancelled",
        "cancelled_at": datetime.utcnow().isoformat(),
        "cancelled_by": user.get("uid")
    })
    return {"message": "Class session cancelled"}


# ==================== CLASS BOOKINGS ====================

@router.get("/bookings")
async def get_class_bookings(
    class_id: Optional[str] = None,
    member_id: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Get class bookings"""
    filters = get_location_filter(user)
    
    if class_id:
        filters.append(("class_session_id", "eq", class_id))
    if member_id:
        filters.append(("member_id", "eq", member_id))
    
    return list_docs("studio_class_bookings", limit=500, where=filters if filters else None)


@router.post("/bookings")
async def create_class_booking(payload: ClassBooking, user=Depends(get_current_user)):
    """Book a member for a class"""
    # Check if class exists and has capacity
    class_session = get_doc("studio_classes", payload.class_session_id)
    if not class_session:
        raise HTTPException(status_code=404, detail="Class session not found")
    
    if class_session.get("current_enrollment", 0) >= class_session.get("max_capacity", 20):
        raise HTTPException(status_code=400, detail="Class is fully booked")
    
    # Check for duplicate booking
    existing = list_docs("studio_class_bookings", where=[
        ("class_session_id", "eq", payload.class_session_id),
        ("member_id", "eq", payload.member_id)
    ])
    if existing:
        raise HTTPException(status_code=400, detail="Member already booked for this class")
    
    data = payload.model_dump()
    data["booked_at"] = datetime.utcnow().isoformat()
    data["booked_by"] = user.get("uid")
    data["status"] = "confirmed"
    data["location_id"] = user.get("location_id")
    
    booking_id = create_doc("studio_class_bookings", data)
    
    # Update enrollment count
    update_doc("studio_classes", payload.class_session_id, {
        "current_enrollment": class_session.get("current_enrollment", 0) + 1
    })
    
    return {"id": booking_id, "message": "Booking confirmed"}


@router.post("/bookings/{booking_id}/cancel")
async def cancel_booking(booking_id: str, user=Depends(get_current_user)):
    """Cancel a class booking"""
    booking = get_doc("studio_class_bookings", booking_id)
    if not booking:
        raise HTTPException(status_code=404, detail="Booking not found")
    
    update_doc("studio_class_bookings", booking_id, {
        "status": "cancelled",
        "cancelled_at": datetime.utcnow().isoformat(),
        "cancelled_by": user.get("uid")
    })
    
    # Update enrollment count
    class_session = get_doc("studio_classes", booking.get("class_session_id"))
    if class_session:
        update_doc("studio_classes", booking.get("class_session_id"), {
            "current_enrollment": max(0, class_session.get("current_enrollment", 1) - 1)
        })
    
    return {"message": "Booking cancelled"}


@router.post("/bookings/{booking_id}/mark_attended")
async def mark_attended(booking_id: str, user=Depends(get_current_user)):
    """Mark member as attended"""
    update_doc("studio_class_bookings", booking_id, {
        "status": "attended",
        "attended_at": datetime.utcnow().isoformat(),
        "marked_by": user.get("uid")
    })
    return {"message": "Attendance marked"}


# ==================== INSTRUCTORS ====================

@router.get("/instructors")
async def get_instructors(
    specialization: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Get studio instructors"""
    filters = get_location_filter(user)
    
    if specialization:
        filters.append(("specialization", "cs", f"{{{specialization}}}"))
    
    return list_docs("studio_instructors", limit=100, where=filters if filters else None)


@router.get("/instructors/{instructor_id}")
async def get_instructor(instructor_id: str, user=Depends(get_current_user)):
    """Get instructor details"""
    instructor = get_doc("studio_instructors", instructor_id)
    if not instructor:
        raise HTTPException(status_code=404, detail="Instructor not found")
    
    # Get upcoming classes
    today = date.today().isoformat()
    upcoming_classes = list_docs("studio_classes", where=[
        ("instructor_id", "eq", instructor_id),
        ("session_date", "gte", today)
    ], order_by="session_date", limit=10)
    
    instructor["upcoming_classes"] = upcoming_classes
    return instructor


@router.post("/instructors")
async def create_instructor(payload: Instructor, user=Depends(get_current_user)):
    """Add a new instructor"""
    data = payload.model_dump()
    data["created_at"] = datetime.utcnow().isoformat()
    data["created_by"] = user.get("uid")
    data["status"] = "active"
    
    if not data.get("location_id"):
        data["location_id"] = user.get("location_id")
    
    instructor_id = create_doc("studio_instructors", data)
    return {"id": instructor_id, "message": "Instructor added successfully"}


@router.patch("/instructors/{instructor_id}")
async def update_instructor(instructor_id: str, payload: dict, user=Depends(get_current_user)):
    """Update instructor details"""
    payload["updated_at"] = datetime.utcnow().isoformat()
    update_doc("studio_instructors", instructor_id, payload)
    return {"message": "Instructor updated successfully"}


# ==================== EQUIPMENT MAINTENANCE ====================

@router.get("/equipment/maintenance")
async def get_equipment_maintenance(
    status: Optional[str] = None,
    priority: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Get equipment maintenance requests"""
    filters = get_location_filter(user)
    
    if status:
        filters.append(("status", "eq", status))
    if priority:
        filters.append(("priority", "eq", priority))
    
    return list_docs("studio_equipment_maintenance", limit=200, where=filters if filters else None, order_by="created_at")


@router.post("/equipment/maintenance")
async def create_maintenance_request(payload: EquipmentMaintenance, user=Depends(get_current_user)):
    """Create equipment maintenance request"""
    data = payload.model_dump()
    data["reported_by"] = user.get("uid")
    data["reported_at"] = datetime.utcnow().isoformat()
    data["status"] = "pending"
    
    if not data.get("location_id"):
        data["location_id"] = user.get("location_id")
    
    maintenance_id = create_doc("studio_equipment_maintenance", data)
    return {"id": maintenance_id, "message": "Maintenance request created"}


@router.patch("/equipment/maintenance/{maintenance_id}")
async def update_maintenance_request(maintenance_id: str, payload: dict, user=Depends(get_current_user)):
    """Update maintenance request status"""
    payload["updated_at"] = datetime.utcnow().isoformat()
    payload["updated_by"] = user.get("uid")
    
    if payload.get("status") == "completed":
        payload["completed_at"] = datetime.utcnow().isoformat()
    
    update_doc("studio_equipment_maintenance", maintenance_id, payload)
    return {"message": "Maintenance request updated"}


# ==================== STUDIO CHECKLIST ====================

@router.get("/checklists")
async def get_studio_checklists(
    date_filter: Optional[str] = None,
    checklist_type: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Get studio checklists"""
    filters = get_location_filter(user)
    
    if date_filter:
        filters.append(("date", "eq", date_filter))
    if checklist_type:
        filters.append(("checklist_type", "eq", checklist_type))
    
    return list_docs("studio_checklists", limit=100, where=filters if filters else None, order_by="date")


@router.post("/checklists")
async def create_studio_checklist(payload: StudioChecklist, user=Depends(get_current_user)):
    """Create studio checklist"""
    data = payload.model_dump()
    data["created_at"] = datetime.utcnow().isoformat()
    data["completed_by"] = user.get("userId") or user.get("id")
    data["location_id"] = user.get("location_id")
    
    checklist_id = create_doc("studio_checklists", data)
    return {"id": checklist_id, "message": "Checklist created"}


# ==================== STUDIO REPORTS ====================

@router.get("/reports/attendance")
async def get_attendance_report(
    date_from: str = Query(..., description="Start date"),
    date_to: str = Query(..., description="End date"),
    class_type: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Get class attendance report"""
    filters = get_location_filter(user)
    filters.append(("session_date", "gte", date_from))
    filters.append(("session_date", "lte", date_to))
    
    if class_type:
        filters.append(("class_type", "eq", class_type))
    
    classes = list_docs("studio_classes", limit=1000, where=filters)
    
    # Calculate stats
    total_classes = len(classes)
    total_capacity = sum(c.get("max_capacity", 0) for c in classes)
    total_enrolled = sum(c.get("current_enrollment", 0) for c in classes)
    
    return {
        "date_range": {"from": date_from, "to": date_to},
        "total_classes": total_classes,
        "total_capacity": total_capacity,
        "total_enrolled": total_enrolled,
        "average_occupancy": round(total_enrolled / total_capacity * 100, 1) if total_capacity > 0 else 0,
        "classes": classes
    }


@router.get("/reports/instructor_performance")
async def get_instructor_performance(
    date_from: str = Query(..., description="Start date"),
    date_to: str = Query(..., description="End date"),
    user=Depends(get_current_user)
):
    """Get instructor performance report"""
    filters = get_location_filter(user)
    filters.append(("session_date", "gte", date_from))
    filters.append(("session_date", "lte", date_to))
    
    classes = list_docs("studio_classes", limit=1000, where=filters)
    instructors = list_docs("studio_instructors", limit=100, where=get_location_filter(user))
    
    # Group by instructor
    instructor_stats = {}
    for cls in classes:
        instructor_id = cls.get("instructor_id")
        if instructor_id not in instructor_stats:
            instructor_stats[instructor_id] = {
                "total_classes": 0,
                "total_enrolled": 0,
                "total_capacity": 0
            }
        instructor_stats[instructor_id]["total_classes"] += 1
        instructor_stats[instructor_id]["total_enrolled"] += cls.get("current_enrollment", 0)
        instructor_stats[instructor_id]["total_capacity"] += cls.get("max_capacity", 0)
    
    # Enrich with instructor details
    result = []
    for instructor in instructors:
        instructor_id = instructor.get("id")
        stats = instructor_stats.get(instructor_id, {"total_classes": 0, "total_enrolled": 0, "total_capacity": 0})
        result.append({
            "instructor_id": instructor_id,
            "name": instructor.get("name"),
            "specialization": instructor.get("specialization"),
            **stats,
            "average_occupancy": round(stats["total_enrolled"] / stats["total_capacity"] * 100, 1) if stats["total_capacity"] > 0 else 0
        })
    
    return result


@router.get("/reports/popular_classes")
async def get_popular_classes(
    date_from: str = Query(..., description="Start date"),
    date_to: str = Query(..., description="End date"),
    user=Depends(get_current_user)
):
    """Get popular classes report"""
    filters = get_location_filter(user)
    filters.append(("session_date", "gte", date_from))
    filters.append(("session_date", "lte", date_to))
    
    classes = list_docs("studio_classes", limit=1000, where=filters)
    
    # Group by class name
    class_stats = {}
    for cls in classes:
        class_name = cls.get("class_name")
        if class_name not in class_stats:
            class_stats[class_name] = {
                "class_name": class_name,
                "class_type": cls.get("class_type"),
                "total_sessions": 0,
                "total_enrolled": 0,
                "total_capacity": 0
            }
        class_stats[class_name]["total_sessions"] += 1
        class_stats[class_name]["total_enrolled"] += cls.get("current_enrollment", 0)
        class_stats[class_name]["total_capacity"] += cls.get("max_capacity", 0)
    
    # Calculate averages and sort by popularity
    result = []
    for stats in class_stats.values():
        stats["average_enrollment"] = round(stats["total_enrolled"] / stats["total_sessions"], 1) if stats["total_sessions"] > 0 else 0
        stats["average_occupancy"] = round(stats["total_enrolled"] / stats["total_capacity"] * 100, 1) if stats["total_capacity"] > 0 else 0
        result.append(stats)
    
    result.sort(key=lambda x: x["total_enrolled"], reverse=True)
    return result
