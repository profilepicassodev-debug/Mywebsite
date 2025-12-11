"""
InBody Webhook Endpoint
Receives measurement data from InBody devices via Web API
"""
from fastapi import APIRouter, Request, HTTPException, Header, Depends
from typing import Optional, Dict, Any
import logging
from datetime import datetime
from app.services.inbody_service import (
    get_member_from_inbody_user,
    save_inbody_measurement,
    create_inbody_user_mapping
)
from app.services.supabase_client import get_client

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/webhook", tags=["inbody"])


@router.post("/inbody/setinbodydata")
async def receive_inbody_data(
    request: Request,
    account: Optional[str] = Header(None, alias="Account"),
    api_key: Optional[str] = Header(None, alias="API-KEY")
):
    """
    Receive InBody measurement data from device
    Also accessible at POST /setinbodydata (root level)
    """
    """
    Receive InBody measurement data from device
    Endpoint: POST /webhook/inbody/setinbodydata
    
    Headers required:
    - Account: InBody account name
    - API-KEY: InBody API key
    
    Body: JSON data from InBody device
    """
    try:
        # Verify API key (you should store valid API keys in environment variables)
        # For now, we'll accept any request with Account and API-KEY headers
        if not account or not api_key:
            logger.warning("InBody webhook called without Account or API-KEY headers")
            # Still process if headers are missing (for testing)
        
        # Get request body
        body = await request.json()
        logger.info(f"Received InBody data: {body}")
        
        # Extract InBody user identifier
        # InBody API can send UserID (local) or UserToken (phone - global)
        inbody_user_id = body.get("iD") or body.get("UserID") or body.get("user_id")
        inbody_user_token = body.get("Phone") or body.get("UserToken") or body.get("user_token")
        
        if not inbody_user_id and not inbody_user_token:
            logger.error("InBody data missing user identifier (iD/UserID or Phone/UserToken)")
            return {
                "StatusCode": "400",
                "Message": "Missing user identifier"
            }
        
        # Find member from InBody user mapping
        member_id = get_member_from_inbody_user(inbody_user_id, inbody_user_token)
        
        if not member_id:
            logger.warning(f"No member mapping found for InBody user: {inbody_user_id or inbody_user_token}")
            # Could optionally create a new member or return error
            return {
                "StatusCode": "404",
                "Message": "Member not found. Please map InBody user to member first."
            }
        
        # Get device info if available
        device_serial = body.get("DeviceSerial") or body.get("device_serial")
        device_id = None
        if device_serial:
            supabase = get_client()
            device_result = supabase.table("inbody_devices").select("id").eq("device_serial", device_serial).execute()
            if device_result.data and len(device_result.data) > 0:
                device_id = device_result.data[0].get("id")
        
        # Parse measurement date
        measurement_date = None
        if body.get("TestDate") or body.get("test_date") or body.get("Date"):
            try:
                date_str = body.get("TestDate") or body.get("test_date") or body.get("Date")
                measurement_date = datetime.fromisoformat(date_str.replace("Z", "+00:00"))
            except:
                measurement_date = datetime.utcnow()
        else:
            measurement_date = datetime.utcnow()
        
        # Save measurement
        measurement_id = save_inbody_measurement(
            member_id=member_id,
            inbody_user_id=inbody_user_id or inbody_user_token,
            raw_data=body,
            device_id=device_id,
            measurement_date=measurement_date
        )
        
        logger.info(f"InBody measurement saved successfully: {measurement_id}")
        
        # Return success response (InBody expects this format)
        return {
            "StatusCode": "200",
            "Message": "Success",
            "MeasurementID": measurement_id
        }
        
    except Exception as e:
        logger.error(f"Error processing InBody webhook: {str(e)}", exc_info=True)
        return {
            "StatusCode": "500",
            "Message": f"Error: {str(e)}"
        }


@router.get("/inbody/test")
async def test_inbody_connection(
    account: Optional[str] = Header(None, alias="Account"),
    api_key: Optional[str] = Header(None, alias="API-KEY")
):
    """
    Test endpoint for InBody connection
    Returns success if headers are present
    """
    if account and api_key:
        return {
            "success": True,
            "message": "Connection successful",
            "account": account
        }
    else:
        raise HTTPException(
            status_code=401,
            detail="Missing Account or API-KEY headers"
        )
