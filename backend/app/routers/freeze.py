from fastapi import APIRouter, Depends
from app.models.schemas import FreezeCreate
from app.services.firestore import create_doc, list_docs
from app.deps import get_current_user, require_roles
from app.services.firestore import update_doc


router = APIRouter(prefix="/freezes", tags=["freeze"])


@router.post("")
async def create_freeze(payload: FreezeCreate, user=Depends(get_current_user)):
    data = payload.model_dump()
    data.update({"status": "pending", "created_by": user.get("uid")})
    fid = create_doc("freezes", data)
    return {"id": fid}


@router.get("")
async def list_freezes(status: str | None = None, user=Depends(get_current_user)):
    where = [("status", "==", status)] if status else None
    return list_docs("freezes", limit=500, where=where)


@router.patch("/{freeze_id}/approve")
async def approve_freeze(freeze_id: str, user=Depends(require_roles("admin", "frontdesk"))):
    update_doc("freezes", freeze_id, {"status": "active", "approved_by": user.get("uid")})
    return {"ok": True}


@router.patch("/{freeze_id}/reject")
async def reject_freeze(freeze_id: str, reason: str | None = None, user=Depends(require_roles("admin", "frontdesk"))):
    update_doc("freezes", freeze_id, {"status": "rejected", "reason": reason, "approved_by": user.get("uid")})
    return {"ok": True}


