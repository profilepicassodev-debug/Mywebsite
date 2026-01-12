"""
Roles Router
Provides role information for dropdowns and role management
"""
from fastapi import APIRouter, Depends, HTTPException
from typing import List, Dict, Any
import logging

from app.deps import get_current_user
from app.services.supabase_client import get_supabase_client

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/roles", tags=["roles"])


@router.get("/dropdown")
async def get_roles_for_dropdown(
    include_member: bool = False,
    user: dict = Depends(get_current_user)
) -> List[Dict[str, Any]]:
    """
    Get all active roles for dropdown selection
    
    Args:
        include_member: Whether to include member role (default: False)
    
    Returns:
        List of roles with code, name, description, and display order
    """
    try:
        supabase = get_supabase_client()
        
        query = supabase.table("user_roles")\
            .select("role_code, role_name, description, display_order, requires_location")\
            .eq("is_active", True)
        
        if not include_member:
            query = query.neq("role_code", "member")
        
        result = query.order("display_order").order("role_name").execute()
        
        if result.data:
            return result.data
        
        # Fallback: Return hardcoded roles if table doesn't exist
        roles = [
            {"role_code": "front_desk", "role_name": "Front Desk", "description": "Front desk staff", "display_order": 1, "requires_location": True},
            {"role_code": "back_office", "role_name": "Back Office", "description": "Back office staff", "display_order": 2, "requires_location": True},
            {"role_code": "accountant", "role_name": "Accountant", "description": "Accountant", "display_order": 3, "requires_location": True},
            {"role_code": "pt_manager", "role_name": "PT Manager", "description": "Personal Trainer Manager", "display_order": 4, "requires_location": True},
            {"role_code": "trainer", "role_name": "Trainer", "description": "General trainer", "display_order": 5, "requires_location": True},
            {"role_code": "nutritionist", "role_name": "Nutritionist", "description": "Nutritionist", "display_order": 6, "requires_location": True},
            {"role_code": "cafe_staff", "role_name": "Cafe Staff", "description": "Cafe staff", "display_order": 7, "requires_location": True},
            {"role_code": "floor_supervisor", "role_name": "Floor Supervisor", "description": "Floor supervisor", "display_order": 8, "requires_location": True},
            {"role_code": "manager", "role_name": "Manager", "description": "Branch manager", "display_order": 9, "requires_location": True},
            {"role_code": "studio_manager", "role_name": "Studio Manager", "description": "Studio manager", "display_order": 10, "requires_location": True},
            {"role_code": "admin", "role_name": "Administrator", "description": "Location administrator", "display_order": 11, "requires_location": True},
            {"role_code": "superadmin", "role_name": "Super Admin", "description": "Super administrator", "display_order": 12, "requires_location": False},
        ]
        
        if include_member:
            roles.append({"role_code": "member", "role_name": "Member", "description": "Gym member", "display_order": 99, "requires_location": True})
        
        return roles
        
    except Exception as e:
        logger.error(f"Error fetching roles: {e}")
        # Return fallback roles
        return [
            {"role_code": "front_desk", "role_name": "Front Desk", "description": "Front desk staff", "display_order": 1},
            {"role_code": "back_office", "role_name": "Back Office", "description": "Back office staff", "display_order": 2},
            {"role_code": "accountant", "role_name": "Accountant", "description": "Accountant", "display_order": 3},
            {"role_code": "pt_manager", "role_name": "PT Manager", "description": "Personal Trainer Manager", "display_order": 4},
            {"role_code": "trainer", "role_name": "Trainer", "description": "General trainer", "display_order": 5},
            {"role_code": "nutritionist", "role_name": "Nutritionist", "description": "Nutritionist", "display_order": 6},
            {"role_code": "cafe_staff", "role_name": "Cafe Staff", "description": "Cafe staff", "display_order": 7},
            {"role_code": "floor_supervisor", "role_name": "Floor Supervisor", "description": "Floor supervisor", "display_order": 8},
            {"role_code": "manager", "role_name": "Manager", "description": "Branch manager", "display_order": 9},
            {"role_code": "studio_manager", "role_name": "Studio Manager", "description": "Studio manager", "display_order": 10},
            {"role_code": "admin", "role_name": "Administrator", "description": "Location administrator", "display_order": 11},
            {"role_code": "superadmin", "role_name": "Super Admin", "description": "Super administrator", "display_order": 12},
        ]


@router.get("/all")
async def get_all_roles(
    user: dict = Depends(get_current_user)
) -> List[Dict[str, Any]]:
    """
    Get all roles (including inactive)
    Admin only
    """
    try:
        user_role = user.get("role", "").lower()
        if user_role not in ["admin", "superadmin", "super_admin"]:
            raise HTTPException(status_code=403, detail="Not authorized")
        
        supabase = get_supabase_client()
        result = supabase.table("user_roles")\
            .select("*")\
            .order("display_order")\
            .execute()
        
        return result.data if result.data else []
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error fetching all roles: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/{role_code}")
async def get_role_details(
    role_code: str,
    user: dict = Depends(get_current_user)
) -> Dict[str, Any]:
    """
    Get details for a specific role
    """
    try:
        supabase = get_supabase_client()
        result = supabase.table("user_roles")\
            .select("*")\
            .eq("role_code", role_code)\
            .single()\
            .execute()
        
        if result.data:
            return result.data
        
        raise HTTPException(status_code=404, detail="Role not found")
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error fetching role details: {e}")
        raise HTTPException(status_code=500, detail=str(e))
