"""
Notification Service
Handles creation, delivery, and management of notifications
"""
from typing import List, Optional, Dict, Any
from datetime import datetime, timedelta
from uuid import UUID
import logging

from app.services.supabase_client import get_supabase_client
from app.services.email_service import send_email
from app.services.whatsapp_service import send_whatsapp_message

logger = logging.getLogger(__name__)


class NotificationService:
    """Service for managing notifications"""
    
    def __init__(self):
        self.supabase = get_supabase_client()
    
    async def create_notification(
        self,
        user_id: str,
        title: str,
        message: str,
        notification_type_code: str,
        priority: str = "medium",
        action_url: Optional[str] = None,
        action_label: Optional[str] = None,
        metadata: Optional[Dict[str, Any]] = None,
        expires_at: Optional[datetime] = None,
        channels: Optional[List[str]] = None
    ) -> Dict[str, Any]:
        """
        Create a new notification
        
        Args:
            user_id: Target user ID
            title: Notification title
            message: Notification message
            notification_type_code: Type code from notification_types table
            priority: Priority level (low, medium, high, critical)
            action_url: URL for action button
            action_label: Label for action button
            metadata: Additional metadata
            expires_at: Expiration datetime
            channels: Delivery channels (app, email, whatsapp, sms)
        
        Returns:
            Created notification dict
        """
        try:
            # Get user preferences
            preferences = await self.get_user_preferences(user_id, notification_type_code)
            
            # Check if notification is enabled for this user
            if not preferences.get("enabled", True):
                logger.info(f"Notification {notification_type_code} disabled for user {user_id}")
                return None
            
            # Use user's preferred channels if not specified
            if channels is None:
                channels = preferences.get("channels", ["app"])
            
            # Create notification in database
            notification_data = {
                "user_id": user_id,
                "title": title,
                "message": message,
                "notification_type_code": notification_type_code,
                "priority": priority,
                "action_url": action_url,
                "action_label": action_label,
                "metadata": metadata,
                "expires_at": expires_at.isoformat() if expires_at else None,
                "sent_via": channels,
                "delivery_status": {}
            }
            
            result = self.supabase.table("notifications").insert(notification_data).execute()
            
            if result.data:
                notification = result.data[0]
                
                # Queue for delivery via different channels
                await self.queue_notification(notification, channels)
                
                return notification
            
            return None
            
        except Exception as e:
            logger.error(f"Error creating notification: {e}")
            raise
    
    async def queue_notification(
        self,
        notification: Dict[str, Any],
        channels: List[str]
    ) -> None:
        """
        Queue notification for delivery via specified channels
        
        Args:
            notification: Notification data
            channels: List of channels to deliver via
        """
        try:
            queue_data = {
                "notification_type_code": notification["notification_type_code"],
                "user_id": notification["user_id"],
                "title": notification["title"],
                "message": notification["message"],
                "priority": notification["priority"],
                "channels": channels,
                "metadata": notification.get("metadata"),
                "scheduled_for": datetime.now().isoformat(),
                "status": "pending"
            }
            
            self.supabase.table("notification_queue").insert(queue_data).execute()
            
        except Exception as e:
            logger.error(f"Error queuing notification: {e}")
    
    async def process_notification_queue(self, batch_size: int = 100) -> int:
        """
        Process pending notifications in queue
        
        Args:
            batch_size: Number of notifications to process
        
        Returns:
            Number of notifications processed
        """
        try:
            # Get pending notifications
            result = self.supabase.table("notification_queue")\
                .select("*")\
                .eq("status", "pending")\
                .lte("scheduled_for", datetime.now().isoformat())\
                .limit(batch_size)\
                .execute()
            
            if not result.data:
                return 0
            
            processed_count = 0
            
            for queue_item in result.data:
                try:
                    # Update status to processing
                    self.supabase.table("notification_queue")\
                        .update({"status": "processing"})\
                        .eq("id", queue_item["id"])\
                        .execute()
                    
                    # Deliver via each channel
                    delivery_status = {}
                    
                    for channel in queue_item.get("channels", []):
                        if channel == "app":
                            # Already in notifications table
                            delivery_status["app"] = "delivered"
                        
                        elif channel == "email":
                            # Send email
                            success = await self.send_email_notification(queue_item)
                            delivery_status["email"] = "sent" if success else "failed"
                        
                        elif channel == "whatsapp":
                            # Send WhatsApp
                            success = await self.send_whatsapp_notification(queue_item)
                            delivery_status["whatsapp"] = "sent" if success else "failed"
                        
                        elif channel == "sms":
                            # Send SMS (implement if needed)
                            delivery_status["sms"] = "not_implemented"
                    
                    # Update queue item as sent
                    self.supabase.table("notification_queue")\
                        .update({
                            "status": "sent",
                            "processed_at": datetime.now().isoformat()
                        })\
                        .eq("id", queue_item["id"])\
                        .execute()
                    
                    # Update notification delivery status
                    if queue_item.get("user_id"):
                        self.supabase.table("notifications")\
                            .update({"delivery_status": delivery_status})\
                            .eq("user_id", queue_item["user_id"])\
                            .eq("notification_type_code", queue_item["notification_type_code"])\
                            .is_("read_at", "null")\
                            .order("created_at", desc=True)\
                            .limit(1)\
                            .execute()
                    
                    processed_count += 1
                    
                except Exception as e:
                    logger.error(f"Error processing queue item {queue_item['id']}: {e}")
                    
                    # Update retry count
                    retry_count = queue_item.get("retry_count", 0) + 1
                    max_retries = queue_item.get("max_retries", 3)
                    
                    if retry_count >= max_retries:
                        # Mark as failed
                        self.supabase.table("notification_queue")\
                            .update({
                                "status": "failed",
                                "error_message": str(e),
                                "retry_count": retry_count
                            })\
                            .eq("id", queue_item["id"])\
                            .execute()
                    else:
                        # Reset to pending for retry
                        self.supabase.table("notification_queue")\
                            .update({
                                "status": "pending",
                                "error_message": str(e),
                                "retry_count": retry_count,
                                "scheduled_for": (datetime.now() + timedelta(minutes=5)).isoformat()
                            })\
                            .eq("id", queue_item["id"])\
                            .execute()
            
            return processed_count
            
        except Exception as e:
            logger.error(f"Error processing notification queue: {e}")
            return 0
    
    async def send_email_notification(self, queue_item: Dict[str, Any]) -> bool:
        """Send notification via email"""
        try:
            # Get user email
            user_result = self.supabase.table("users")\
                .select("email, full_name")\
                .eq("id", queue_item["user_id"])\
                .single()\
                .execute()
            
            if not user_result.data:
                return False
            
            user = user_result.data
            
            # Send email
            await send_email(
                to_email=user["email"],
                subject=queue_item["title"],
                body=queue_item["message"],
                html_body=f"""
                <html>
                    <body>
                        <h2>{queue_item['title']}</h2>
                        <p>{queue_item['message']}</p>
                        <p>Priority: {queue_item['priority'].upper()}</p>
                    </body>
                </html>
                """
            )
            
            return True
            
        except Exception as e:
            logger.error(f"Error sending email notification: {e}")
            return False
    
    async def send_whatsapp_notification(self, queue_item: Dict[str, Any]) -> bool:
        """Send notification via WhatsApp"""
        try:
            # Get user phone
            user_result = self.supabase.table("users")\
                .select("phone, full_name")\
                .eq("id", queue_item["user_id"])\
                .single()\
                .execute()
            
            if not user_result.data:
                return False
            
            user = user_result.data
            
            # Send WhatsApp message
            message = f"*{queue_item['title']}*\n\n{queue_item['message']}"
            
            await send_whatsapp_message(
                phone=user["phone"],
                message=message
            )
            
            return True
            
        except Exception as e:
            logger.error(f"Error sending WhatsApp notification: {e}")
            return False
    
    async def get_user_notifications(
        self,
        user_id: str,
        unread_only: bool = False,
        limit: int = 50,
        offset: int = 0
    ) -> List[Dict[str, Any]]:
        """
        Get notifications for a user
        
        Args:
            user_id: User ID
            unread_only: Only return unread notifications
            limit: Maximum number of notifications
            offset: Offset for pagination
        
        Returns:
            List of notifications
        """
        try:
            query = self.supabase.table("notifications")\
                .select("*, notification_types(name, icon, color)")\
                .eq("user_id", user_id)\
                .is_("dismissed_at", "null")
            
            if unread_only:
                query = query.is_("read_at", "null")
            
            # Filter out expired notifications
            query = query.or_("expires_at.is.null,expires_at.gt." + datetime.now().isoformat())
            
            result = query.order("created_at", desc=True)\
                .range(offset, offset + limit - 1)\
                .execute()
            
            return result.data if result.data else []
            
        except Exception as e:
            logger.error(f"Error getting user notifications: {e}")
            return []
    
    async def mark_as_read(self, notification_id: str, user_id: str) -> bool:
        """Mark notification as read"""
        try:
            result = self.supabase.table("notifications")\
                .update({"read_at": datetime.now().isoformat()})\
                .eq("id", notification_id)\
                .eq("user_id", user_id)\
                .execute()
            
            return bool(result.data)
            
        except Exception as e:
            logger.error(f"Error marking notification as read: {e}")
            return False
    
    async def mark_as_dismissed(self, notification_id: str, user_id: str) -> bool:
        """Mark notification as dismissed"""
        try:
            result = self.supabase.table("notifications")\
                .update({"dismissed_at": datetime.now().isoformat()})\
                .eq("id", notification_id)\
                .eq("user_id", user_id)\
                .execute()
            
            return bool(result.data)
            
        except Exception as e:
            logger.error(f"Error marking notification as dismissed: {e}")
            return False
    
    async def mark_all_as_read(self, user_id: str) -> bool:
        """Mark all notifications as read for a user"""
        try:
            result = self.supabase.table("notifications")\
                .update({"read_at": datetime.now().isoformat()})\
                .eq("user_id", user_id)\
                .is_("read_at", "null")\
                .execute()
            
            return True
            
        except Exception as e:
            logger.error(f"Error marking all notifications as read: {e}")
            return False
    
    async def get_unread_count(self, user_id: str) -> Dict[str, int]:
        """Get unread notification count by priority"""
        try:
            result = self.supabase.rpc(
                "v_unread_notifications_count"
            ).eq("user_id", user_id).execute()
            
            if result.data and len(result.data) > 0:
                return result.data[0]
            
            return {
                "unread_count": 0,
                "critical_count": 0,
                "high_count": 0
            }
            
        except Exception as e:
            logger.error(f"Error getting unread count: {e}")
            return {"unread_count": 0, "critical_count": 0, "high_count": 0}
    
    async def get_user_preferences(
        self,
        user_id: str,
        notification_type_code: Optional[str] = None
    ) -> Dict[str, Any]:
        """Get user notification preferences"""
        try:
            query = self.supabase.table("notification_preferences")\
                .select("*")\
                .eq("user_id", user_id)
            
            if notification_type_code:
                query = query.eq("notification_type_code", notification_type_code)
            
            result = query.execute()
            
            if result.data and len(result.data) > 0:
                return result.data[0]
            
            # Return defaults
            return {
                "enabled": True,
                "channels": ["app"],
                "frequency": "immediate"
            }
            
        except Exception as e:
            logger.error(f"Error getting user preferences: {e}")
            return {"enabled": True, "channels": ["app"], "frequency": "immediate"}
    
    async def update_user_preferences(
        self,
        user_id: str,
        notification_type_code: str,
        enabled: bool = True,
        channels: Optional[List[str]] = None,
        frequency: str = "immediate"
    ) -> bool:
        """Update user notification preferences"""
        try:
            data = {
                "user_id": user_id,
                "notification_type_code": notification_type_code,
                "enabled": enabled,
                "channels": channels or ["app"],
                "frequency": frequency
            }
            
            # Upsert (insert or update)
            result = self.supabase.table("notification_preferences")\
                .upsert(data)\
                .execute()
            
            return bool(result.data)
            
        except Exception as e:
            logger.error(f"Error updating user preferences: {e}")
            return False
    
    async def delete_notification(self, notification_id: str, user_id: str) -> bool:
        """Delete a notification"""
        try:
            result = self.supabase.table("notifications")\
                .delete()\
                .eq("id", notification_id)\
                .eq("user_id", user_id)\
                .execute()
            
            return True
            
        except Exception as e:
            logger.error(f"Error deleting notification: {e}")
            return False
    
    # =====================================================
    # SPECIFIC NOTIFICATION CREATORS
    # =====================================================
    
    async def notify_pt_followup_enquiry(
        self,
        user_id: str,
        enquiry_id: str,
        enquiry_name: str
    ) -> Optional[Dict[str, Any]]:
        """Create PT followup enquiry notification"""
        return await self.create_notification(
            user_id=user_id,
            title="PT Followup Required",
            message=f"Followup required for enquiry: {enquiry_name}",
            notification_type_code="PT_FOLLOWUP_ENQUIRY",
            priority="high",
            action_url=f"/enquiries/{enquiry_id}",
            action_label="View Enquiry",
            metadata={"enquiry_id": enquiry_id},
            channels=["app", "email"]
        )
    
    async def notify_membership_renewal(
        self,
        user_id: str,
        member_id: str,
        member_name: str,
        days_until_expiry: int
    ) -> Optional[Dict[str, Any]]:
        """Create membership renewal notification"""
        priority = "critical" if days_until_expiry <= 7 else "high"
        
        return await self.create_notification(
            user_id=user_id,
            title="Membership Renewal Due",
            message=f"{member_name}'s membership expires in {days_until_expiry} days",
            notification_type_code="MEMBERSHIP_RENEWAL",
            priority=priority,
            action_url=f"/members/{member_id}",
            action_label="Renew Now",
            metadata={"member_id": member_id, "days_until_expiry": days_until_expiry},
            channels=["app", "email", "whatsapp"]
        )
    
    async def notify_absent_member(
        self,
        user_id: str,
        member_id: str,
        member_name: str,
        days_absent: int
    ) -> Optional[Dict[str, Any]]:
        """Create absent member notification"""
        return await self.create_notification(
            user_id=user_id,
            title="Member Absent",
            message=f"{member_name} has been absent for {days_absent} days",
            notification_type_code="ABSENT_MEMBER",
            priority="high",
            action_url=f"/members/{member_id}",
            action_label="Follow Up",
            metadata={"member_id": member_id, "days_absent": days_absent},
            channels=["app"]
        )
    
    async def notify_bc_today(
        self,
        user_id: str,
        appointment_id: str,
        member_name: str,
        appointment_time: str
    ) -> Optional[Dict[str, Any]]:
        """Create today's BC appointment notification"""
        return await self.create_notification(
            user_id=user_id,
            title="BC Appointment Today",
            message=f"BC appointment with {member_name} at {appointment_time}",
            notification_type_code="BC_TODAY",
            priority="high",
            action_url=f"/appointments/{appointment_id}",
            action_label="View Appointment",
            metadata={"appointment_id": appointment_id, "appointment_time": appointment_time},
            channels=["app"]
        )
    
    async def notify_birthday_call(
        self,
        user_id: str,
        member_id: str,
        member_name: str
    ) -> Optional[Dict[str, Any]]:
        """Create birthday call notification"""
        return await self.create_notification(
            user_id=user_id,
            title="Birthday Call Due",
            message=f"Make birthday call to {member_name}",
            notification_type_code="BDAY_CALL_ASSIGNED",
            priority="medium",
            action_url=f"/members/{member_id}",
            action_label="Call Now",
            metadata={"member_id": member_id},
            channels=["app"]
        )
    
    async def notify_diet_plan_update(
        self,
        user_id: str,
        plan_id: str,
        member_name: str
    ) -> Optional[Dict[str, Any]]:
        """Create diet plan update notification"""
        return await self.create_notification(
            user_id=user_id,
            title="Diet Plan Updated",
            message=f"New diet plan available for {member_name}",
            notification_type_code="DIET_PLAN_UPDATE",
            priority="medium",
            action_url=f"/nutrition/plans/{plan_id}",
            action_label="View Plan",
            metadata={"plan_id": plan_id},
            channels=["app", "whatsapp"]
        )


# Singleton instance
_notification_service = None


def get_notification_service() -> NotificationService:
    """Get notification service singleton"""
    global _notification_service
    if _notification_service is None:
        _notification_service = NotificationService()
    return _notification_service
