from fastapi import APIRouter, Depends, HTTPException
from app.models.schemas import LocationCreate, Location, LocationUpdate
from app.services.supabase import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user, require_roles
from datetime import datetime

router = APIRouter(prefix="/locations", tags=["locations"])


@router.post("", response_model=dict)
async def create_location(payload: LocationCreate, user=Depends(require_roles("superadmin", "admin"))):
    """Create a new gym location. Only superadmin and admin can create locations."""
    data = payload.model_dump()
    data.update({
        "created_at": datetime.utcnow().isoformat(),
        "updated_at": datetime.utcnow().isoformat()
    })
    new_id = create_doc("locations", data)
    return {"id": new_id}


@router.get("/{location_id}", response_model=Location | dict)
async def get_location(location_id: str, user=Depends(get_current_user)):
    """Get a specific location. All authenticated users can view locations."""
    doc = get_doc("locations", location_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Location not found")
    return doc


@router.get("", response_model=list[Location] | list[dict])
async def list_locations(user=Depends(get_current_user)):
    """List all locations. Superadmin sees all, others see only their assigned location."""
    user_role = user.get("role", "").lower()
    user_location_id = user.get("location_id")
    
    # Superadmin and admin can see all locations
    if user_role in ["superadmin", "super_admin", "admin"]:
        return list_docs("locations", limit=500)
    
    # Other users see only their assigned location
    if user_location_id:
        location = get_doc("locations", user_location_id)
        return [location] if location else []
    
    return []


@router.patch("/{location_id}")
async def update_location(location_id: str, payload: LocationUpdate, user=Depends(require_roles("superadmin", "admin"))):
    """Update a location. Only superadmin and admin can update locations."""
    # Check if location exists
    doc = get_doc("locations", location_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Location not found")
    
    # Non-superadmin users can only update their own location
    user_role = user.get("role")
    user_location_id = user.get("location_id")
    if user_role != "superadmin" and user_location_id != location_id:
        raise HTTPException(status_code=403, detail="You can only update your own location")
    
    update_data = payload.model_dump(exclude_unset=True)
    update_data["updated_at"] = datetime.utcnow().isoformat()
    update_doc("locations", location_id, update_data)
    return {"ok": True}


@router.delete("/{location_id}")
async def delete_location(location_id: str, user=Depends(require_roles("superadmin"))):
    """Delete a location. Only superadmin can delete locations."""
    doc = get_doc("locations", location_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Location not found")
    
    # Check if location has any members
    members = list_docs("members", limit=1, where=[("location_id", "==", location_id)])
    if members:
        raise HTTPException(status_code=400, detail="Cannot delete location with existing members")
    
    delete_doc("locations", location_id)
    return {"ok": True}

