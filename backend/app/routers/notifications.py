from fastapi import APIRouter, Depends
from app.services.supabase import create_doc, list_docs
from app.deps import get_current_user, get_location_filter
from app.services.notifications import send_fcm, send_whatsapp_stub


router = APIRouter(prefix="/notifications", tags=["notifications"])


@router.post("")
async def enqueue_notification(payload: dict, user=Depends(get_current_user)):
    # payload: {title, body, member_id?, channel: 'push'|'whatsapp'|'email', schedule_ts?}
    nid = create_doc("notifications", {**payload, "status": "queued"})
    return {"id": nid}


@router.get("")
async def list_notifications(
    status: str | None = None, 
    read: bool | None = None,
    user=Depends(get_current_user)
):
    """List notifications with optional filters for status and read status."""
    where = []
    if status:
        where.append(("status", "==", status))
    if read is not None:
        where.append(("read", "==", read))
    # Apply location filter (unless superadmin)
    location_filter = get_location_filter(user)
    if location_filter:
        where.append(("location_id", "==", location_filter))
    return list_docs("notifications", limit=500, where=where or None)


@router.post("/{notification_id}/dispatch")
async def dispatch_notification(notification_id: str, channel: str = "push", user=Depends(get_current_user)):
    if channel == "push":
        return send_fcm(notification_id)
    if channel == "whatsapp":
        return send_whatsapp_stub(notification_id)
    return {"ok": False, "reason": "unsupported_channel"}


