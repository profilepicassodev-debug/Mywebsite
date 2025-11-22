from datetime import datetime
from fastapi import APIRouter, Depends
from app.services.firestore import create_doc, list_docs, update_doc, delete_doc
from app.deps import get_current_user

router = APIRouter(prefix="/maintenance", tags=["maintenance"])

@router.get("/vendors")
async def get_vendors(user=Depends(get_current_user)):
    return list_docs("maintenance_vendors", limit=500)

@router.post("/vendors")
async def create_vendor(payload: dict, user=Depends(get_current_user)):
    payload["created_at"] = datetime.utcnow().isoformat()
    vendor_id = create_doc("maintenance_vendors", payload)
    return {"id": vendor_id}

@router.patch("/vendors/{vendor_id}")
async def update_vendor(vendor_id: str, payload: dict, user=Depends(get_current_user)):
    update_doc("maintenance_vendors", vendor_id, payload)
    return {"ok": True}

@router.delete("/vendors/{vendor_id}")
async def delete_vendor(vendor_id: str, user=Depends(get_current_user)):
    delete_doc("maintenance_vendors", vendor_id)
    return {"ok": True}

@router.get("/reports")
async def get_maintenance_reports(user=Depends(get_current_user)):
    return list_docs("maintenance_reports", limit=500)

@router.post("/reports")
async def create_maintenance_report(payload: dict, user=Depends(get_current_user)):
    payload["created_by"] = user.get("uid")
    payload["created_at"] = datetime.utcnow().isoformat()
    report_id = create_doc("maintenance_reports", payload)
    return {"id": report_id}

@router.get("/checklist")
async def get_maintenance_checklist(user=Depends(get_current_user)):
    return list_docs("maintenance_checklist", limit=500)

@router.post("/checklist")
async def create_maintenance_checklist(payload: dict, user=Depends(get_current_user)):
    payload["created_at"] = datetime.utcnow().isoformat()
    checklist_id = create_doc("maintenance_checklist", payload)
    return {"id": checklist_id}

@router.patch("/checklist/{checklist_id}")
async def update_maintenance_checklist(checklist_id: str, payload: dict, user=Depends(get_current_user)):
    update_doc("maintenance_checklist", checklist_id, payload)
    return {"ok": True}
