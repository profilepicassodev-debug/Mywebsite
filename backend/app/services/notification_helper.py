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
    additional_data: Optional[Dict[str, Any]] = None,
    action_url: Optional[str] = None,
    related_entity_type: Optional[str] = None,
    related_entity_id: Optional[str] = None,
    created_by: Optional[str] = None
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
            notification_data["location_id"] = location_id
        if action_url:
            notification_data["action_url"] = action_url
        if related_entity_type:
            notification_data["related_entity_type"] = related_entity_type
        if related_entity_id:
            notification_data["related_entity_id"] = related_entity_id
        if created_by:
            notification_data["created_by"] = created_by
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


def create_notifications_for_creator_and_admins(
    creator_id: str,
    title: str,
    body: str,
    notification_type: str = "info",
    location_id: Optional[str] = None,
    action_url: Optional[str] = None,
    related_entity_type: Optional[str] = None,
    related_entity_id: Optional[str] = None,
    member_id: Optional[str] = None
) -> List[str]:
    """
    Create notifications for the creator, admin, and superadmin (but not other individuals).
    This is used when an employee creates something and admins need to track it.
    
    Args:
        creator_id: ID of the user who created the item
        title: Notification title
        body: Notification body/message
        notification_type: Type of notification (info, success, warning, error)
        location_id: Optional location ID
        action_url: Optional URL to navigate to when notification is clicked
        related_entity_type: Type of related entity (e.g., 'enquiry', 'booking', 'order')
        related_entity_id: ID of the related entity
        member_id: Optional member ID if notification is member-related
        
    Returns:
        List of created notification IDs
    """
    try:
        supabase = get_client()
        notification_ids = []
        
        # 1. Create notification for the creator
        creator_notification_id = create_notification(
            title=title,
            body=body,
            notification_type=notification_type,
            user_id=creator_id,
            location_id=location_id,
            action_url=action_url,
            related_entity_type=related_entity_type,
            related_entity_id=related_entity_id,
            member_id=member_id,
            created_by=creator_id
        )
        if creator_notification_id:
            notification_ids.append(creator_notification_id)
        
        # 2. Get all admin and superadmin users
        admin_roles = ["admin", "superadmin", "super_admin", "super-admin"]
        users_query = supabase.table("users").select("id, role, location_id")
        
        # Filter by location if provided
        if location_id:
            users_query = users_query.eq("location_id", location_id)
        
        users_result = users_query.execute()
        
        if users_result.data:
            # Filter by admin roles and exclude the creator
            admin_users = [
                u for u in users_result.data 
                if (u.get("role") or "").lower() in [r.lower() for r in admin_roles]
                and u.get("id") != creator_id
            ]
            
            # Create notifications for each admin/superadmin
            for user in admin_users:
                user_id = user.get("id")
                if user_id:
                    admin_notification_id = create_notification(
                        title=title,
                        body=body,
                        notification_type=notification_type,
                        user_id=user_id,
                        location_id=location_id or user.get("location_id"),
                        action_url=action_url,
                        related_entity_type=related_entity_type,
                        related_entity_id=related_entity_id,
                        member_id=member_id,
                        created_by=creator_id
                    )
                    if admin_notification_id:
                        notification_ids.append(admin_notification_id)
        
        logger.info(f"Created {len(notification_ids)} notifications for creator and admins")
        return notification_ids
    except Exception as e:
        logger.warning(f"Failed to create notifications for creator and admins: {str(e)}")
        return []

