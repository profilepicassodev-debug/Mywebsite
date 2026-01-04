"""
Helper functions for creating notifications consistently across the application.
Provides utilities for creating notifications with proper targeting (location, role, etc.)
"""
from typing import Dict, Any, Optional, List
from datetime import datetime
from app.services.supabase import create_doc
from app.services.supabase_client import get_client
import logging

logger = logging.getLogger(__name__)


def create_notification(
    title: str,
    body: str,
    notification_type: str = "info",
    channel: str = "push",
    user_id: Optional[str] = None,
    member_id: Optional[str] = None,
    location_id: Optional[str] = None,
    additional_data: Optional[Dict[str, Any]] = None
) -> str:
    """
    Create a notification in the database.
    
    Args:
        title: Notification title
        body: Notification body/message
        notification_type: Type of notification (info, success, warning, error)
        channel: Notification channel (push, email, whatsapp)
        user_id: Optional user ID to target specific user
        member_id: Optional member ID if notification is member-related
        location_id: Optional location ID for location-specific notifications
        additional_data: Optional additional data to include in notification
        
    Returns:
        The created notification ID
    """
    try:
        notification_data = {
            "title": title,
            "body": body,
            "type": notification_type,
            "channel": channel,
            "status": "sent",
            "created_at": datetime.utcnow().isoformat(),
        }
        
        if user_id:
            notification_data["user_id"] = user_id
        if member_id:
            notification_data["member_id"] = member_id
        if location_id:
            # Note: location_id may not exist in notifications table schema
            # If it doesn't exist, this will be silently ignored
            notification_data["location_id"] = location_id
        if additional_data:
            notification_data.update(additional_data)
        
        notification_id = create_doc("notifications", notification_data)
        logger.info(f"Notification created: {notification_id} - {title}")
        return notification_id
    except Exception as e:
        logger.warning(f"Failed to create notification '{title}': {str(e)}")
        return None


def create_notifications_for_location_admins(
    title: str,
    body: str,
    location_id: str,
    notification_type: str = "info",
    member_id: Optional[str] = None
) -> List[str]:
    """
    Create notifications for all admin users in a specific location.
    
    Args:
        title: Notification title
        body: Notification body/message
        location_id: Location ID to target
        notification_type: Type of notification
        member_id: Optional member ID if notification is member-related
        
    Returns:
        List of created notification IDs
    """
    try:
        supabase = get_client()
        
        # Get all admin users for this location
        # Query users with location filter, then filter by role in Python (more reliable)
        admin_roles = ["admin", "superadmin", "super_admin", "super-admin"]
        users_query = supabase.table("users").select("id, role").eq("location_id", location_id)
        users_result = users_query.execute()
        
        notification_ids = []
        if users_result.data:
            # Filter by admin roles in Python
            admin_users = [u for u in users_result.data if (u.get("role") or "").lower() in [r.lower() for r in admin_roles]]
            for user in admin_users:
                user_id = user.get("id")
                if user_id:
                    notification_id = create_notification(
                        title=title,
                        body=body,
                        notification_type=notification_type,
                        user_id=user_id,
                        member_id=member_id,
                        location_id=location_id
                    )
                    if notification_id:
                        notification_ids.append(notification_id)
        
        logger.info(f"Created {len(notification_ids)} notifications for location {location_id} admins")
        return notification_ids
    except Exception as e:
        logger.warning(f"Failed to create notifications for location admins: {str(e)}")
        return []


def create_notification_for_user(
    user_id: str,
    title: str,
    body: str,
    notification_type: str = "info",
    member_id: Optional[str] = None,
    location_id: Optional[str] = None
) -> Optional[str]:
    """
    Create a notification for a specific user.
    
    Args:
        user_id: Target user ID
        title: Notification title
        body: Notification body/message
        notification_type: Type of notification
        member_id: Optional member ID if notification is member-related
        location_id: Optional location ID
        
    Returns:
        The created notification ID, or None if creation failed
    """
    return create_notification(
        title=title,
        body=body,
        notification_type=notification_type,
        user_id=user_id,
        member_id=member_id,
        location_id=location_id
    )


def create_broadcast_notification(
    title: str,
    body: str,
    notification_type: str = "info",
    location_id: Optional[str] = None,
    roles: Optional[List[str]] = None,
    member_id: Optional[str] = None
) -> int:
    """
    Create notifications for multiple users (broadcast).
    
    Args:
        title: Notification title
        body: Notification body/message
        notification_type: Type of notification
        location_id: Optional location ID to filter users
        roles: Optional list of roles to target (e.g., ["admin", "front_desk"])
        member_id: Optional member ID if notification is member-related
        
    Returns:
        Number of notifications created
    """
    try:
        supabase = get_client()
        
        # Build query for users
        users_query = supabase.table("users").select("id, role")
        
        if location_id:
            users_query = users_query.eq("location_id", location_id)
        
        users_result = users_query.execute()
        
        # Filter by roles in Python (more reliable than .in_() which may not be supported)
        if roles and users_result.data:
            role_set = {r.lower() for r in roles}
            users_result.data = [u for u in users_result.data if (u.get("role") or "").lower() in role_set]
        
        created_count = 0
        if users_result.data:
            for user in users_result.data:
                user_id = user.get("id")
                if user_id:
                    notification_id = create_notification(
                        title=title,
                        body=body,
                        notification_type=notification_type,
                        user_id=user_id,
                        member_id=member_id,
                        location_id=location_id
                    )
                    if notification_id:
                        created_count += 1
        
        logger.info(f"Broadcast notification created for {created_count} users")
        return created_count
    except Exception as e:
        logger.warning(f"Failed to create broadcast notification: {str(e)}")
        return 0

