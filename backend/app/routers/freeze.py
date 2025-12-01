from fastapi import APIRouter, Depends, HTTPException
from app.models.schemas import FreezeCreate
from app.services.firestore import create_doc, list_docs, get_doc
from app.deps import get_current_user, require_roles, get_location_filter
from app.services.firestore import update_doc


router = APIRouter(prefix="/freezes", tags=["freeze"])


@router.post("")
async def create_freeze(payload: FreezeCreate, user=Depends(get_current_user)):
    data = payload.model_dump()
    # Set location_id from user context if not provided
    # Get member's location_id from member document
    member_doc = get_doc("members", payload.member_id) if hasattr(payload, 'member_id') else None
    if member_doc and member_doc.get("location_id"):
        data["location_id"] = member_doc.get("location_id")
    elif not data.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            data["location_id"] = location_id
        elif user.get("role") != "superadmin":
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    data.update({"status": "pending", "created_by": user.get("uid")})
    fid = create_doc("freezes", data)
    return {"id": fid}


@router.get("")
async def list_freezes(status: str | None = None, user=Depends(get_current_user)):
    where = []
    if status:
        where.append(("status", "==", status))
    # Apply location filter (unless superadmin)
    location_filter = get_location_filter(user)
    if location_filter:
        where.append(("location_id", "==", location_filter))
    return list_docs("freezes", limit=500, where=where or None)


@router.patch("/{freeze_id}/approve")
async def approve_freeze(freeze_id: str, user=Depends(require_roles("admin", "frontdesk"))):
    update_doc("freezes", freeze_id, {"status": "active", "approved_by": user.get("uid")})
    return {"ok": True}


@router.patch("/{freeze_id}/reject")
async def reject_freeze(freeze_id: str, reason: str | None = None, user=Depends(require_roles("admin", "frontdesk"))):
    update_doc("freezes", freeze_id, {"status": "rejected", "reason": reason, "approved_by": user.get("uid")})
    return {"ok": True}


