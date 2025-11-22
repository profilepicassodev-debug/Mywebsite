from datetime import datetime
from fastapi import APIRouter, Depends
from app.services.firestore import create_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user

router = APIRouter(prefix="/vendors", tags=["vendors"])

@router.get("")
async def get_vendors(user=Depends(get_current_user)):
    return list_docs("vendors", limit=500)

@router.post("")
async def create_vendor(payload: dict, user=Depends(get_current_user)):
    payload["created_at"] = datetime.utcnow().isoformat()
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
