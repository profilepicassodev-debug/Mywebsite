"""
Announcements API - For in-app notifications
Will be used when Android/iOS apps are connected
"""
from datetime import datetime
from fastapi import APIRouter, Depends, HTTPException
from app.services.supabase import create_doc, get_doc, list_docs, update_doc, delete_doc
from app.services.supabase_client import get_client
from app.deps import get_current_user, get_location_filter
from app.services.notification_helper import create_broadcast_notification
import logging

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/announcements", tags=["announcements"])


@router.get("")
async def list_announcements(
    status: str = None,
    location_id: str = None,
    user=Depends(get_current_user)
):
    """List announcements with optional filters"""
    supabase = get_client()
    location_filter = get_location_filter(user)
    user_role = user.get("role", "")
    
    query = supabase.table("announcements").select("*").order("created_at", desc=True)
    
    # Filter by status
    if status:
        query = query.eq("status", status)
    
    # Location filtering
    if user_role in ("superadmin", "super_admin"):
        # Super admin can see all or filter by location_id
        if location_id:
            query = query.eq("location_id", location_id)
    else:
        # Others see only their location or global announcements
        if location_filter:
            query = query.or_(f"location_id.eq.{location_filter},location_id.is.null")
    
    result = query.execute()
    return result.data if result.data else []


@router.get("/{announcement_id}")
async def get_announcement(announcement_id: str, user=Depends(get_current_user)):
    """Get a specific announcement"""
    announcement = get_doc("announcements", announcement_id)
    if not announcement:
        raise HTTPException(status_code=404, detail="Announcement not found")
    
    # Check location access
    location_filter = get_location_filter(user)
    user_role = user.get("role", "")
    if user_role not in ("superadmin", "super_admin"):
        announcement_location = announcement.get("location_id")
        if announcement_location and announcement_location != location_filter:
            raise HTTPException(status_code=403, detail="Access denied to this announcement")
    
    return announcement


@router.post("")
async def create_announcement(payload: dict, user=Depends(get_current_user)):
    """Create a new announcement"""
    user_id = user.get("userId") or user.get("id")
    location_id = payload.get("location_id") or user.get("location_id")
    
    announcement_data = {
        "title": payload.get("title"),
        "message": payload.get("message"),
        "type": payload.get("type", "info"),
        "target_audience": payload.get("target_audience", "all"),
        "location_id": location_id if payload.get("location_specific", False) else None,
        "scheduled_at": payload.get("scheduled_at"),
        "status": payload.get("status", "draft"),
        "created_by": user_id,
        "created_at": datetime.utcnow().isoformat(),
        "updated_at": datetime.utcnow().isoformat()
    }
    
    announcement_id = create_doc("announcements", announcement_data)
    return {"id": announcement_id, "message": "Announcement created successfully"}


@router.patch("/{announcement_id}")
async def update_announcement(announcement_id: str, payload: dict, user=Depends(get_current_user)):
    """Update an announcement"""
    announcement = get_doc("announcements", announcement_id)
    if not announcement:
        raise HTTPException(status_code=404, detail="Announcement not found")
    
    # Check access
    location_filter = get_location_filter(user)
    user_role = user.get("role", "")
    if user_role not in ("superadmin", "super_admin"):
        announcement_location = announcement.get("location_id")
        if announcement_location and announcement_location != location_filter:
            raise HTTPException(status_code=403, detail="Access denied")
    
    update_data = {**payload, "updated_at": datetime.utcnow().isoformat()}
    update_doc("announcements", announcement_id, update_data)
    return {"ok": True, "message": "Announcement updated successfully"}


@router.delete("/{announcement_id}")
async def delete_announcement(announcement_id: str, user=Depends(get_current_user)):
    """Delete an announcement"""
    announcement = get_doc("announcements", announcement_id)
    if not announcement:
        raise HTTPException(status_code=404, detail="Announcement not found")
    
    # Check access
    location_filter = get_location_filter(user)
    user_role = user.get("role", "")
    if user_role not in ("superadmin", "super_admin"):
        announcement_location = announcement.get("location_id")
        if announcement_location and announcement_location != location_filter:
            raise HTTPException(status_code=403, detail="Access denied")
    
    delete_doc("announcements", announcement_id)
    return {"ok": True, "message": "Announcement deleted successfully"}


@router.post("/{announcement_id}/send")
async def send_announcement(announcement_id: str, user=Depends(get_current_user)):
    """
    Send announcement as in-app notification to all members/staff
    This will create notifications that will be pushed to Android/iOS apps
    """
    announcement = get_doc("announcements", announcement_id)
    if not announcement:
        raise HTTPException(status_code=404, detail="Announcement not found")
    
    if announcement.get("status") == "sent":
        raise HTTPException(status_code=400, detail="Announcement already sent")
    
    user_id = user.get("userId") or user.get("id")
    location_id = announcement.get("location_id")
    target_audience = announcement.get("target_audience", "all")
    
    # Create notifications for target audience
    notification_count = 0
    try:
        if target_audience == "all" or target_audience == "members":
            # Send to all members (or location-specific)
            roles = ["member"] if target_audience == "members" else ["member", "front_desk", "admin"]
            notification_count = create_broadcast_notification(
                title=announcement.get("title", "Announcement"),
                body=announcement.get("message", ""),
                notification_type=announcement.get("type", "info"),
                location_id=location_id,
                roles=roles
            )
        elif target_audience == "staff":
            notification_count = create_broadcast_notification(
                title=announcement.get("title", "Announcement"),
                body=announcement.get("message", ""),
                notification_type=announcement.get("type", "info"),
                location_id=location_id,
                roles=["front_desk", "admin", "trainer", "nutritionist", "pt_manager"]
            )
        else:
            # Specific location or custom audience
            notification_count = create_broadcast_notification(
                title=announcement.get("title", "Announcement"),
                body=announcement.get("message", ""),
                notification_type=announcement.get("type", "info"),
                location_id=location_id
            )
        
        # Update announcement status
        update_doc("announcements", announcement_id, {
            "status": "sent",
            "sent_at": datetime.utcnow().isoformat(),
            "updated_at": datetime.utcnow().isoformat()
        })
        
        logger.info(f"Announcement {announcement_id} sent to {notification_count} users")
        return {
            "ok": True,
            "message": f"Announcement sent to {notification_count} users",
            "notification_count": notification_count
        }
    except Exception as e:
        logger.error(f"Error sending announcement: {str(e)}", exc_info=True)
        raise HTTPException(status_code=500, detail=f"Failed to send announcement: {str(e)}")


@router.post("/{announcement_id}/schedule")
async def schedule_announcement(announcement_id: str, scheduled_at: str, user=Depends(get_current_user)):
    """Schedule an announcement to be sent at a specific time"""
    announcement = get_doc("announcements", announcement_id)
    if not announcement:
        raise HTTPException(status_code=404, detail="Announcement not found")
    
    # Validate scheduled time
    try:
        scheduled_datetime = datetime.fromisoformat(scheduled_at.replace("Z", "+00:00"))
        if scheduled_datetime < datetime.utcnow():
            raise HTTPException(status_code=400, detail="Scheduled time must be in the future")
    except ValueError:
        raise HTTPException(status_code=400, detail="Invalid scheduled_at format. Use ISO 8601 format.")
    
    update_doc("announcements", announcement_id, {
        "status": "scheduled",
        "scheduled_at": scheduled_at,
        "updated_at": datetime.utcnow().isoformat()
    })
    
    return {"ok": True, "message": "Announcement scheduled successfully"}

