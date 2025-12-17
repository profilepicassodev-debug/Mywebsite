from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException, Query
from pydantic import BaseModel, EmailStr
from typing import Optional
import bcrypt
from app.deps import require_roles, get_current_user, get_location_filter
from app.services.supabase import list_docs, create_doc, get_doc, update_doc


router = APIRouter(prefix="/users", tags=["users"])


class UserCreate(BaseModel):
    name: str
    email: EmailStr
    password: str
    role: str
    phone: Optional[str] = None
    location_id: Optional[str] = None
    is_active: bool = True


# IMPORTANT: Specific routes must come before parameterized routes
@router.post("")
async def create_user(
    user_data: UserCreate,
    user: dict = Depends(require_roles("admin", "superadmin"))
):
    """Create a new system user."""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        # Check if email already exists
        existing_users = list_docs("users", limit=1000, where=[("email", "ilike", user_data.email)])
        if existing_users:
            raise HTTPException(status_code=400, detail="User with this email already exists")
        
        # Set location_id from user context if not provided and user is not superadmin
        location_filter = get_location_filter(user)
        location_id = user_data.location_id
        if not location_id and location_filter:
            location_id = location_filter
        elif not location_id and user.get("role") != "superadmin":
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
        
        # Hash password
        password_hash = bcrypt.hashpw(user_data.password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
        
        # Validate role (ensure it's not the removed 'operations' role)
        valid_roles = ['admin', 'super_admin', 'superadmin', 'accountant', 'front_desk', 'back_office', 
                      'pt_manager', 'trainer', 'nutritionist', 'cafe', 'studio_manager']
        if user_data.role not in valid_roles:
            raise HTTPException(status_code=400, detail=f"Invalid role: {user_data.role}. Valid roles: {', '.join(valid_roles)}")
        
        # Prepare user data
        new_user_data = {
            "name": user_data.name,
            "email": user_data.email.lower(),  # Store email in lowercase
            "password": password_hash,
            "role": user_data.role,
            "is_active": user_data.is_active,
            # permissions will use database default '[]'
        }
        
        # Add optional fields only if they have values
        if user_data.phone:
            new_user_data["phone"] = user_data.phone
        if location_id:
            new_user_data["location_id"] = location_id
        
        # Don't set created_at/updated_at - let database defaults handle them
        
        # Create user
        new_user_id = create_doc("users", new_user_data)
        
        logger.info(f"Created new user: {new_user_id} ({user_data.email})")
        
        # Fetch the created user to return complete data
        created_user = get_doc("users", new_user_id)
        if not created_user:
            raise HTTPException(status_code=500, detail="User created but could not be retrieved")
        
        # Return created user (without password)
        return {
            "id": created_user.get("id"),
            "name": created_user.get("name"),
            "email": created_user.get("email"),
            "phone": created_user.get("phone"),
            "role": created_user.get("role"),
            "location_id": created_user.get("location_id"),
            "is_active": created_user.get("is_active", True),
            "created_at": created_user.get("created_at"),
        }
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error creating user: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to create user: {str(e)}")


@router.get("")
async def list_users(
    limit: int = Query(100, ge=1, le=1000),
    role: str = Query(None, description="Filter by role"),
    search: str = Query(None, description="Search by name or email"),
    user: dict = Depends(require_roles("admin", "superadmin"))
):
    """List users. Superadmin sees all, others see only their location."""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        location_filter = get_location_filter(user)
        where = []
        
        # Filter by location (unless superadmin)
        if location_filter:
            where.append(("location_id", "==", location_filter))
        
        # Filter by role
        if role:
            where.append(("role", "==", role))
        
        # Get users
        users = list_docs("users", limit=limit, where=where if where else None)
        
        # Ensure users is a list
        if not isinstance(users, list):
            users = []
        
        # Apply search filter (client-side filtering for text search)
        if search:
            search_lower = search.lower()
            users = [
                u for u in users
                if search_lower in (u.get("name") or "").lower()
                or search_lower in (u.get("email") or "").lower()
                or search_lower in (u.get("phone") or "").lower()
            ]
        
        logger.info(f"Returning {len(users)} users")
        return users
    except Exception as e:
        logger.error(f"Error fetching users: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to fetch users: {str(e)}")


@router.post("/{uid}/role")
async def set_role(uid: str, role: str, location_id: str | None = None, user: dict = Depends(require_roles("admin", "superadmin"))):
    try:
        # Check if user can assign to this location
        user_location_id = user.get("location_id")
        user_role = user.get("role")
        
        # Non-superadmin can only assign users to their own location
        if user_role != "superadmin" and location_id and location_id != user_location_id:
            raise HTTPException(status_code=403, detail="You can only assign users to your own location")
        
        # If location_id not provided and user is not superadmin, use their location
        if not location_id and user_role != "superadmin":
            location_id = user_location_id
        
        update_data = {"role": role, "updated_at": datetime.utcnow().isoformat()}
        if location_id:
            update_data["location_id"] = location_id
        
        update_doc("users", uid, update_data)
        return {"ok": True}
    except Exception as exc:  # noqa: BLE001
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.post("/{uid}/location")
async def set_user_location(uid: str, location_id: str, user: dict = Depends(require_roles("superadmin", "admin"))):
    """Assign a user to a location. Only superadmin can assign to any location."""
    user_role = user.get("role")
    user_location_id = user.get("location_id")
    
    # Non-superadmin can only assign to their own location
    if user_role != "superadmin" and location_id != user_location_id:
        raise HTTPException(status_code=403, detail="You can only assign users to your own location")
    
    # Verify location exists
    location_doc = get_doc("locations", location_id)
    if not location_doc:
        raise HTTPException(status_code=404, detail="Location not found")
    
    update_doc("users", uid, {"location_id": location_id, "updated_at": datetime.utcnow().isoformat()})
    return {"ok": True}


@router.get("/audit_trail")
async def get_audit_trail(
    action_type: str = Query(None, description="Filter by action type"),
    limit: int = Query(100, ge=1, le=1000),
    user: dict = Depends(require_roles("admin", "superadmin"))
):
    """Get audit trail logs. Superadmin sees all, others see only their location."""
    where = []
    if action_type:
        where.append(("action_type", "==", action_type))
    # Apply location filter (unless superadmin)
    location_filter = get_location_filter(user)
    if location_filter:
        where.append(("location_id", "==", location_filter))
    logs = list_docs("audit_logs", limit=limit, where=where or None)
    return logs


def log_audit_action(user_id: str, action_type: str, description: str, resource_id: str = None, ip_address: str = None):
    """Helper function to log audit actions"""
    log_data = {
        "user_id": user_id,
        "user_name": None,  # Can be populated from user profile
        "action_type": action_type,
        "description": description,
        "resource_id": resource_id,
        "ip_address": ip_address,
        "timestamp": datetime.utcnow().isoformat()
    }
    create_doc("audit_logs", log_data)
