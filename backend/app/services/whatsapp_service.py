"""
Free WhatsApp Service Implementation
Supports multiple free WhatsApp providers:
1. Twilio WhatsApp API (Free tier with trial credits)
2. WhatsApp Business API (Free but requires Meta approval)
3. WhatsApp Web API (via unofficial libraries - use with caution)
"""
import logging
import os
from typing import Dict, Any
import httpx
from app.config import settings

logger = logging.getLogger(__name__)


async def send_whatsapp_twilio(
    phone: str,
    message: str
) -> Dict[str, Any]:
    """
    Send WhatsApp message via Twilio WhatsApp API - FREE trial credits available
    Requires: TWILIO_ACCOUNT_SID, TWILIO_AUTH_TOKEN, TWILIO_WHATSAPP_FROM in .env
    Format: whatsapp:+14155238886 (Twilio sandbox) or your verified number
    """
    try:
        account_sid = os.getenv("TWILIO_ACCOUNT_SID", "")
        auth_token = os.getenv("TWILIO_AUTH_TOKEN", "")
        from_number = os.getenv("TWILIO_WHATSAPP_FROM", "whatsapp:+14155238886")  # Twilio sandbox
        
        if not account_sid or not auth_token:
            logger.warning("Twilio credentials not configured. WhatsApp message not sent.")
            return {"ok": False, "error": "Twilio credentials not configured", "provider": "twilio_whatsapp"}
        
        # Clean phone number and format for WhatsApp
        phone_clean = phone.replace("+", "").replace(" ", "").replace("-", "")
        if not phone_clean.startswith("91"):  # Add country code if missing (India)
            phone_clean = "91" + phone_clean
        
        to_number = f"whatsapp:+{phone_clean}"
        
        async with httpx.AsyncClient() as client:
            response = await client.post(
                f"https://api.twilio.com/2010-04-01/Accounts/{account_sid}/Messages.json",
                auth=(account_sid, auth_token),
                data={
                    "From": from_number,
                    "To": to_number,
                    "Body": message
                },
                timeout=10.0
            )
            response.raise_for_status()
            result = response.json()
            
            logger.info(f"WhatsApp message sent via Twilio to {phone}: {message[:50]}...")
            return {"ok": True, "provider": "twilio_whatsapp", "sid": result.get("sid"), "to": phone}
    
    except httpx.HTTPStatusError as e:
        logger.error(f"Twilio WhatsApp API error: {e.response.text}", exc_info=True)
        return {"ok": False, "error": e.response.text, "provider": "twilio_whatsapp"}
    except Exception as e:
        logger.error(f"Failed to send WhatsApp via Twilio: {str(e)}", exc_info=True)
        return {"ok": False, "error": str(e), "provider": "twilio_whatsapp"}


async def send_whatsapp_business_api(
    phone: str,
    message: str
) -> Dict[str, Any]:
    """
    Send WhatsApp message via Meta WhatsApp Business API - FREE but requires approval
    Requires: WHATSAPP_BUSINESS_API_TOKEN, WHATSAPP_BUSINESS_PHONE_NUMBER_ID in .env
    """
    try:
        api_token = os.getenv("WHATSAPP_BUSINESS_API_TOKEN", "")
        phone_number_id = os.getenv("WHATSAPP_BUSINESS_PHONE_NUMBER_ID", "")
        
        if not api_token or not phone_number_id:
            logger.warning("WhatsApp Business API credentials not configured.")
            return {"ok": False, "error": "WhatsApp Business API credentials not configured", "provider": "whatsapp_business"}
        
        # Clean phone number
        phone_clean = phone.replace("+", "").replace(" ", "").replace("-", "")
        if not phone_clean.startswith("91"):  # Add country code if missing (India)
            phone_clean = "91" + phone_clean
        
        async with httpx.AsyncClient() as client:
            response = await client.post(
                f"https://graph.facebook.com/v18.0/{phone_number_id}/messages",
                headers={
                    "Authorization": f"Bearer {api_token}",
                    "Content-Type": "application/json"
                },
                json={
                    "messaging_product": "whatsapp",
                    "to": phone_clean,
                    "type": "text",
                    "text": {
                        "body": message
                    }
                },
                timeout=10.0
            )
            response.raise_for_status()
            result = response.json()
            
            logger.info(f"WhatsApp message sent via Business API to {phone}: {message[:50]}...")
            return {"ok": True, "provider": "whatsapp_business", "message_id": result.get("messages", [{}])[0].get("id"), "to": phone}
    
    except httpx.HTTPStatusError as e:
        logger.error(f"WhatsApp Business API error: {e.response.text}", exc_info=True)
        return {"ok": False, "error": e.response.text, "provider": "whatsapp_business"}
    except Exception as e:
        logger.error(f"Failed to send WhatsApp via Business API: {str(e)}", exc_info=True)
        return {"ok": False, "error": str(e), "provider": "whatsapp_business"}


async def send_whatsapp(
    phone: str,
    message: str
) -> Dict[str, Any]:
    """
    Send WhatsApp message using the best available free service.
    Tries: Twilio WhatsApp (if credentials set) -> WhatsApp Business API (if configured) -> Logs as fallback
    """
    # Try Twilio WhatsApp first (if credentials are set)
    twilio_account_sid = os.getenv("TWILIO_ACCOUNT_SID", "")
    if twilio_account_sid:
        result = await send_whatsapp_twilio(phone, message)
        if result.get("ok"):
            return result
        logger.warning(f"Twilio WhatsApp failed, trying Business API: {result.get('error')}")
    
    # Try WhatsApp Business API (if configured)
    whatsapp_business_token = os.getenv("WHATSAPP_BUSINESS_API_TOKEN", "")
    if whatsapp_business_token:
        result = await send_whatsapp_business_api(phone, message)
        if result.get("ok"):
            return result
        logger.warning(f"WhatsApp Business API failed: {result.get('error')}")
    
    # Fallback: Log WhatsApp message (for development/testing)
    logger.info(f"💬 WhatsApp message would be sent to {phone}: {message[:50]}...")
    return {"ok": True, "info": "whatsapp_logged", "provider": "stub", "to": phone}

