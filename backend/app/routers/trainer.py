from datetime import datetime
from fastapi import APIRouter, Depends
from app.services.firestore import create_doc, get_doc, list_docs, update_doc
from app.deps import get_current_user

router = APIRouter(prefix="/trainer", tags=["trainer"])

@router.get("/profile")
async def get_trainer_profile(user=Depends(get_current_user)):
    profile = get_doc("trainer_profiles", user.get("uid"))
    if not profile:
        return {"uid": user.get("uid")}
    return profile

@router.patch("/profile")
async def update_trainer_profile(payload: dict, user=Depends(get_current_user)):
    uid = user.get("uid")
    existing = get_doc("trainer_profiles", uid)
    if existing:
        update_doc("trainer_profiles", uid, payload)
    else:
        payload["uid"] = uid
        create_doc("trainer_profiles", payload, doc_id=uid)
    return {"ok": True}

@router.get("/leave_applications")
async def get_leave_applications(user=Depends(get_current_user)):
    return list_docs("trainer_leave", limit=500, where=[("trainer_id", "==", user.get("uid"))])

@router.post("/leave_applications")
async def create_leave_application(payload: dict, user=Depends(get_current_user)):
    payload["trainer_id"] = user.get("uid")
    payload["status"] = "pending"
    payload["created_at"] = datetime.utcnow().isoformat()
    leave_id = create_doc("trainer_leave", payload)
    return {"id": leave_id}

@router.patch("/leave_applications/{leave_id}/approve")
async def approve_leave(leave_id: str, payload: dict, user=Depends(get_current_user)):
    payload["approved_by"] = user.get("uid")
    payload["approved_at"] = datetime.utcnow().isoformat()
    update_doc("trainer_leave", leave_id, payload)
    return {"ok": True}

@router.get("/pt_target")
async def get_pt_target(user=Depends(get_current_user)):
    targets = list_docs("pt_targets", limit=100, where=[("trainer_id", "==", user.get("uid"))])
    return targets

@router.get("/active_pt")
async def get_active_pt(user=Depends(get_current_user)):
    sessions = list_docs("pt_sessions", limit=500, where=[("trainer_id", "==", user.get("uid")), ("status", "==", "active")])
    return sessions

@router.get("/expiring_pt")
async def get_expiring_pt(user=Depends(get_current_user)):
    sessions = list_docs("pt_sessions", limit=500, where=[("trainer_id", "==", user.get("uid")), ("status", "==", "expiring")])
    return sessions
