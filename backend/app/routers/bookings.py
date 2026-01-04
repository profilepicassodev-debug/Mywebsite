from fastapi import APIRouter, Depends, HTTPException
from app.models.schemas import BookingCreate
from app.services.supabase import create_doc, get_doc, list_docs, update_doc
from app.deps import get_current_user, get_location_filter


router = APIRouter(prefix="/bookings", tags=["bookings"])


@router.post("")
async def create_booking(payload: dict, user=Depends(get_current_user)):
    """
    Create a booking. Supports both BookingCreate schema and dict payload.
    Accepts service_type: 'swimming', 'massage', 'pt', etc.
    """
    from datetime import datetime
    
    # Handle both BookingCreate schema and dict payload
    if isinstance(payload, dict):
        data = payload.copy()
    else:
        data = payload.model_dump() if hasattr(payload, 'model_dump') else dict(payload)
    
    # Map service field to service_type if needed (for backward compatibility)
    if data.get("service") and not data.get("service_type"):
        data["service_type"] = data.pop("service")
    
    # Map slot_date to date if needed
    if data.get("slot_date") and not data.get("date"):
        data["date"] = data.pop("slot_date")
    
    # Map start_time to time_slot if needed
    if data.get("start_time") and not data.get("time_slot"):
        data["time_slot"] = data.pop("start_time")
    
    # Map therapist_id to trainer_id (schema uses trainer_id for both trainers and therapists)
    if data.get("therapist_id") and not data.get("trainer_id"):
        data["trainer_id"] = data.pop("therapist_id")
    
    # Ensure required fields
    if not data.get("member_id"):
        raise HTTPException(status_code=400, detail="member_id is required")
    if not data.get("service_type"):
        raise HTTPException(status_code=400, detail="service_type is required (e.g., 'swimming', 'massage')")
    if not data.get("date"):
        raise HTTPException(status_code=400, detail="date is required")
    if not data.get("time_slot"):
        raise HTTPException(status_code=400, detail="time_slot is required")
    
    data.update({"status": data.get("status", "confirmed")})
    data["created_at"] = datetime.utcnow().isoformat()
    
    # Set location_id from user context if not provided
    if not data.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            data["location_id"] = location_id
        elif user.get("role") not in ("superadmin", "super_admin"):
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    
    booking_id = create_doc("bookings", data)
    return {"id": booking_id}


@router.get("/{booking_id}")
async def get_booking(booking_id: str, user=Depends(get_current_user)):
    doc = get_doc("bookings", booking_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Booking not found")
    
    # Check location access (unless superadmin)
    location_filter = get_location_filter(user)
    if location_filter and doc.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Access denied to this booking")
    
    return doc


@router.get("")
async def list_bookings(
    member_id: str | None = None, 
    service_type: str | None = None,
    location_id: str | None = None,
    user=Depends(get_current_user)
):
    """List bookings with optional filters for member_id, service_type (swimming, massage, etc.), and location_id"""
    location_filter = get_location_filter(user)
    # Use provided location_id if available, otherwise use user's location filter
    final_location_filter = location_id or location_filter
    
    where = []
    
    if member_id:
        where.append(("member_id", "==", member_id))
    if service_type:
        where.append(("service_type", "==", service_type))
    if final_location_filter:
        where.append(("location_id", "==", final_location_filter))
    
    where = where if where else None
    bookings_list = list_docs("bookings", limit=1000, where=where)
    
    # Transform trainer_id to therapist_id for massage bookings (for frontend compatibility)
    # The schema uses trainer_id for both trainers and therapists
    for booking in bookings_list:
        if booking.get("service_type") == "massage" and booking.get("trainer_id") and not booking.get("therapist_id"):
            booking["therapist_id"] = booking.get("trainer_id")
    
    return bookings_list


@router.patch("/{booking_id}")
async def update_booking(booking_id: str, payload: dict, user=Depends(get_current_user)):
    """Update a booking"""
    update_doc("bookings", booking_id, payload)
    return {"ok": True}

@router.delete("/{booking_id}")
async def delete_booking(booking_id: str, user=Depends(get_current_user)):
    """Delete a booking"""
    from app.services.supabase import delete_doc
    delete_doc("bookings", booking_id)
    return {"ok": True}


