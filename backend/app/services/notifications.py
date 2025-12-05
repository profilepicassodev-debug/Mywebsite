"""
Notification service - lightweight HTTP-based implementation.
Can be extended to use OneSignal, Novu, or direct FCM HTTP API later.
"""
from __future__ import annotations

from typing import Dict, Any
import httpx
from app.services.supabase import get_doc, update_doc
from app.config import settings


async def send_push_notification(
    token: str,
    title: str,
    body: str,
    data: Dict[str, Any] | None = None
) -> Dict[str, Any]:
    """
    Send a push notification via HTTP.
    This is a placeholder - integrate with your preferred service:
    - OneSignal (https://onesignal.com)
    - Novu (https://novu.co)
    - Firebase FCM HTTP v1 API
    - Expo Push Notifications
    """
    # TODO: Implement actual push notification service
    # Example with OneSignal:
    # async with httpx.AsyncClient() as client:
    #     response = await client.post(
    #         "https://onesignal.com/api/v1/notifications",
    #         headers={
    #             "Authorization": f"Basic {settings.onesignal_api_key}",
    #             "Content-Type": "application/json"
    #         },
    #         json={
    #             "app_id": settings.onesignal_app_id,
    #             "include_player_ids": [token],
    #             "headings": {"en": title},
    #             "contents": {"en": body},
    #             "data": data or {}
    #         }
    #     )
    #     return response.json()
    
    return {"ok": True, "info": "notification_queued", "provider": "stub"}


def send_fcm(notification_id: str) -> Dict[str, Any]:
    """
    Send notification by ID (legacy interface).
    Reads notification from database and sends it.
    """
    notif = get_doc("notifications", notification_id)
    if not notif:
        return {"ok": False, "reason": "not_found"}
    
    title = notif.get("title", "")
    body = notif.get("body", "")
    token = notif.get("fcm_token") or notif.get("push_token")
    
    if not token:
        update_doc("notifications", notification_id, {"status": "failed", "error": "missing_token"})
        return {"ok": False, "reason": "missing_token"}
    
    try:
        # For now, mark as sent (stub implementation)
        # TODO: Replace with actual push notification call
        update_doc("notifications", notification_id, {"status": "sent", "provider": "stub"})
        return {"ok": True, "provider": "stub"}
    except Exception as exc:
        update_doc("notifications", notification_id, {"status": "failed", "error": str(exc)})
        return {"ok": False, "reason": str(exc)}


def send_whatsapp_stub(notification_id: str) -> Dict[str, Any]:
    """
    Send WhatsApp notification (placeholder).
    Integrate with WhatsApp Business API or Twilio for production.
    """
    notif = get_doc("notifications", notification_id) or {}
    update_doc("notifications", notification_id, {"status": "sent", "provider": "whatsapp_stub"})
    return {"ok": True, "info": "stubbed"}


async def send_sms(phone: str, message: str) -> Dict[str, Any]:
    """
    Send SMS notification (placeholder).
    Integrate with Twilio, MessageBird, or local SMS gateway.
    """
    # TODO: Implement actual SMS service
    return {"ok": True, "info": "sms_queued", "provider": "stub"}


async def send_email(
    to: str,
    subject: str,
    body: str,
    html: str | None = None
) -> Dict[str, Any]:
    """
    Send email notification (placeholder).
    Integrate with SendGrid, Mailgun, Resend, or SMTP.
    """
    # TODO: Implement actual email service
    # Example with Resend:
    # async with httpx.AsyncClient() as client:
    #     response = await client.post(
    #         "https://api.resend.com/emails",
    #         headers={
    #             "Authorization": f"Bearer {settings.resend_api_key}",
    #             "Content-Type": "application/json"
    #         },
    #         json={
    #             "from": "noreply@thexlgym.com",
    #             "to": to,
    #             "subject": subject,
    #             "text": body,
    #             "html": html
    #         }
    #     )
    #     return response.json()
    
    return {"ok": True, "info": "email_queued", "provider": "stub"}
