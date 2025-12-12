from fastapi import APIRouter, Depends, HTTPException, Query
from app.deps import get_current_user, get_location_filter, require_roles
from app.services.supabase import list_docs, create_doc, get_doc, update_doc, delete_doc
from datetime import datetime
from typing import Optional, List, Dict, Any

router = APIRouter(prefix="/staff", tags=["staff"])


@router.get("", response_model=List[Dict[str, Any]])
async def list_staff(
    role: Optional[str] = None,
    status: Optional[str] = None,
    search: Optional[str] = None,
    location_id: Optional[str] = None,
    user=Depends(get_current_user)
):
    """
    List staff members. 
    Superadmin sees all, others see only their location.
    Staff are stored in the users table with role != 'superadmin' and role != 'member'.
    """
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        location_filter = get_location_filter(user)
        logger.info(f"Fetching staff - role: {role}, status: {status}, location_filter: {location_filter}")
        
        # Build where conditions
        where = []
        
        # Filter by location (unless superadmin)
        if location_filter:
            where.append(("location_id", "==", location_filter))
        elif location_id:
            where.append(("location_id", "==", location_id))
        
        # Filter by role
        if role:
            where.append(("role", "==", role))
        
        # Filter by status (is_active)
        if status:
            if status.lower() == "active":
                where.append(("is_active", "==", True))
            elif status.lower() == "inactive":
                where.append(("is_active", "==", False))
        
        # Get users (staff are users with non-member roles)
        # Pass None if where is empty, otherwise pass the list
        try:
            users = list_docs("users", limit=500, where=where if where else None)
            # Ensure users is a list
            if not isinstance(users, list):
                users = []
        except Exception as e:
            # Log error and return empty list
            logger.error(f"Error fetching users for staff list: {str(e)}", exc_info=True)
            # Return empty list instead of raising error
            return []
        
        # Filter out superadmin and members, and apply search if provided
        staff_list = []
        for user_doc in users:
            user_role = (user_doc.get("role") or "").lower()
            
            # Skip superadmin and members
            if user_role in ["superadmin", "super_admin", "member"]:
                continue
            
            # Apply search filter
            if search:
                search_lower = search.lower()
                name = (user_doc.get("name") or "").lower()
                email = (user_doc.get("email") or "").lower()
                phone = (user_doc.get("phone") or "")
                
                if search_lower not in name and search_lower not in email and search_lower not in phone:
                    continue
            
            # Map user fields to staff fields
            staff_item = {
                "id": user_doc.get("id"),
                "user_id": user_doc.get("id"),  # For compatibility
                "name": user_doc.get("name"),
                "email": user_doc.get("email"),
                "phone": user_doc.get("phone"),
                "role": user_doc.get("role"),
                "status": "active" if user_doc.get("is_active", True) else "inactive",
                "is_active": user_doc.get("is_active", True),
                "location_id": user_doc.get("location_id"),
                "permissions": user_doc.get("permissions", []),
                "hire_date": user_doc.get("created_at"),  # Use created_at as hire_date
                "join_date": user_doc.get("created_at"),
                "created_at": user_doc.get("created_at"),
                "updated_at": user_doc.get("updated_at"),
            }
            staff_list.append(staff_item)
        
        # Return empty list if no staff found (instead of None)
        logger.info(f"Returning {len(staff_list)} staff members")
        return staff_list if staff_list else []
    except Exception as e:
        logger.error(f"Error in list_staff: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to fetch staff: {str(e)}")


@router.get("/{staff_id}")
async def get_staff(staff_id: str, user=Depends(get_current_user)):
    """Get a specific staff member by ID."""
    user_doc = get_doc("users", staff_id)
    if not user_doc:
        raise HTTPException(status_code=404, detail="Staff member not found")
    
    # Check location access (unless superadmin)
    location_filter = get_location_filter(user)
    if location_filter and user_doc.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Access denied to this staff member")
    
    # Map user to staff format
    return {
        "id": user_doc.get("id"),
        "user_id": user_doc.get("id"),
        "name": user_doc.get("name"),
        "email": user_doc.get("email"),
        "phone": user_doc.get("phone"),
        "role": user_doc.get("role"),
        "status": "active" if user_doc.get("is_active", True) else "inactive",
        "is_active": user_doc.get("is_active", True),
        "location_id": user_doc.get("location_id"),
        "permissions": user_doc.get("permissions", []),
        "hire_date": user_doc.get("created_at"),
        "join_date": user_doc.get("created_at"),
        "created_at": user_doc.get("created_at"),
        "updated_at": user_doc.get("updated_at"),
    }


@router.post("")
async def create_staff(payload: dict, user=Depends(require_roles("admin", "superadmin"))):
    """
    Create a new staff member.
    Creates a user record in the users table.
    """
    # Set location_id from user context if not provided
    location_filter = get_location_filter(user)
    if not payload.get("location_id") and location_filter:
        payload["location_id"] = location_filter
    
    # Prepare user data
    user_data = {
        "name": payload.get("name"),
        "email": payload.get("email"),
        "phone": payload.get("phone"),
        "role": payload.get("role", "staff"),
        "location_id": payload.get("location_id"),
        "permissions": payload.get("permissions", []),
        "is_active": payload.get("status") == "active" if payload.get("status") else True,
        "created_at": datetime.utcnow().isoformat(),
        "updated_at": datetime.utcnow().isoformat(),
    }
    
    # Create user (staff member)
    new_id = create_doc("users", user_data)
    
    # Return staff format
    return {
        "id": new_id,
        "user_id": new_id,
        "name": user_data["name"],
        "email": user_data["email"],
        "phone": user_data["phone"],
        "role": user_data["role"],
        "status": "active" if user_data["is_active"] else "inactive",
        "is_active": user_data["is_active"],
        "location_id": user_data["location_id"],
        "permissions": user_data["permissions"],
        "hire_date": user_data["created_at"],
        "join_date": user_data["created_at"],
        "created_at": user_data["created_at"],
        "updated_at": user_data["updated_at"],
    }


@router.patch("/{staff_id}")
async def update_staff(staff_id: str, payload: dict, user=Depends(require_roles("admin", "superadmin"))):
    """
    Update a staff member.
    Updates the user record in the users table.
    """
    # Check if staff exists
    user_doc = get_doc("users", staff_id)
    if not user_doc:
        raise HTTPException(status_code=404, detail="Staff member not found")
    
    # Check location access (unless superadmin)
    user_role = user.get("role")
    user_location_id = user.get("location_id")
    if user_role != "superadmin" and user_doc.get("location_id") != user_location_id:
        raise HTTPException(status_code=403, detail="You can only update staff in your own location")
    
    # Prepare update data
    update_data = {
        "updated_at": datetime.utcnow().isoformat()
    }
    
    if "name" in payload:
        update_data["name"] = payload["name"]
    if "email" in payload:
        update_data["email"] = payload["email"]
    if "phone" in payload:
        update_data["phone"] = payload["phone"]
    if "role" in payload:
        update_data["role"] = payload["role"]
    if "permissions" in payload:
        update_data["permissions"] = payload["permissions"]
    if "status" in payload:
        update_data["is_active"] = payload["status"] == "active"
    if "location_id" in payload:
        # Non-superadmin can only update to their own location
        if user_role != "superadmin" and payload["location_id"] != user_location_id:
            raise HTTPException(status_code=403, detail="You can only assign staff to your own location")
        update_data["location_id"] = payload["location_id"]
    
    # Update user
    update_doc("users", staff_id, update_data)
    
    # Return updated staff
    updated_doc = get_doc("users", staff_id)
    return {
        "id": updated_doc.get("id"),
        "user_id": updated_doc.get("id"),
        "name": updated_doc.get("name"),
        "email": updated_doc.get("email"),
        "phone": updated_doc.get("phone"),
        "role": updated_doc.get("role"),
        "status": "active" if updated_doc.get("is_active", True) else "inactive",
        "is_active": updated_doc.get("is_active", True),
        "location_id": updated_doc.get("location_id"),
        "permissions": updated_doc.get("permissions", []),
        "hire_date": updated_doc.get("created_at"),
        "join_date": updated_doc.get("created_at"),
        "created_at": updated_doc.get("created_at"),
        "updated_at": updated_doc.get("updated_at"),
    }


@router.delete("/{staff_id}")
async def delete_staff(staff_id: str, user=Depends(require_roles("admin", "superadmin"))):
    """
    Delete a staff member.
    Deletes the user record from the users table.
    """
    # Check if staff exists
    user_doc = get_doc("users", staff_id)
    if not user_doc:
        raise HTTPException(status_code=404, detail="Staff member not found")
    
    # Check location access (unless superadmin)
    user_role = user.get("role")
    user_location_id = user.get("location_id")
    if user_role != "superadmin" and user_doc.get("location_id") != user_location_id:
        raise HTTPException(status_code=403, detail="You can only delete staff in your own location")
    
    # Prevent deleting superadmin
    if (user_doc.get("role") or "").lower() in ["superadmin", "super_admin"]:
        raise HTTPException(status_code=400, detail="Cannot delete superadmin")
    
    # Delete user
    delete_doc("users", staff_id)
    
    return {"ok": True}

