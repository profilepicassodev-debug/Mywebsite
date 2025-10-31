from __future__ import annotations

from typing import Dict, Any
from firebase_admin import messaging
from app.services.firestore import get_doc, update_doc


def send_fcm(notification_id: str) -> Dict[str, Any]:
    notif = get_doc("notifications", notification_id)
    if not notif:
        return {"ok": False, "reason": "not_found"}
    title = notif.get("title", "")
    body = notif.get("body", "")
    token = notif.get("fcm_token")
    if not token:
        update_doc("notifications", notification_id, {"status": "failed", "error": "missing_token"})
        return {"ok": False, "reason": "missing_token"}
    try:
        res = messaging.send(messaging.Message(token=token, notification=messaging.Notification(title=title, body=body)))
        update_doc("notifications", notification_id, {"status": "sent", "provider_id": res})
        return {"ok": True, "provider_id": res}
    except Exception as exc:  # noqa: BLE001
        update_doc("notifications", notification_id, {"status": "failed", "error": str(exc)})
        return {"ok": False, "reason": str(exc)}


def send_whatsapp_stub(notification_id: str) -> Dict[str, Any]:
    # Placeholder: integrate with WhatsApp Business API provider
    notif = get_doc("notifications", notification_id) or {}
    update_doc("notifications", notification_id, {"status": "sent", "provider": "whatsapp_stub"})
    return {"ok": True, "info": "stubbed"}


