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


async def send_whatsapp_message(phone: str, message: str) -> Dict[str, Any]:
    """
    Send WhatsApp message using free WhatsApp service.
    Uses whatsapp_service.py which supports Twilio WhatsApp API and WhatsApp Business API.
    """
    from app.services.whatsapp_service import send_whatsapp as send_whatsapp_impl
    return await send_whatsapp_impl(phone, message)


def send_whatsapp_stub(notification_id: str) -> Dict[str, Any]:
    """
    Send WhatsApp notification by ID (legacy interface).
    Reads notification from database and sends it.
    """
    notif = get_doc("notifications", notification_id) or {}
    if not notif:
        return {"ok": False, "reason": "not_found"}
    
    # Extract phone and message from notification
    phone = notif.get("phone") or notif.get("to")
    message = notif.get("body") or notif.get("message", "")
    
    if not phone:
        update_doc("notifications", notification_id, {"status": "failed", "error": "missing_phone"})
        return {"ok": False, "reason": "missing_phone"}
    
    # Use async WhatsApp service
    import asyncio
    try:
        result = asyncio.run(send_whatsapp_message(phone, message))
        if result.get("ok"):
            update_doc("notifications", notification_id, {"status": "sent", "provider": result.get("provider", "whatsapp")})
        else:
            update_doc("notifications", notification_id, {"status": "failed", "error": result.get("error", "unknown")})
        return result
    except Exception as exc:
        update_doc("notifications", notification_id, {"status": "failed", "error": str(exc)})
        return {"ok": False, "reason": str(exc)}


async def send_sms(phone: str, message: str) -> Dict[str, Any]:
    """
    SMS functionality has been removed.
    """
    import logging
    logger = logging.getLogger(__name__)
    logger.warning("SMS functionality has been removed. Use WhatsApp or Email instead.")
    return {"ok": False, "error": "SMS functionality has been removed"}


async def send_email(
    to: str,
    subject: str,
    body: str,
    html: str | None = None,
    attachments: list[dict] | None = None
) -> Dict[str, Any]:
    """
    Send email notification using free email service.
    Uses email_service.py which supports SMTP (Gmail/Outlook) and Resend free tier.
    """
    from app.services.email_service import send_email as send_email_impl
    return await send_email_impl(to, subject, body, html, attachments)
