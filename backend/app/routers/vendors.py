from datetime import datetime
from fastapi import APIRouter, Depends
from app.services.supabase import create_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user, get_location_filter

router = APIRouter(prefix="/vendors", tags=["vendors"])

@router.get("")
async def get_vendors(user=Depends(get_current_user)):
    location_filter = get_location_filter(user)
    where = [("location_id", "==", location_filter)] if location_filter else None
    return list_docs("vendors", limit=500, where=where)

@router.post("")
async def create_vendor(payload: dict, user=Depends(get_current_user)):
    # Set location_id from user context if not provided
    if not payload.get("location_id"):
        location_id = get_location_filter(user)
        if location_id:
            payload["location_id"] = location_id
        elif user.get("role") not in ("superadmin", "super_admin"):
            from fastapi import HTTPException
            raise HTTPException(status_code=400, detail="location_id is required for non-superadmin users")
    
    payload["created_at"] = datetime.utcnow().isoformat()
    payload["created_by"] = user.get("uid") or user.get("id")
    vendor_id = create_doc("vendors", payload)
    return {"id": vendor_id}

@router.patch("/{vendor_id}")
async def update_vendor(vendor_id: str, payload: dict, user=Depends(get_current_user)):
    update_doc("vendors", vendor_id, payload)
    return {"ok": True}

@router.delete("/{vendor_id}")
async def delete_vendor(vendor_id: str, user=Depends(get_current_user)):
    delete_doc("vendors", vendor_id)
    return {"ok": True}
