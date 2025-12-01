from fastapi import APIRouter, Depends, HTTPException
from app.models.schemas import MemberCreate, Member
from app.services.firestore import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user, get_location_filter


router = APIRouter(prefix="/members", tags=["members"])


@router.post("", response_model=dict)
async def create_member(payload: MemberCreate, user=Depends(get_current_user)):
    data = payload.model_dump()
    data.update({"status": "active"})
    
    # Set location_id from user context if not provided
    if not data.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            data["location_id"] = location_id
        elif user.get("role") != "superadmin":
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    
    new_id = create_doc("members", data)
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
async def list_members(user=Depends(get_current_user)):
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("members", limit=500, where=where)


@router.patch("/{member_id}")
async def update_member(member_id: str, payload: dict, user=Depends(get_current_user)):
    update_doc("members", member_id, payload)
    return {"ok": True}


@router.delete("/{member_id}")
async def delete_member(member_id: str, user=Depends(get_current_user)):
    delete_doc("members", member_id)
    return {"ok": True}


