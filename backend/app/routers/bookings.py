from fastapi import APIRouter, Depends, HTTPException
from app.models.schemas import BookingCreate
from app.services.firestore import create_doc, get_doc, list_docs, update_doc
from app.deps import get_current_user


router = APIRouter(prefix="/bookings", tags=["bookings"])


@router.post("")
async def create_booking(payload: BookingCreate, user=Depends(get_current_user)):
    data = payload.model_dump()
    data.update({"status": "confirmed"})
    booking_id = create_doc("bookings", data)
    return {"id": booking_id}


@router.get("/{booking_id}")
async def get_booking(booking_id: str, user=Depends(get_current_user)):
    doc = get_doc("bookings", booking_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Booking not found")
    return doc


@router.get("")
async def list_bookings(member_id: str | None = None, user=Depends(get_current_user)):
    where = [("member_id", "==", member_id)] if member_id else None
    return list_docs("bookings", limit=500, where=where)


@router.patch("/{booking_id}")
async def update_booking(booking_id: str, payload: dict, user=Depends(get_current_user)):
    update_doc("bookings", booking_id, payload)
    return {"ok": True}


