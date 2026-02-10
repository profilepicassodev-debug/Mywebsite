"""
Free Email Service Implementation
Supports multiple free email providers:
1. SMTP (Gmail, Outlook, etc.) - Completely free
2. Resend (100 emails/day free tier)
3. Mailgun (5,000 emails/month free tier)

SMTP credentials can be configured in:
- Database: system_settings table (key: 'email_smtp') - Managed by superadmin
- Environment variables: SMTP_HOST, SMTP_PORT, SMTP_USER, SMTP_PASSWORD (fallback)
"""
import logging
import os
import smtplib
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from email.mime.base import MIMEBase
from email import encoders
from typing import Dict, Any, Optional
import httpx
from app.config import settings

logger = logging.getLogger(__name__)


async def get_smtp_settings() -> Dict[str, Any]:
    """
    Get SMTP settings from database (superadmin settings) with fallback to environment variables
    
    Returns:
        dict: SMTP configuration with keys: host, port, user, password, email_from
    """
    try:
        from app.services.supabase_client import get_client
        
        supabase = get_client()
        result = supabase.table("system_settings")\
            .select("value")\
            .eq("key", "email_smtp")\
            .execute()
        
        if result.data and len(result.data) > 0:
            smtp_settings = result.data[0].get("value", {})
            if isinstance(smtp_settings, dict) and smtp_settings.get("smtp_user") and smtp_settings.get("smtp_password"):
                logger.info("Using SMTP settings from database (superadmin settings)")
                return {
                    "host": smtp_settings.get("smtp_host", "smtp.gmail.com"),
                    "port": int(smtp_settings.get("smtp_port", "587")),
                    "user": smtp_settings.get("smtp_user", ""),
                    "password": smtp_settings.get("smtp_password", ""),
                    "email_from": smtp_settings.get("email_from", smtp_settings.get("smtp_user", ""))
                }
    except Exception as e:
        logger.debug(f"Could not fetch SMTP settings from database: {str(e)}")
    
    # Fallback to environment variables
    logger.info("Using SMTP settings from environment variables")
    return {
        "host": os.getenv("SMTP_HOST", "smtp.gmail.com"),
        "port": int(os.getenv("SMTP_PORT", "587")),
        "user": os.getenv("SMTP_USER", ""),
        "password": os.getenv("SMTP_PASSWORD", ""),
        "email_from": os.getenv("EMAIL_FROM", os.getenv("SMTP_USER", ""))
    }


async def send_email_smtp(
    to: str,
    subject: str,
    body: str,
    html: Optional[str] = None,
    attachments: Optional[list[Dict[str, Any]]] = None
) -> Dict[str, Any]:
    """
    Send email via SMTP (Gmail, Outlook, etc.) - FREE
    SMTP credentials are read from database (superadmin settings) or environment variables
    """
    try:
        # Get SMTP settings from database (with env var fallback)
        smtp_config = await get_smtp_settings()
        smtp_host = smtp_config.get("host", "smtp.gmail.com")
        smtp_port = smtp_config.get("port", 587)
        smtp_user = smtp_config.get("user", "")
        smtp_password = smtp_config.get("password", "")
        email_from = smtp_config.get("email_from", smtp_user)
        
        if not smtp_user or not smtp_password:
            logger.warning("SMTP credentials not configured. Email not sent.")
            return {"ok": False, "error": "SMTP credentials not configured. Please configure in Settings → Email or set environment variables.", "provider": "smtp"}
        
        # Create message
        msg = MIMEMultipart('alternative')
        # Support display name format: "Display Name <email@domain.com>"
        # If EMAIL_FROM doesn't contain <, use format: "TheXL Gym <email>"
        if '<' not in email_from and '@' in email_from:
            msg['From'] = f'TheXL Gym <{email_from}>'
        else:
            msg['From'] = email_from
        msg['To'] = to
        msg['Subject'] = subject
        
        # Add text and HTML parts
        if html:
            part1 = MIMEText(body, 'plain')
            part2 = MIMEText(html, 'html')
            msg.attach(part1)
            msg.attach(part2)
        else:
            msg.attach(MIMEText(body, 'plain'))
        
        # Add attachments if any
        if attachments and len(attachments) > 0:
            for attachment in attachments:
                content = attachment.get('content', b'')
                filename = attachment.get('filename', 'attachment.pdf')
                
                # Validate attachment has content
                if not content:
                    logger.warning(f"Skipping attachment {filename} - no content provided")
                    continue
                
                # Ensure content is bytes
                if not isinstance(content, bytes):
                    if isinstance(content, str):
                        # If it's a base64 string, decode it
                        import base64
                        try:
                            content = base64.b64decode(content)
                        except:
                            logger.warning(f"Failed to decode base64 content for {filename}, encoding as UTF-8")
                            content = str(content).encode('utf-8')
                    else:
                        content = bytes(content)
                
                # Validate content is not empty after conversion
                if not content or len(content) == 0:
                    logger.warning(f"Skipping attachment {filename} - content is empty after conversion")
                    continue
                
                part = MIMEBase('application', 'pdf')
                part.set_payload(content)
                encoders.encode_base64(part)
                part.add_header(
                    'Content-Disposition',
                    f'attachment; filename="{filename}"'
                )
                part.add_header(
                    'Content-Type',
                    'application/pdf'
                )
                msg.attach(part)
                logger.info(f"Attached PDF to email: {filename} ({len(content)} bytes)")
        
        # Send email
        with smtplib.SMTP(smtp_host, smtp_port) as server:
            server.starttls()
            server.login(smtp_user, smtp_password)
            server.send_message(msg)
        
        logger.info(f"Email sent via SMTP to {to}: {subject}")
        return {"ok": True, "provider": "smtp", "to": to, "subject": subject}
    
    except Exception as e:
        logger.error(f"Failed to send email via SMTP: {str(e)}", exc_info=True)
        return {"ok": False, "error": str(e), "provider": "smtp"}


async def send_email_resend(
    to: str,
    subject: str,
    body: str,
    html: Optional[str] = None,
    attachments: Optional[list[Dict[str, Any]]] = None
) -> Dict[str, Any]:
    """
    Send email via Resend API - FREE tier: 100 emails/day
    Requires: RESEND_API_KEY in .env
    """
    try:
        resend_api_key = os.getenv("RESEND_API_KEY", "")
        email_from = os.getenv("EMAIL_FROM", "noreply@thexlgym.com")
        
        if not resend_api_key:
            logger.warning("RESEND_API_KEY not configured. Email not sent.")
            return {"ok": False, "error": "RESEND_API_KEY not configured", "provider": "resend"}
        
        async with httpx.AsyncClient() as client:
            email_data = {
                "from": email_from,
                "to": [to],
                "subject": subject,
                "text": body,
            }
            
            if html:
                email_data["html"] = html
            
            if attachments and len(attachments) > 0:
                # Resend API expects attachments in a specific format
                # Format: [{"filename": "file.pdf", "content": base64_encoded_content}]
                resend_attachments = []
                import base64
                for attachment in attachments:
                    content = attachment.get('content', b'')
                    filename = attachment.get('filename', 'attachment.pdf')
                    
                    # Validate attachment has content
                    if not content:
                        logger.warning(f"Skipping attachment {filename} for Resend - no content provided")
                        continue
                    
                    if isinstance(content, bytes):
                        # Encode to base64 for Resend API
                        content_b64 = base64.b64encode(content).decode('utf-8')
                    else:
                        content_b64 = base64.b64encode(str(content).encode()).decode('utf-8')
                    
                    # Validate base64 content is not empty
                    if not content_b64:
                        logger.warning(f"Skipping attachment {filename} for Resend - base64 encoding failed")
                        continue
                    
                    resend_attachments.append({
                        "filename": filename,
                        "content": content_b64
                    })
                    logger.info(f"Prepared attachment for Resend: {filename} ({len(content)} bytes)")
                
                if resend_attachments:
                    email_data["attachments"] = resend_attachments
            
            response = await client.post(
                "https://api.resend.com/emails",
                headers={
                    "Authorization": f"Bearer {resend_api_key}",
                    "Content-Type": "application/json"
                },
                json=email_data,
                timeout=10.0
            )
            response.raise_for_status()
            result = response.json()
            
            logger.info(f"Email sent via Resend to {to}: {subject}")
            return {"ok": True, "provider": "resend", "id": result.get("id"), "to": to, "subject": subject}
    
    except httpx.HTTPStatusError as e:
        logger.error(f"Resend API error: {e.response.text}", exc_info=True)
        return {"ok": False, "error": e.response.text, "provider": "resend"}
    except Exception as e:
        logger.error(f"Failed to send email via Resend: {str(e)}", exc_info=True)
        return {"ok": False, "error": str(e), "provider": "resend"}


async def send_email(
    to: str,
    subject: str,
    body: str,
    html: Optional[str] = None,
    attachments: Optional[list[Dict[str, Any]]] = None
) -> Dict[str, Any]:
    """
    Send email using the best available free service.
    Tries: Resend (if API key set) -> SMTP (if credentials set) -> Logs as fallback
    """
    # Try Resend first (if API key is set)
    resend_api_key = os.getenv("RESEND_API_KEY", "")
    if resend_api_key:
        result = await send_email_resend(to, subject, body, html, attachments)
        if result.get("ok"):
            return result
        logger.warning(f"Resend failed, trying SMTP: {result.get('error')}")
    
    # Try SMTP (if credentials are set in database or env vars)
    smtp_config = await get_smtp_settings()
    smtp_user = smtp_config.get("user", "")
    smtp_password = smtp_config.get("password", "")
    if smtp_user and smtp_password:
        result = await send_email_smtp(to, subject, body, html, attachments)
        if result.get("ok"):
            return result
        logger.warning(f"SMTP failed: {result.get('error')}")
    
    # Fallback: Log email (for development/testing)
    logger.info(f"📧 Email would be sent to {to}: {subject}")
    logger.debug(f"Email body: {body[:200]}...")
    return {"ok": True, "info": "email_logged", "provider": "stub", "to": to, "subject": subject}

