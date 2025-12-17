from fastapi import APIRouter, Depends, HTTPException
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
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        from app.services.supabase_client import get_client
        supabase = get_client()
        user_id = user.get("userId") or user.get("id")
        
        # Build query
        query = supabase.table("notifications").select("*")
        
        # Filter by user_id (notifications are user-specific)
        if user_id:
            query = query.eq("user_id", user_id)
        
        # Filter by status
        if status:
            query = query.eq("status", status)
        
        # Filter by read status - check if read_at is null (not read) or not null (read)
        if read is not None:
            if read:
                query = query.not_.is_("read_at", "null")
            else:
                query = query.is_("read_at", "null")
        
        # Apply location filter (unless superadmin)
        location_filter = get_location_filter(user)
        if location_filter:
            query = query.eq("location_id", location_filter)
        
        result = query.order("created_at", desc=True).limit(500).execute()
        return result.data if result.data else []
    except Exception as e:
        logger.error(f"Error fetching notifications: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to fetch notifications: {str(e)}")


@router.post("/{notification_id}/dispatch")
async def dispatch_notification(notification_id: str, channel: str = "push", user=Depends(get_current_user)):
    if channel == "push":
        return send_fcm(notification_id)
    if channel == "whatsapp":
        return send_whatsapp_stub(notification_id)
    return {"ok": False, "reason": "unsupported_channel"}


