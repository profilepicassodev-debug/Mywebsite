from datetime import datetime, date
from fastapi import APIRouter, Depends, HTTPException, Query
from app.services.supabase_client import get_client
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/crossfit_studio", tags=["crossfit_studio"])


@router.get("/classes")
async def get_classes(
    date_from: str = Query(None),
    date_to: str = Query(None),
    class_type: str = Query(None),
    status: str = Query(None),
    location_id: str = Query(None),
    user=Depends(get_current_user)
):
    """Get studio classes (CrossFit, Spinning, HIIT, etc.)"""
    try:
        supabase = get_client()
        location_filter = get_location_filter(user)
        
        # Use provided location_id or user's location
        final_location = location_id if location_id else location_filter
        
        query = supabase.table("studio_classes").select("*")
        
        # Apply location filter
        if final_location:
            query = query.eq("location_id", final_location)
        
        # Apply date filters
        if date_from:
            query = query.gte("session_date", date_from)
        if date_to:
            query = query.lte("session_date", date_to)
        
        # Apply class type filter
        if class_type:
            query = query.eq("class_type", class_type)
        
        # Apply status filter
        if status:
            query = query.eq("status", status)
        
        # Order by session date and start time
        query = query.order("session_date", desc=False).order("start_time", desc=False)
        
        result = query.execute()
        return result.data if result.data else []
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to fetch classes: {str(e)}")


@router.get("/classes/{class_id}")
async def get_class(class_id: str, user=Depends(get_current_user)):
    """Get a single studio class by ID"""
    try:
        supabase = get_client()
        result = supabase.table("studio_classes").select("*").eq("id", class_id).execute()
        
        if not result.data or len(result.data) == 0:
            raise HTTPException(status_code=404, detail="Class not found")
        
        class_data = result.data[0]
        
        # Check location access (unless superadmin)
        location_filter = get_location_filter(user)
        if location_filter and class_data.get("location_id") != location_filter:
            raise HTTPException(status_code=403, detail="Access denied to this class")
        
        return class_data
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to fetch class: {str(e)}")


@router.post("/classes")
async def create_class(payload: dict, user=Depends(get_current_user)):
    """Create a new studio class"""
    try:
        supabase = get_client()
        location_filter = get_location_filter(user)
        
        # Set location_id from user context if not provided
        if not payload.get("location_id"):
            if location_filter:
                payload["location_id"] = location_filter
            elif user.get("role") not in ("superadmin", "super_admin"):
                raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
        
        # Set created_by
        payload["created_by"] = user.get("userId") or user.get("id")
        
        # Set defaults
        if not payload.get("status"):
            payload["status"] = "scheduled"
        if not payload.get("current_enrollment"):
            payload["current_enrollment"] = 0
        
        result = supabase.table("studio_classes").insert(payload).execute()
        
        if result.data and len(result.data) > 0:
            return {"id": result.data[0]["id"]}
        raise HTTPException(status_code=500, detail="Failed to create class")
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to create class: {str(e)}")


@router.patch("/classes/{class_id}")
async def update_class(class_id: str, payload: dict, user=Depends(get_current_user)):
    """Update a studio class"""
    try:
        supabase = get_client()
        
        # Check if class exists and user has access
        class_result = supabase.table("studio_classes").select("location_id").eq("id", class_id).execute()
        if not class_result.data or len(class_result.data) == 0:
            raise HTTPException(status_code=404, detail="Class not found")
        
        class_data = class_result.data[0]
        location_filter = get_location_filter(user)
        
        # Check location access (unless superadmin)
        if location_filter and class_data.get("location_id") != location_filter:
            raise HTTPException(status_code=403, detail="Access denied to this class")
        
        # Don't allow changing location_id
        payload.pop("location_id", None)
        payload.pop("created_by", None)
        
        # Set updated_by
        payload["updated_by"] = user.get("userId") or user.get("id")
        payload["updated_at"] = datetime.utcnow().isoformat()
        
        result = supabase.table("studio_classes").update(payload).eq("id", class_id).execute()
        
        if result.data and len(result.data) > 0:
            return {"ok": True, "id": class_id}
        raise HTTPException(status_code=500, detail="Failed to update class")
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to update class: {str(e)}")


@router.delete("/classes/{class_id}")
async def delete_class(class_id: str, user=Depends(get_current_user)):
    """Delete a studio class"""
    try:
        supabase = get_client()
        
        # Check if class exists and user has access
        class_result = supabase.table("studio_classes").select("location_id").eq("id", class_id).execute()
        if not class_result.data or len(class_result.data) == 0:
            raise HTTPException(status_code=404, detail="Class not found")
        
        class_data = class_result.data[0]
        location_filter = get_location_filter(user)
        
        # Check location access (unless superadmin)
        if location_filter and class_data.get("location_id") != location_filter:
            raise HTTPException(status_code=403, detail="Access denied to this class")
        
        # First, delete all bookings for this class
        try:
            supabase.table("studio_class_bookings").delete().eq("class_session_id", class_id).execute()
        except Exception as booking_error:
            # Log but don't fail if bookings deletion fails
            print(f"Warning: Failed to delete bookings for class {class_id}: {str(booking_error)}")
        
        # Then delete the class
        result = supabase.table("studio_classes").delete().eq("id", class_id).execute()
        return {"ok": True}
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to delete class: {str(e)}")


@router.get("/bookings")
async def get_bookings(
    class_id: str = Query(None),
    member_id: str = Query(None),
    status: str = Query(None),
    location_id: str = Query(None),
    user=Depends(get_current_user)
):
    """Get studio class bookings"""
    try:
        supabase = get_client()
        location_filter = get_location_filter(user)
        
        # Use provided location_id or user's location
        final_location = location_id if location_id else location_filter
        
        query = supabase.table("studio_class_bookings").select("*")
        
        # Apply filters
        if class_id:
            query = query.eq("class_session_id", class_id)
        if member_id:
            query = query.eq("member_id", member_id)
        if status:
            query = query.eq("status", status)
        if final_location:
            query = query.eq("location_id", final_location)
        
        result = query.execute()
        return result.data if result.data else []
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to fetch bookings: {str(e)}")


@router.get("/instructors")
async def get_instructors(
    location_id: str = Query(None),
    user=Depends(get_current_user)
):
    """Get studio instructors"""
    try:
        supabase = get_client()
        location_filter = get_location_filter(user)
        
        # Use provided location_id or user's location
        final_location = location_id if location_id else location_filter
        
        query = supabase.table("studio_instructors").select("*").eq("status", "active")
        
        # Apply location filter
        if final_location:
            query = query.eq("location_id", final_location)
        
        result = query.execute()
        return result.data if result.data else []
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to fetch instructors: {str(e)}")

