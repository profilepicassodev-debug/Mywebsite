"""
Enhanced Bookings API with Google Calendar-style slot management
Supports both admin/front-desk and mobile app bookings
"""
from fastapi import APIRouter, Depends, HTTPException, Query
from typing import List, Dict, Any, Optional
from datetime import datetime, date, time, timedelta
from app.services.supabase_client import get_client
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/bookings_enhanced", tags=["bookings_enhanced"])


# =====================================================
# BOOKING SLOTS MANAGEMENT (Admin/Front-desk)
# =====================================================

@router.get("/slots")
async def get_booking_slots(
    service_type: Optional[str] = Query(None),
    location_id: Optional[str] = Query(None),
    day_of_week: Optional[int] = Query(None),
    specific_date: Optional[str] = Query(None),
    therapist_id: Optional[str] = Query(None),
    is_active: Optional[bool] = Query(True),
    user=Depends(get_current_user)
):
    """Get all booking slots with filters"""
    try:
        supabase = get_client()
        location_filter = get_location_filter(user)
        final_location = location_id if location_id else location_filter
        
        query = supabase.table("booking_slots").select("*")
        
        if is_active is not None:
            query = query.eq("is_active", is_active)
        
        if service_type:
            query = query.eq("service_type", service_type)
        
        if final_location:
            query = query.or_(f"location_id.eq.{final_location},location_id.is.null")
        
        if day_of_week is not None:
            query = query.eq("day_of_week", day_of_week)
        
        if specific_date:
            query = query.eq("specific_date", specific_date)
        
        if therapist_id:
            query = query.eq("therapist_id", therapist_id)
        
        result = query.order("start_time", desc=False).execute()
        
        return result.data if result.data else []
        
    except Exception as e:
        print(f"Error fetching booking slots: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to fetch booking slots: {str(e)}")


@router.post("/slots")
async def create_booking_slot(
    data: Dict[str, Any],
    user=Depends(get_current_user)
):
    """Create a new booking slot (admin/front-desk only)"""
    try:
        # Check permissions
        if user.get("role") not in ["admin", "superadmin", "super_admin", "front_desk"]:
            raise HTTPException(status_code=403, detail="Insufficient permissions")
        
        supabase = get_client()
        
        # Add created_by
        data["created_by"] = user.get("id")
        
        result = supabase.table("booking_slots").insert(data).execute()
        
        return result.data[0] if result.data else {}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error creating booking slot: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to create booking slot: {str(e)}")


@router.patch("/slots/{slot_id}")
async def update_booking_slot(
    slot_id: str,
    data: Dict[str, Any],
    user=Depends(get_current_user)
):
    """Update a booking slot (admin/front-desk only)"""
    try:
        # Check permissions
        if user.get("role") not in ["admin", "superadmin", "super_admin", "front_desk"]:
            raise HTTPException(status_code=403, detail="Insufficient permissions")
        
        supabase = get_client()
        
        result = supabase.table("booking_slots").update(data).eq("id", slot_id).execute()
        
        return result.data[0] if result.data else {}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error updating booking slot: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to update booking slot: {str(e)}")


@router.delete("/slots/{slot_id}")
async def delete_booking_slot(
    slot_id: str,
    user=Depends(get_current_user)
):
    """Delete a booking slot (admin only)"""
    try:
        # Check permissions
        if user.get("role") not in ["admin", "superadmin", "super_admin"]:
            raise HTTPException(status_code=403, detail="Only admins can delete slots")
        
        supabase = get_client()
        
        # Soft delete by setting is_active to false
        result = supabase.table("booking_slots").update({"is_active": False}).eq("id", slot_id).execute()
        
        return {"ok": True}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error deleting booking slot: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to delete booking slot: {str(e)}")


# =====================================================
# BOOKINGS MANAGEMENT
# =====================================================

@router.get("/")
async def get_bookings(
    member_id: Optional[str] = Query(None),
    location_id: Optional[str] = Query(None),
    service_type: Optional[str] = Query(None),
    therapist_id: Optional[str] = Query(None),
    date_from: Optional[str] = Query(None),
    date_to: Optional[str] = Query(None),
    status: Optional[str] = Query(None),
    booking_source: Optional[str] = Query(None),
    limit: int = Query(100, le=1000),
    offset: int = Query(0),
    user=Depends(get_current_user)
):
    """Get all bookings with filters"""
    try:
        supabase = get_client()
        location_filter = get_location_filter(user)
        final_location = location_id if location_id else location_filter
        
        query = supabase.table("bookings").select("*, members(id, full_name, first_name, last_name, email, phone)")
        
        if member_id:
            query = query.eq("member_id", member_id)
        
        if final_location:
            query = query.eq("location_id", final_location)
        
        if service_type:
            query = query.eq("service_type", service_type)
        
        if therapist_id:
            query = query.eq("therapist_id", therapist_id)
        
        if status:
            query = query.eq("status", status)
        
        if booking_source:
            query = query.eq("booking_source", booking_source)
        
        if date_from:
            query = query.gte("booking_date", date_from)
        
        if date_to:
            query = query.lte("booking_date", date_to)
        
        result = query.order("booking_date", desc=True).order("start_time", desc=False).limit(limit).offset(offset).execute()
        
        return result.data if result.data else []
        
    except Exception as e:
        print(f"Error fetching bookings: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to fetch bookings: {str(e)}")


@router.get("/availability")
async def check_availability(
    service_type: str = Query(...),
    booking_date: str = Query(...),
    location_id: Optional[str] = Query(None),
    therapist_id: Optional[str] = Query(None),
    user=Depends(get_current_user)
):
    """Check available slots for a specific date and service"""
    try:
        supabase = get_client()
        location_filter = get_location_filter(user)
        final_location = location_id if location_id else location_filter
        
        # Parse the booking date
        booking_date_obj = datetime.strptime(booking_date, "%Y-%m-%d").date()
        day_of_week = booking_date_obj.weekday() + 1  # Convert to 1-7 (Monday=1)
        if day_of_week == 7:
            day_of_week = 0  # Sunday=0
        
        # Get all slots for this service type and day
        slots_query = supabase.table("booking_slots").select("*").eq("is_active", True).eq("service_type", service_type)
        
        if final_location:
            slots_query = slots_query.or_(f"location_id.eq.{final_location},location_id.is.null")
        
        if therapist_id:
            slots_query = slots_query.eq("therapist_id", therapist_id)
        
        # Get recurring slots for this day of week OR specific date slots
        slots_query = slots_query.or_(f"day_of_week.eq.{day_of_week},specific_date.eq.{booking_date}")
        
        slots_result = slots_query.execute()
        slots = slots_result.data if slots_result.data else []
        
        # Get existing bookings for this date
        bookings_query = supabase.table("bookings").select("*").eq("booking_date", booking_date).eq("service_type", service_type).in_("status", ["confirmed", "completed"])
        
        if final_location:
            bookings_query = bookings_query.eq("location_id", final_location)
        
        if therapist_id:
            bookings_query = bookings_query.eq("therapist_id", therapist_id)
        
        bookings_result = bookings_query.execute()
        existing_bookings = bookings_result.data if bookings_result.data else []
        
        # Calculate availability for each slot
        available_slots = []
        for slot in slots:
            # Count bookings for this slot
            slot_bookings = [
                b for b in existing_bookings
                if b.get("start_time") == slot.get("start_time") and
                   (not therapist_id or b.get("therapist_id") == slot.get("therapist_id"))
            ]
            
            booked_count = len(slot_bookings)
            max_capacity = slot.get("max_capacity", 1)
            available_count = max_capacity - booked_count
            
            if available_count > 0:
                available_slots.append({
                    **slot,
                    "booked_count": booked_count,
                    "available_count": available_count,
                    "is_available": True
                })
            else:
                available_slots.append({
                    **slot,
                    "booked_count": booked_count,
                    "available_count": 0,
                    "is_available": False
                })
        
        return {
            "date": booking_date,
            "day_of_week": day_of_week,
            "service_type": service_type,
            "slots": available_slots
        }
        
    except Exception as e:
        print(f"Error checking availability: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to check availability: {str(e)}")


@router.post("/")
async def create_booking(
    data: Dict[str, Any],
    user=Depends(get_current_user)
):
    """Create a new booking (admin/front-desk/member)"""
    try:
        supabase = get_client()
        
        # Determine booking source
        if user.get("role") in ["admin", "superadmin", "super_admin", "front_desk"]:
            data["booking_source"] = data.get("booking_source", "front_desk")
            data["booked_by"] = user.get("id")
        else:
            # Member booking from mobile app
            data["booking_source"] = "mobile_app"
            data["member_id"] = user.get("id")  # Ensure member can only book for themselves
        
        # Check availability before booking
        booking_date = data.get("booking_date")
        start_time = data.get("start_time")
        service_type = data.get("service_type")
        therapist_id = data.get("therapist_id")
        location_id = data.get("location_id")
        
        # Get the slot configuration
        slot_query = supabase.table("booking_slots").select("*").eq("is_active", True).eq("service_type", service_type).eq("start_time", start_time)
        
        if therapist_id:
            slot_query = slot_query.eq("therapist_id", therapist_id)
        
        slot_result = slot_query.execute()
        
        if not slot_result.data or len(slot_result.data) == 0:
            raise HTTPException(status_code=400, detail="Invalid time slot")
        
        slot = slot_result.data[0]
        max_capacity = slot.get("max_capacity", 1)
        
        # Check existing bookings
        existing_bookings_query = supabase.table("bookings").select("id").eq("booking_date", booking_date).eq("start_time", start_time).eq("service_type", service_type).in_("status", ["confirmed", "completed"])
        
        if therapist_id:
            existing_bookings_query = existing_bookings_query.eq("therapist_id", therapist_id)
        
        if location_id:
            existing_bookings_query = existing_bookings_query.eq("location_id", location_id)
        
        existing_result = existing_bookings_query.execute()
        existing_count = len(existing_result.data) if existing_result.data else 0
        
        if existing_count >= max_capacity:
            raise HTTPException(status_code=400, detail="This time slot is fully booked")
        
        # Set default values from slot if not provided
        if not data.get("end_time"):
            data["end_time"] = slot.get("end_time")
        if not data.get("duration_minutes"):
            data["duration_minutes"] = slot.get("duration_minutes", 60)
        if not data.get("therapist_name") and slot.get("therapist_name"):
            data["therapist_name"] = slot.get("therapist_name")
        if not data.get("lane_number") and slot.get("lane_number"):
            data["lane_number"] = slot.get("lane_number")
        
        data["booking_slot_id"] = slot.get("id")
        data["status"] = data.get("status", "confirmed")
        
        result = supabase.table("bookings").insert(data).execute()
        
        return result.data[0] if result.data else {}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error creating booking: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to create booking: {str(e)}")


@router.get("/{booking_id}")
async def get_booking(
    booking_id: str,
    user=Depends(get_current_user)
):
    """Get a single booking by ID"""
    try:
        supabase = get_client()
        
        result = supabase.table("bookings").select("*, members(id, full_name, first_name, last_name, email, phone)").eq("id", booking_id).execute()
        
        if not result.data or len(result.data) == 0:
            raise HTTPException(status_code=404, detail="Booking not found")
        
        booking = result.data[0]
        
        # Check access permissions
        if user.get("role") not in ["admin", "superadmin", "super_admin", "front_desk"]:
            # Members can only view their own bookings
            if booking.get("member_id") != user.get("id"):
                raise HTTPException(status_code=403, detail="Access denied")
        
        return booking
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error fetching booking: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to fetch booking: {str(e)}")


@router.patch("/{booking_id}")
async def update_booking(
    booking_id: str,
    data: Dict[str, Any],
    user=Depends(get_current_user)
):
    """Update a booking"""
    try:
        supabase = get_client()
        
        # Get existing booking
        existing = supabase.table("bookings").select("*").eq("id", booking_id).execute()
        
        if not existing.data or len(existing.data) == 0:
            raise HTTPException(status_code=404, detail="Booking not found")
        
        booking = existing.data[0]
        
        # Check permissions
        if user.get("role") not in ["admin", "superadmin", "super_admin", "front_desk"]:
            # Members can only update their own bookings and only certain fields
            if booking.get("member_id") != user.get("id"):
                raise HTTPException(status_code=403, detail="Access denied")
            # Members can only update notes
            allowed_fields = ["notes"]
            data = {k: v for k, v in data.items() if k in allowed_fields}
        
        result = supabase.table("bookings").update(data).eq("id", booking_id).execute()
        
        return result.data[0] if result.data else {}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error updating booking: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to update booking: {str(e)}")


@router.delete("/{booking_id}")
async def cancel_booking(
    booking_id: str,
    cancellation_reason: Optional[str] = Query(None),
    user=Depends(get_current_user)
):
    """Cancel a booking"""
    try:
        supabase = get_client()
        
        # Get existing booking
        existing = supabase.table("bookings").select("*").eq("id", booking_id).execute()
        
        if not existing.data or len(existing.data) == 0:
            raise HTTPException(status_code=404, detail="Booking not found")
        
        booking = existing.data[0]
        
        # Check permissions
        if user.get("role") not in ["admin", "superadmin", "super_admin", "front_desk"]:
            # Members can only cancel their own bookings
            if booking.get("member_id") != user.get("id"):
                raise HTTPException(status_code=403, detail="Access denied")
        
        # Update booking status to cancelled
        update_data = {
            "status": "cancelled",
            "cancelled_at": datetime.now().isoformat(),
            "cancelled_by": user.get("id")
        }
        
        if cancellation_reason:
            update_data["cancellation_reason"] = cancellation_reason
        
        result = supabase.table("bookings").update(update_data).eq("id", booking_id).execute()
        
        return {"ok": True, "message": "Booking cancelled successfully"}
        
    except HTTPException:
        raise
    except Exception as e:
        print(f"Error cancelling booking: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to cancel booking: {str(e)}")


# =====================================================
# MOBILE APP SPECIFIC ENDPOINTS
# =====================================================

@router.get("/member/my-bookings")
async def get_my_bookings(
    status: Optional[str] = Query(None),
    date_from: Optional[str] = Query(None),
    date_to: Optional[str] = Query(None),
    user=Depends(get_current_user)
):
    """Get bookings for the logged-in member (mobile app)"""
    try:
        supabase = get_client()
        member_id = user.get("id")
        
        query = supabase.table("bookings").select("*").eq("member_id", member_id)
        
        if status:
            query = query.eq("status", status)
        else:
            # By default, show upcoming and confirmed bookings
            query = query.in_("status", ["confirmed", "completed"])
        
        if date_from:
            query = query.gte("booking_date", date_from)
        else:
            # By default, show bookings from today onwards
            today = datetime.now().date().isoformat()
            query = query.gte("booking_date", today)
        
        if date_to:
            query = query.lte("booking_date", date_to)
        
        result = query.order("booking_date", desc=False).order("start_time", desc=False).execute()
        
        return result.data if result.data else []
        
    except Exception as e:
        print(f"Error fetching member bookings: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to fetch bookings: {str(e)}")


@router.get("/member/available-services")
async def get_available_services(
    location_id: Optional[str] = Query(None),
    user=Depends(get_current_user)
):
    """Get available booking services for members (mobile app)"""
    try:
        supabase = get_client()
        
        # Get unique service types from active slots
        query = supabase.table("booking_slots").select("service_type, description, price").eq("is_active", True)
        
        if location_id:
            query = query.or_(f"location_id.eq.{location_id},location_id.is.null")
        
        result = query.execute()
        
        if not result.data:
            return []
        
        # Group by service_type
        services = {}
        for slot in result.data:
            service_type = slot.get("service_type")
            if service_type not in services:
                services[service_type] = {
                    "service_type": service_type,
                    "description": slot.get("description"),
                    "price": slot.get("price")
                }
        
        return list(services.values())
        
    except Exception as e:
        print(f"Error fetching available services: {str(e)}")
        raise HTTPException(status_code=500, detail=f"Failed to fetch services: {str(e)}")

