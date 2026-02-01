from fastapi import APIRouter, Depends, HTTPException, Query
from typing import Optional, List
from pydantic import BaseModel
from datetime import datetime

from app.services.supabase import create_doc, list_docs
from app.deps import get_current_user, get_location_filter
from app.services.notifications import send_fcm, send_whatsapp_stub
import logging

logger = logging.getLogger(__name__)

# Optional import for notification service - don't fail if it doesn't exist
try:
    from app.services.notification_service import get_notification_service
    NOTIFICATION_SERVICE_AVAILABLE = True
except ImportError:
    NOTIFICATION_SERVICE_AVAILABLE = False
    logger.warning("Notification service not available - some endpoints may not work")

router = APIRouter(prefix="/notifications", tags=["notifications"])


# =====================================================
# PYDANTIC MODELS
# =====================================================

class NotificationCreate(BaseModel):
    """Model for creating a notification"""
    user_id: str
    title: str
    message: str
    notification_type_code: str
    priority: Optional[str] = "medium"
    action_url: Optional[str] = None
    action_label: Optional[str] = None
    metadata: Optional[dict] = None
    expires_at: Optional[datetime] = None
    channels: Optional[List[str]] = None


class NotificationPreferences(BaseModel):
    """Model for notification preferences"""
    notification_type_code: str
    enabled: bool = True
    channels: Optional[List[str]] = None
    frequency: Optional[str] = "immediate"


@router.post("")
async def enqueue_notification(payload: dict, user=Depends(get_current_user)):
    # payload: {title, body, member_id?, channel: 'push'|'whatsapp'|'email', schedule_ts?}
    nid = create_doc("notifications", {**payload, "status": "queued"})
    return {"id": nid}


@router.get("")
async def list_notifications(
    status: str | None = Query(None), 
    read: bool | None = Query(None),
    user=Depends(get_current_user)
):
    """List notifications with optional filters for status and read status."""
    import logging
    logger = logging.getLogger(__name__)
    
    try:
        from app.services.supabase_client import get_client
        supabase = get_client()
        user_id = user.get("userId") or user.get("id")
        
        if not user_id:
            logger.warning(f"No user_id found in user context: {user}")
            return []
        
        # Build query
        query = supabase.table("notifications").select("*")
        
        # Filter by user_id (notifications are user-specific)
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
        
        # Apply location filter if available (but don't fail if column doesn't exist)
        try:
            location_filter = get_location_filter(user)
            if location_filter:
                query = query.eq("location_id", location_filter)
        except Exception as loc_error:
            logger.warning(f"Could not apply location filter: {str(loc_error)}")
        
        result = query.order("created_at", desc=True).limit(500).execute()
        return result.data if result.data else []
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error fetching notifications: {str(e)}", exc_info=True)
        # Return empty array instead of 500 to prevent frontend errors
        return []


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


# =====================================================
# ENHANCED NOTIFICATION ENDPOINTS
# =====================================================

@router.post("/v2/create")
async def create_notification_v2(
    notification: NotificationCreate,
    user=Depends(get_current_user)
):
    """Create a new notification with enhanced features"""
    if not NOTIFICATION_SERVICE_AVAILABLE:
        raise HTTPException(status_code=503, detail="Notification service not available")
    try:
        notification_service = get_notification_service()
        
        result = await notification_service.create_notification(
            user_id=notification.user_id,
            title=notification.title,
            message=notification.message,
            notification_type_code=notification.notification_type_code,
            priority=notification.priority,
            action_url=notification.action_url,
            action_label=notification.action_label,
            metadata=notification.metadata,
            expires_at=notification.expires_at,
            channels=notification.channels
        )
        
        if result:
            return {"ok": True, "notification": result}
        else:
            raise HTTPException(status_code=400, detail="Failed to create notification")
            
    except Exception as e:
        logger.error(f"Error creating notification: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/v2/list")
async def list_notifications_v2(
    unread_only: bool = Query(False),
    limit: int = Query(50, le=100),
    offset: int = Query(0),
    user=Depends(get_current_user)
):
    """Get notifications for current user with pagination"""
    if not NOTIFICATION_SERVICE_AVAILABLE:
        # Fallback to basic endpoint
        return await list_notifications(read=not unread_only if unread_only else None, user=user)
    try:
        user_id = user.get("userId") or user.get("id")
        
        if not user_id:
            raise HTTPException(status_code=400, detail="User ID not found")
        
        notification_service = get_notification_service()
        
        notifications = await notification_service.get_user_notifications(
            user_id=user_id,
            unread_only=unread_only,
            limit=limit,
            offset=offset
        )
        
        return {"ok": True, "notifications": notifications, "count": len(notifications)}
        
    except Exception as e:
        logger.error(f"Error listing notifications: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/v2/unread-count")
async def get_unread_count_v2(user=Depends(get_current_user)):
    """Get unread notification count by priority"""
    try:
        user_id = user.get("userId") or user.get("id")
        
        if not user_id:
            raise HTTPException(status_code=400, detail="User ID not found")
        
        notification_service = get_notification_service()
        
        count = await notification_service.get_unread_count(user_id)
        
        return {"ok": True, **count}
        
    except Exception as e:
        logger.error(f"Error getting unread count: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.patch("/v2/{notification_id}/read")
async def mark_as_read_v2(
    notification_id: str,
    user=Depends(get_current_user)
):
    """Mark notification as read"""
    try:
        user_id = user.get("userId") or user.get("id")
        
        if not user_id:
            raise HTTPException(status_code=400, detail="User ID not found")
        
        notification_service = get_notification_service()
        
        success = await notification_service.mark_as_read(notification_id, user_id)
        
        if success:
            return {"ok": True, "message": "Notification marked as read"}
        else:
            raise HTTPException(status_code=404, detail="Notification not found")
            
    except Exception as e:
        logger.error(f"Error marking notification as read: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.patch("/v2/{notification_id}/dismiss")
async def dismiss_notification(
    notification_id: str,
    user=Depends(get_current_user)
):
    """Dismiss notification"""
    try:
        user_id = user.get("userId") or user.get("id")
        
        if not user_id:
            raise HTTPException(status_code=400, detail="User ID not found")
        
        notification_service = get_notification_service()
        
        success = await notification_service.mark_as_dismissed(notification_id, user_id)
        
        if success:
            return {"ok": True, "message": "Notification dismissed"}
        else:
            raise HTTPException(status_code=404, detail="Notification not found")
            
    except Exception as e:
        logger.error(f"Error dismissing notification: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/v2/mark-all-read")
async def mark_all_read_v2(user=Depends(get_current_user)):
    """Mark all notifications as read"""
    try:
        user_id = user.get("userId") or user.get("id")
        
        if not user_id:
            raise HTTPException(status_code=400, detail="User ID not found")
        
        notification_service = get_notification_service()
        
        success = await notification_service.mark_all_as_read(user_id)
        
        if success:
            return {"ok": True, "message": "All notifications marked as read"}
        else:
            raise HTTPException(status_code=400, detail="Failed to mark notifications as read")
            
    except Exception as e:
        logger.error(f"Error marking all as read: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.delete("/v2/{notification_id}")
async def delete_notification_v2(
    notification_id: str,
    user=Depends(get_current_user)
):
    """Delete a notification"""
    try:
        user_id = user.get("userId") or user.get("id")
        
        if not user_id:
            raise HTTPException(status_code=400, detail="User ID not found")
        
        notification_service = get_notification_service()
        
        success = await notification_service.delete_notification(notification_id, user_id)
        
        if success:
            return {"ok": True, "message": "Notification deleted"}
        else:
            raise HTTPException(status_code=404, detail="Notification not found")
            
    except Exception as e:
        logger.error(f"Error deleting notification: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# NOTIFICATION PREFERENCES
# =====================================================

@router.get("/v2/preferences")
async def get_preferences(
    notification_type_code: Optional[str] = None,
    user=Depends(get_current_user)
):
    """Get user notification preferences"""
    try:
        user_id = user.get("userId") or user.get("id")
        
        if not user_id:
            raise HTTPException(status_code=400, detail="User ID not found")
        
        notification_service = get_notification_service()
        
        preferences = await notification_service.get_user_preferences(
            user_id=user_id,
            notification_type_code=notification_type_code
        )
        
        return {"ok": True, "preferences": preferences}
        
    except Exception as e:
        logger.error(f"Error getting preferences: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/v2/preferences")
async def update_preferences(
    preferences: NotificationPreferences,
    user=Depends(get_current_user)
):
    """Update user notification preferences"""
    try:
        user_id = user.get("userId") or user.get("id")
        
        if not user_id:
            raise HTTPException(status_code=400, detail="User ID not found")
        
        notification_service = get_notification_service()
        
        success = await notification_service.update_user_preferences(
            user_id=user_id,
            notification_type_code=preferences.notification_type_code,
            enabled=preferences.enabled,
            channels=preferences.channels,
            frequency=preferences.frequency
        )
        
        if success:
            return {"ok": True, "message": "Preferences updated"}
        else:
            raise HTTPException(status_code=400, detail="Failed to update preferences")
            
    except Exception as e:
        logger.error(f"Error updating preferences: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# NOTIFICATION QUEUE MANAGEMENT (Admin only)
# =====================================================

@router.post("/v2/process-queue")
async def process_queue(
    batch_size: int = Query(100, le=500),
    user=Depends(get_current_user)
):
    """Process notification queue (Admin only)"""
    try:
        # Check if user is admin
        user_role = user.get("role")
        if user_role not in ["superadmin", "admin", "manager"]:
            raise HTTPException(status_code=403, detail="Not authorized")
        
        notification_service = get_notification_service()
        
        processed_count = await notification_service.process_notification_queue(batch_size)
        
        return {
            "ok": True,
            "message": f"Processed {processed_count} notifications",
            "count": processed_count
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error processing queue: {e}")
        raise HTTPException(status_code=500, detail=str(e))


# =====================================================
# SPECIFIC NOTIFICATION CREATORS
# =====================================================

@router.post("/v2/notify/pt-followup")
async def notify_pt_followup(
    enquiry_id: str,
    enquiry_name: str,
    user_id: str,
    user=Depends(get_current_user)
):
    """Create PT followup notification"""
    try:
        notification_service = get_notification_service()
        
        result = await notification_service.notify_pt_followup_enquiry(
            user_id=user_id,
            enquiry_id=enquiry_id,
            enquiry_name=enquiry_name
        )
        
        return {"ok": True, "notification": result}
        
    except Exception as e:
        logger.error(f"Error creating PT followup notification: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/v2/notify/membership-renewal")
async def notify_membership_renewal(
    member_id: str,
    member_name: str,
    days_until_expiry: int,
    user_id: str,
    user=Depends(get_current_user)
):
    """Create membership renewal notification"""
    try:
        notification_service = get_notification_service()
        
        result = await notification_service.notify_membership_renewal(
            user_id=user_id,
            member_id=member_id,
            member_name=member_name,
            days_until_expiry=days_until_expiry
        )
        
        return {"ok": True, "notification": result}
        
    except Exception as e:
        logger.error(f"Error creating membership renewal notification: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/v2/notify/absent-member")
async def notify_absent_member(
    member_id: str,
    member_name: str,
    days_absent: int,
    user_id: str,
    user=Depends(get_current_user)
):
    """Create absent member notification"""
    try:
        notification_service = get_notification_service()
        
        result = await notification_service.notify_absent_member(
            user_id=user_id,
            member_id=member_id,
            member_name=member_name,
            days_absent=days_absent
        )
        
        return {"ok": True, "notification": result}
        
    except Exception as e:
        logger.error(f"Error creating absent member notification: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/v2/notify/bc-today")
async def notify_bc_today(
    appointment_id: str,
    member_name: str,
    appointment_time: str,
    user_id: str,
    user=Depends(get_current_user)
):
    """Create today's BC appointment notification"""
    try:
        notification_service = get_notification_service()
        
        result = await notification_service.notify_bc_today(
            user_id=user_id,
            appointment_id=appointment_id,
            member_name=member_name,
            appointment_time=appointment_time
        )
        
        return {"ok": True, "notification": result}
        
    except Exception as e:
        logger.error(f"Error creating BC today notification: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/v2/notify/birthday-call")
async def notify_birthday_call(
    member_id: str,
    member_name: str,
    user_id: str,
    user=Depends(get_current_user)
):
    """Create birthday call notification"""
    try:
        notification_service = get_notification_service()
        
        result = await notification_service.notify_birthday_call(
            user_id=user_id,
            member_id=member_id,
            member_name=member_name
        )
        
        return {"ok": True, "notification": result}
        
    except Exception as e:
        logger.error(f"Error creating birthday call notification: {e}")
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/v2/notify/diet-plan-update")
async def notify_diet_plan_update(
    plan_id: str,
    member_name: str,
    user_id: str,
    user=Depends(get_current_user)
):
    """Create diet plan update notification"""
    try:
        notification_service = get_notification_service()
        
        result = await notification_service.notify_diet_plan_update(
            user_id=user_id,
            plan_id=plan_id,
            member_name=member_name
        )
        
        return {"ok": True, "notification": result}
        
    except Exception as e:
        logger.error(f"Error creating diet plan update notification: {e}")
        raise HTTPException(status_code=500, detail=str(e))

