from fastapi import APIRouter, Depends, HTTPException
from app.models.schemas import MemberCreate, Member
from app.services.supabase import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user, get_location_filter


router = APIRouter(prefix="/members", tags=["members"])


@router.post("", response_model=dict)
async def create_member(payload: dict, user=Depends(get_current_user)):
    """
    Create a new member with comprehensive form data.
    Accepts full member registration payload including all form fields.
    """
    # Validate required fields
    if not payload.get("first_name") and not payload.get("name") and not payload.get("full_name"):
        raise HTTPException(status_code=422, detail="Name is required (first_name, name, or full_name)")
    if not payload.get("phone"):
        raise HTTPException(status_code=422, detail="Phone is required")
    
    # Normalize name fields - support multiple formats
    if payload.get("full_name") and not payload.get("first_name"):
        name_parts = payload["full_name"].split(" ", 1)
        payload["first_name"] = name_parts[0]
        payload["last_name"] = name_parts[1] if len(name_parts) > 1 else ""
    elif payload.get("name") and not payload.get("first_name"):
        name_parts = payload["name"].split(" ", 1)
        payload["first_name"] = name_parts[0]
        payload["last_name"] = name_parts[1] if len(name_parts) > 1 else ""
    
    # Set default status
    if not payload.get("status"):
        payload["status"] = "active"
    if not payload.get("membership_status"):
        payload["membership_status"] = "active"
    
    # Set location_id from user context if not provided
    if not payload.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            payload["location_id"] = location_id
        elif user.get("role") not in ("superadmin", "super_admin"):
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    
    # Set created_by from user context
    if not payload.get("created_by") and not payload.get("registered_by"):
        user_id = user.get("uid") or user.get("id") or user.get("userId")
        if user_id:
            payload["created_by"] = user_id
            payload["registered_by"] = user_id
    
    # Set timestamps
    from datetime import datetime
    if not payload.get("created_at"):
        payload["created_at"] = datetime.utcnow().isoformat()
    if not payload.get("updated_at"):
        payload["updated_at"] = datetime.utcnow().isoformat()
    
    new_id = create_doc("members", payload)
    return {"id": new_id}


@router.get("/{member_id}", response_model=Member | dict)
async def get_member(member_id: str, user=Depends(get_current_user)):
    doc = get_doc("members", member_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Member not found")
    
    # Check location access (unless superadmin)
    location_filter = get_location_filter(user)
    if location_filter and doc.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Access denied to this member")
    
    return doc


@router.get("", response_model=list[Member] | list[dict])
async def list_members(
    search: str = None,
    status: str = None,
    location_id: str = None,
    user=Depends(get_current_user)
):
    """Get all members with optional filters"""
    from app.services.supabase_client import get_client
    
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    # Use explicit location_id if provided (for super admins), otherwise use user's location
    final_location = location_id if location_id else location_filter
    
    # Build query
    query = supabase.table("members").select("*").order("created_at", desc=True).limit(500)
    
    # Apply location filter
    if final_location:
        query = query.eq("location_id", final_location)
    
    # Apply status filter
    if status:
        query = query.eq("status", status)
    
    result = query.execute()
    members = result.data if result.data else []
    
    # Apply search filter (client-side for name, email, phone)
    if search:
        search_lower = search.lower()
        members = [
            m for m in members
            if (
                (m.get("first_name", "") or "").lower().find(search_lower) >= 0 or
                (m.get("last_name", "") or "").lower().find(search_lower) >= 0 or
                (m.get("email", "") or "").lower().find(search_lower) >= 0 or
                (m.get("phone", "") or "").find(search) >= 0
            )
        ]
    
    return members


@router.get("/count")
async def get_members_count(
    location_id: str = None,
    user=Depends(get_current_user)
):
    """Get total count of members for generating sequential IDs"""
    from app.services.supabase_client import get_client
    
    supabase = get_client()
    location_filter = get_location_filter(user)
    
    # Use provided location_id or user's location
    final_location = location_id if location_id else location_filter
    
    query = supabase.table("members").select("id", count="exact")
    
    if final_location:
        query = query.eq("location_id", final_location)
    
    result = query.execute()
    count = result.count if hasattr(result, 'count') else len(result.data or [])
    
    return {"count": count}


@router.patch("/{member_id}")
async def update_member(member_id: str, payload: dict, user=Depends(get_current_user)):
    # Check location access (unless superadmin)
    doc = get_doc("members", member_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Member not found")
    
    location_filter = get_location_filter(user)
    if location_filter and doc.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Access denied to this member")
    
    update_doc("members", member_id, payload)
    return {"ok": True}


@router.delete("/{member_id}")
async def delete_member(member_id: str, user=Depends(get_current_user)):
    # Check location access (unless superadmin)
    doc = get_doc("members", member_id)
    if not doc:
        raise HTTPException(status_code=404, detail="Member not found")
    
    location_filter = get_location_filter(user)
    if location_filter and doc.get("location_id") != location_filter:
        raise HTTPException(status_code=403, detail="Access denied to this member")
    
    delete_doc("members", member_id)
    return {"ok": True}


