from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException, Query
from app.deps import require_roles, get_current_user, get_location_filter
from app.services.firestore import list_docs, create_doc, get_doc, update_doc


router = APIRouter(prefix="/users", tags=["users"])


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


@router.get("")
async def list_users(limit: int = Query(100, ge=1, le=1000), user: dict = Depends(require_roles("admin", "superadmin"))):
    """List users. Superadmin sees all, others see only their location."""
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("users", limit=limit, where=where)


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


