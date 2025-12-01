from fastapi import APIRouter, Depends, HTTPException
from app.models.schemas import BookingCreate
from app.services.firestore import create_doc, get_doc, list_docs, update_doc
from app.deps import get_current_user, get_location_filter


router = APIRouter(prefix="/bookings", tags=["bookings"])


@router.post("")
async def create_booking(payload: BookingCreate, user=Depends(get_current_user)):
    data = payload.model_dump()
    data.update({"status": "confirmed"})
    
    # Set location_id from user context if not provided
    if not data.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            data["location_id"] = location_id
        elif user.get("role") != "superadmin":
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
async def list_bookings(member_id: str | None = None, user=Depends(get_current_user)):
    location_filter = get_location_filter(user)
    where = []
    
    if member_id:
        where.append(("member_id", "==", member_id))
    if location_filter:
        where.append(("location_id", "==", location_filter))
    
    where = where if where else None
    return list_docs("bookings", limit=500, where=where)


@router.patch("/{booking_id}")
async def update_booking(booking_id: str, payload: dict, user=Depends(get_current_user)):
    update_doc("bookings", booking_id, payload)
    return {"ok": True}


