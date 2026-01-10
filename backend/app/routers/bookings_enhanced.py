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
        
        # Track booked times to prevent conflicts
        booked_times = set()
        booked_times_with_therapist = set()  # (time, therapist_id) tuples
        
        for booking in existing_bookings:
            booking_time = booking.get("start_time")
            booking_therapist = booking.get("therapist_id")
            
            if booking_time:
                booked_times.add(booking_time)
                if booking_therapist:
                    booked_times_with_therapist.add((booking_time, booking_therapist))
        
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
        
        # Generate additional time slots dynamically if no pre-defined slots exist
        # OR if we want to allow direct booking at any time (every 30 minutes from 6 AM to 10 PM)
        # Only generate if slots list is empty or minimal (less than 3 slots)
        if len(slots) == 0 or (len(available_slots) < 3 and len([s for s in available_slots if s.get("is_available", False)]) < 3):
            # Generate standard time slots (6 AM to 10 PM, every 30 minutes)
            generated_slots = []
            for hour in range(6, 23):  # 6 AM to 10 PM (23 is exclusive)
                for minute in [0, 30]:  # Every 30 minutes
                    if hour == 22 and minute == 30:  # Skip 10:30 PM (end at 10 PM)
                        break
                    
                    slot_time = f"{hour:02d}:{minute:02d}:00"
                    # Calculate end time (1 hour later)
                    end_hour = (hour + 1) if minute == 0 else hour + 1
                    end_minute = minute if minute == 0 else 0
                    if end_hour >= 24:
                        end_hour = end_hour - 24
                    end_time = f"{end_hour:02d}:{end_minute:02d}:00"
                    
                    # Check if this time is already booked
                    # For therapist-specific bookings, check both general and therapist-specific
                    is_booked_general = slot_time in booked_times
                    is_booked_therapist = False
                    if therapist_id:
                        is_booked_therapist = (slot_time, therapist_id) in booked_times_with_therapist
                    
                    # Only include slot if not booked (or booked for different therapist when therapist is selected)
                    if not is_booked_general and (not therapist_id or not is_booked_therapist):
                        generated_slots.append({
                            "start_time": slot_time,
                            "end_time": end_time,
                            "duration_minutes": 60,
                            "max_capacity": 1,
                            "available_count": 1,
                            "booked_count": 0,
                            "is_available": True,
                            "service_type": service_type,
                            "day_of_week": day_of_week,
                            "specific_date": booking_date,
                            "is_generated": True  # Flag to indicate this is a generated slot
                        })
            
            # Merge generated slots with existing slots, avoiding duplicates
            existing_times = {s.get("start_time") for s in available_slots}
            new_slots = [s for s in generated_slots if s.get("start_time") not in existing_times]
            available_slots.extend(new_slots)
            
            # Sort all slots by start_time
            available_slots.sort(key=lambda x: x.get("start_time", ""))
        
        return {
            "date": booking_date,
            "day_of_week": day_of_week,
            "service_type": service_type,
            "slots": available_slots,
            "allow_direct_booking": True  # Flag to indicate members can book directly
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
        from datetime import datetime, timedelta
        
        supabase = get_client()
        is_staff = user.get("role") in ["admin", "superadmin", "super_admin", "front_desk"]
        
        # Helper function to safely convert to int
        def safe_int(value, default=None):
            if value is None or value == "":
                return default
            try:
                return int(value)
            except (ValueError, TypeError):
                return default
        
        # Helper function to safely convert to int
        def safe_int(value, default=None):
            if value is None or value == "":
                return default
            try:
                return int(value)
            except (ValueError, TypeError):
                return default
        
        # Helper function to safely handle UUID fields (convert empty strings to None)
        def safe_uuid(value):
            if value is None or value == "":
                return None
            # If it's already a valid UUID string, return it
            if isinstance(value, str) and len(value) > 0:
                return value
            return None
        
        # Determine booking source
        if is_staff:
            data["booking_source"] = data.get("booking_source", "front_desk")
            data["booked_by"] = safe_uuid(user.get("id"))
            # For staff, member_id can come from data (booking for a member)
            if "member_id" in data:
                data["member_id"] = safe_uuid(data.get("member_id"))
        else:
            # Member booking from mobile app
            data["booking_source"] = "mobile_app"
            data["member_id"] = safe_uuid(user.get("id"))  # Ensure member can only book for themselves
        
        # Check availability before booking
        booking_date = data.get("booking_date")
        start_time = data.get("start_time")
        service_type = data.get("service_type")
        therapist_id = safe_uuid(data.get("therapist_id"))
        location_id = safe_uuid(data.get("location_id"))
        
        if not booking_date or not start_time or not service_type:
            raise HTTPException(status_code=400, detail="booking_date, start_time, and service_type are required")
        
        # Calculate day of week (0=Sunday, 1=Monday, ..., 6=Saturday)
        booking_datetime = datetime.strptime(booking_date, "%Y-%m-%d")
        day_of_week = booking_datetime.weekday()  # 0=Monday, 6=Sunday
        # Convert to 0=Sunday format
        day_of_week = (day_of_week + 1) % 7
        
        # Get the slot configuration - try to find matching slot
        # First, try exact match with all criteria
        slot_query = supabase.table("booking_slots").select("*").eq("is_active", True).eq("service_type", service_type).eq("start_time", start_time)
        
        slot_result = slot_query.execute()
        
        slot = None
        slot_id = None
        max_capacity = 1  # Default capacity
        
        # Filter results to find best matching slot
        if slot_result.data and len(slot_result.data) > 0:
            # Find the best matching slot (prioritize more specific matches)
            best_match = None
            best_score = -1
            
            for candidate_slot in slot_result.data:
                score = 0
                
                # Check location match (slot location_id should be null or match)
                slot_location = candidate_slot.get("location_id")
                if slot_location:
                    if location_id and slot_location == location_id:
                        score += 10  # Exact location match
                    elif location_id:
                        continue  # Location mismatch, skip
                else:
                    score += 5  # General location (null)
                
                # Check therapist match (slot therapist_id should be null or match)
                slot_therapist = candidate_slot.get("therapist_id")
                if slot_therapist:
                    if therapist_id and slot_therapist == therapist_id:
                        score += 10  # Exact therapist match
                    elif therapist_id:
                        continue  # Therapist mismatch, skip
                else:
                    score += 5  # General therapist (null)
                
                # Check day match (day_of_week or specific_date should match, or both null for general slot)
                slot_day = candidate_slot.get("day_of_week")
                slot_date = candidate_slot.get("specific_date")
                
                # If slot has specific_date set, it must match exactly
                if slot_date:
                    if slot_date == booking_date:
                        score += 20  # Specific date match (highest priority)
                    else:
                        continue  # Date mismatch, skip
                # If slot has day_of_week set, it must match
                elif slot_day is not None:
                    if slot_day == day_of_week:
                        score += 15  # Day of week match
                    else:
                        continue  # Day mismatch, skip
                else:
                    # Both are null, it's a general slot that applies to all days
                    score += 10  # General slot
                
                # Keep track of best match
                if score > best_score:
                    best_match = candidate_slot
                    best_score = score
            
            if best_match:
                slot = best_match
                slot_id = slot.get("id")
                max_capacity = slot.get("max_capacity", 1)
        
        # If no slot found and user is staff, auto-create one
        if not slot and is_staff:
            # For staff users, auto-create a slot if it doesn't exist
            # Use end_time from booking data if provided, otherwise calculate from duration
            booking_end_time = data.get("end_time")
            if booking_end_time:
                end_time = booking_end_time
                # Calculate duration from start and end if not provided
                if not data.get("duration_minutes"):
                    start_hour, start_min = map(int, start_time.split(":")[:2])
                    end_hour, end_min = map(int, booking_end_time.split(":")[:2])
                    start_datetime = datetime(2000, 1, 1, start_hour, start_min)
                    end_datetime = datetime(2000, 1, 1, end_hour, end_min)
                    # Handle case where end_time is next day
                    if end_datetime < start_datetime:
                        end_datetime += timedelta(days=1)
                    duration_seconds = (end_datetime - start_datetime).total_seconds()
                    duration_minutes = int(duration_seconds / 60)
                else:
                    duration_minutes = safe_int(data.get("duration_minutes"), 60)
            else:
                # Calculate end_time from duration (default to 1 hour)
                duration_minutes = safe_int(data.get("duration_minutes"), 60)
                start_hour, start_min = map(int, start_time.split(":")[:2])
                end_datetime = datetime(2000, 1, 1, start_hour, start_min) + timedelta(minutes=duration_minutes)
                end_time = end_datetime.strftime("%H:%M:%S")
            
            # Safely convert integer fields
            max_cap = safe_int(data.get("max_capacity"), 1)
            lane_num = safe_int(data.get("lane_number"))
            
            slot_data = {
                "slot_name": f"{service_type} - {start_time}",
                "service_type": service_type,
                "start_time": start_time,
                "end_time": end_time,
                "duration_minutes": duration_minutes,
                "max_capacity": max_cap,
                "day_of_week": day_of_week,
                "specific_date": booking_date,
                "is_active": True,
                "created_by": user.get("id")
            }
            
            # Clean UUID fields for slot creation
            location_uuid = safe_uuid(location_id)
            if location_uuid:
                slot_data["location_id"] = location_uuid
            
            therapist_uuid = safe_uuid(therapist_id)
            if therapist_uuid:
                slot_data["therapist_id"] = therapist_uuid
            
            if data.get("therapist_name"):
                slot_data["therapist_name"] = data.get("therapist_name")
            if lane_num is not None:
                slot_data["lane_number"] = lane_num
            
            new_slot_result = supabase.table("booking_slots").insert(slot_data).execute()
            if new_slot_result.data and len(new_slot_result.data) > 0:
                slot = new_slot_result.data[0]
                slot_id = slot.get("id")
                max_capacity = slot.get("max_capacity", 1)
        elif not slot:
            # For members, allow direct booking without requiring pre-assigned slot
            # Check if this time slot conflicts with existing bookings
            # Default capacity is 1 for direct member bookings
            max_capacity = 1
        
        # Check existing bookings for capacity
        existing_bookings_query = supabase.table("bookings").select("id").eq("booking_date", booking_date).eq("start_time", start_time).eq("service_type", service_type).in_("status", ["confirmed", "completed"])
        
        if therapist_id:
            existing_bookings_query = existing_bookings_query.eq("therapist_id", therapist_id)
        
        if location_id:
            existing_bookings_query = existing_bookings_query.eq("location_id", location_id)
        
        existing_result = existing_bookings_query.execute()
        existing_count = len(existing_result.data) if existing_result.data else 0
        
        # For direct member bookings without slots, default capacity is 1
        # For slots with capacity, use slot's capacity
        if not slot:
            max_capacity = 1  # Default capacity for direct bookings
        
        if existing_count >= max_capacity:
            raise HTTPException(status_code=400, detail="This time slot is fully booked")
        
        # Set default values from slot if not provided
        # Priority: 1) Use provided end_time, 2) Calculate from duration_minutes, 3) Use slot end_time, 4) Default 1 hour
        if not data.get("end_time"):
            # Calculate end_time from start_time + duration_minutes
            duration_minutes = data.get("duration_minutes")
            if not duration_minutes:
                # Get duration from slot if available
                if slot:
                    duration_minutes = slot.get("duration_minutes", 60)
                else:
                    duration_minutes = 60
            
            # Calculate end_time
            start_hour, start_min = map(int, start_time.split(":")[:2])
            start_datetime = datetime(2000, 1, 1, start_hour, start_min)
            end_datetime = start_datetime + timedelta(minutes=duration_minutes)
            data["end_time"] = end_datetime.strftime("%H:%M:%S")
        else:
            # If end_time is provided, calculate duration_minutes if not provided
            if not data.get("duration_minutes"):
                end_time = data.get("end_time")
                start_hour, start_min = map(int, start_time.split(":")[:2])
                end_hour, end_min = map(int, end_time.split(":")[:2])
                start_datetime = datetime(2000, 1, 1, start_hour, start_min)
                end_datetime = datetime(2000, 1, 1, end_hour, end_min)
                # Handle case where end_time is next day (e.g., 23:00 to 01:00)
                if end_datetime < start_datetime:
                    end_datetime += timedelta(days=1)
                duration_seconds = (end_datetime - start_datetime).total_seconds()
                data["duration_minutes"] = int(duration_seconds / 60)
        
        # Set other defaults from slot if not provided
        if slot:
            if not data.get("duration_minutes"):
                data["duration_minutes"] = slot.get("duration_minutes", 60)
            if not data.get("therapist_name") and slot.get("therapist_name"):
                data["therapist_name"] = slot.get("therapist_name")
            if not data.get("lane_number") and slot.get("lane_number"):
                data["lane_number"] = slot.get("lane_number")
        else:
            # Fallback defaults if no slot
            if not data.get("duration_minutes"):
                data["duration_minutes"] = 60
        
        # Ensure integer fields are properly converted (not empty strings)
        if "duration_minutes" in data:
            data["duration_minutes"] = safe_int(data.get("duration_minutes"), 60)
        if "lane_number" in data and data.get("lane_number") is not None:
            lane_val = safe_int(data.get("lane_number"))
            if lane_val is not None:
                data["lane_number"] = lane_val
            else:
                # Remove if it's an empty string or invalid
                data.pop("lane_number", None)
        
        # Clean UUID fields - convert empty strings to None
        uuid_fields = ["member_id", "booking_slot_id", "therapist_id", "location_id", "booked_by", "cancelled_by"]
        for field in uuid_fields:
            if field in data:
                uuid_val = safe_uuid(data.get(field))
                if uuid_val is None:
                    # Remove the field if it's None (let database use default or NULL)
                    data.pop(field, None)
                else:
                    data[field] = uuid_val
        
        if slot_id:
            data["booking_slot_id"] = slot_id
        
        data["status"] = data.get("status", "confirmed")
        
        result = supabase.table("bookings").insert(data).execute()
        
        booking = result.data[0] if result.data else {}
        
        # Create notifications
        if booking:
            try:
                from app.services.notification_helper import create_notification, create_notifications_for_creator_and_admins
                service_type = data.get("service_type", "Service")
                booking_date = data.get("booking_date", "")
                start_time = data.get("start_time", "")
                member_id = data.get("member_id")
                location_id = data.get("location_id")
                
                if is_staff:
                    # Staff booking: notify creator and admins
                    user_id = user.get("userId") or user.get("id")
                    
                    # Determine action URL based on user role
                    action_url = None
                    if user.get("role") in ["admin", "superadmin", "super_admin"]:
                        action_url = "/admin/bookings"
                    elif user.get("role") == "front_desk":
                        action_url = "/front-desk/bookings"
                    
                    create_notifications_for_creator_and_admins(
                        creator_id=user_id,
                        title="New Booking Created",
                        body=f"New {service_type} booking on {booking_date} at {start_time}",
                        notification_type="info",
                        location_id=location_id,
                        action_url=action_url,
                        related_entity_type="booking",
                        related_entity_id=booking.get("id"),
                        member_id=member_id
                    )
                else:
                    # Member booking: notify member and admins/front desk
                    # 1. Notify the member
                    if member_id:
                        create_notification(
                            title="✅ Booking Confirmed!",
                            body=f"Your {service_type} booking on {booking_date} at {start_time} has been confirmed.",
                            notification_type="success",
                            member_id=member_id,
                            location_id=location_id,
                            action_url="/member/bookings",
                            related_entity_type="booking",
                            related_entity_id=booking.get("id"),
                            user_id=member_id  # Also set user_id for member notifications
                        )
                    
                    # 2. Notify admins and front desk about new member booking
                    try:
                        supabase = get_client()
                        
                        # Get member name for notification
                        member_name = "Member"
                        if member_id:
                            member_result = supabase.table("members").select("full_name, first_name, last_name").eq("id", member_id).execute()
                            if member_result.data and len(member_result.data) > 0:
                                member_data = member_result.data[0]
                                member_name = member_data.get("full_name") or f"{member_data.get('first_name', '')} {member_data.get('last_name', '')}".strip() or "Member"
                        
                        # Get admin and front desk users for this location
                        roles_to_notify = ["admin", "superadmin", "super_admin", "front_desk"]
                        users_query = supabase.table("users").select("id, role")
                        if location_id:
                            users_query = users_query.eq("location_id", location_id)
                        
                        users_result = users_query.execute()
                        
                        if users_result.data:
                            for user_data in users_result.data:
                                user_role = (user_data.get("role") or "").lower()
                                if user_role in [r.lower() for r in roles_to_notify]:
                                    target_user_id = user_data.get("id")
                                    if target_user_id:
                                        # Determine action URL based on role
                                        action_url = "/front-desk/bookings" if user_role == "front_desk" else "/admin/bookings"
                                        
                                        create_notification(
                                            title="New Member Booking",
                                            body=f"{member_name} booked {service_type} on {booking_date} at {start_time}",
                                            notification_type="info",
                                            user_id=target_user_id,
                                            location_id=location_id,
                                            action_url=action_url,
                                            related_entity_type="booking",
                                            related_entity_id=booking.get("id"),
                                            member_id=member_id
                                        )
                    except Exception as admin_notif_error:
                        import logging
                        logger = logging.getLogger(__name__)
                        logger.warning(f"Failed to notify admins about member booking: {str(admin_notif_error)}")
                        
            except Exception as notif_error:
                # Don't fail booking creation if notification fails
                import logging
                logger = logging.getLogger(__name__)
                logger.warning(f"Failed to create notification for booking {booking.get('id')}: {str(notif_error)}")
        
        return booking
        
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

