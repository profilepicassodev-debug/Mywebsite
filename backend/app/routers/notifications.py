from fastapi import APIRouter, Depends
from app.services.firestore import create_doc, list_docs
from app.deps import get_current_user
from app.services.notifications import send_fcm, send_whatsapp_stub


router = APIRouter(prefix="/notifications", tags=["notifications"])


@router.post("")
async def enqueue_notification(payload: dict, user=Depends(get_current_user)):
    # payload: {title, body, member_id?, channel: 'push'|'whatsapp'|'email', schedule_ts?}
    nid = create_doc("notifications", {**payload, "status": "queued"})
    return {"id": nid}


@router.get("")
async def list_notifications(status: str | None = None, user=Depends(get_current_user)):
    where = [("status", "==", status)] if status else None
    return list_docs("notifications", limit=500, where=where)


@router.post("/{notification_id}/dispatch")
async def dispatch_notification(notification_id: str, channel: str = "push", user=Depends(get_current_user)):
    if channel == "push":
        return send_fcm(notification_id)
    if channel == "whatsapp":
        return send_whatsapp_stub(notification_id)
    return {"ok": False, "reason": "unsupported_channel"}


