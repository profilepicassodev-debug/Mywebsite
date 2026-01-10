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
        
        # Filter by read status - check both read_at and read column
        if read is not None:
            if read:
                # Check if either read_at is not null OR read is true
                query = query.or_("read_at.not.is.null,read.eq.true")
            else:
                # Check if both read_at is null AND read is false/null
                query = query.is_("read_at", "null").eq("read", False)
        
        # Apply location filter if available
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


@router.patch("/{notification_id}/read")
async def mark_notification_read(notification_id: str, user=Depends(get_current_user)):
    """Mark a single notification as read."""
    import logging
    from datetime import datetime
    from app.services.supabase_client import get_client
    
    logger = logging.getLogger(__name__)
    
    try:
        supabase = get_client()
        user_id = user.get("userId") or user.get("id")
        
        # Verify the notification belongs to the user
        notification = supabase.table("notifications").select("user_id").eq("id", notification_id).execute()
        
        if not notification.data:
            raise HTTPException(status_code=404, detail="Notification not found")
        
        if notification.data[0].get("user_id") != user_id:
            raise HTTPException(status_code=403, detail="Not authorized to mark this notification as read")
        
        # Update both read_at timestamp and read boolean
        result = supabase.table("notifications").update({
            "read_at": datetime.utcnow().isoformat(),
            "read": True
        }).eq("id", notification_id).execute()
        
        return {"ok": True, "message": "Notification marked as read"}
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error marking notification as read: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to mark notification as read: {str(e)}")


@router.post("/read-all")
async def mark_all_notifications_read(user=Depends(get_current_user)):
    """Mark all unread notifications for the current user as read."""
    import logging
    from datetime import datetime
    from app.services.supabase_client import get_client
    
    logger = logging.getLogger(__name__)
    
    try:
        supabase = get_client()
        user_id = user.get("userId") or user.get("id")
        
        if not user_id:
            raise HTTPException(status_code=400, detail="User ID not found")
        
        # Build query for unread notifications
        query = supabase.table("notifications").select("id").eq("user_id", user_id).is_("read_at", "null")
        
        # Note: location_id may not exist in notifications table, so we'll skip location filter for now
        # If location_id is added to notifications table in the future, uncomment below:
        # location_filter = get_location_filter(user)
        # if location_filter:
        #     query = query.eq("location_id", location_filter)
        
        unread_notifications = query.execute()
        
        if not unread_notifications.data:
            return {"ok": True, "message": "No unread notifications", "count": 0}
        
        # Update all unread notifications
        update_query = supabase.table("notifications").update({
            "read_at": datetime.utcnow().isoformat(),
            "read": True
        }).eq("user_id", user_id).is_("read_at", "null")
        
        result = update_query.execute()
        
        count = len(unread_notifications.data)
        return {"ok": True, "message": f"Marked {count} notifications as read", "count": count}
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error marking all notifications as read: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to mark all notifications as read: {str(e)}")


@router.delete("/clear-all")
async def clear_all_notifications(user=Depends(get_current_user)):
    """Delete all notifications for the current user."""
    import logging
    from app.services.supabase_client import get_client
    
    logger = logging.getLogger(__name__)
    
    try:
        supabase = get_client()
        user_id = user.get("userId") or user.get("id")
        
        if not user_id:
            raise HTTPException(status_code=400, detail="User ID not found")
        
        # Delete all notifications for the user
        result = supabase.table("notifications").delete().eq("user_id", user_id).execute()
        
        count = len(result.data) if result.data else 0
        return {"ok": True, "message": f"Cleared {count} notifications", "count": count}
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error clearing all notifications: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to clear all notifications: {str(e)}")

