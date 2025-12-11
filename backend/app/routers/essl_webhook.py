"""
eSSL Biometric Device Webhook Endpoint
Receives punch data from eSSL devices and processes attendance
"""
from fastapi import APIRouter, Request, HTTPException, Header
from fastapi.responses import JSONResponse
from typing import Optional, Dict, Any
import logging
from app.services.essl_service import (
    parse_essl_webhook,
    get_user_mapping,
    get_device_location,
    create_attendance_from_essl,
    save_essl_transaction
)

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/webhook/essl", tags=["essl-webhook"])


@router.post("/punch")
async def receive_essl_punch(
    request: Request,
    x_essl_key: Optional[str] = Header(None, alias="X-eSSL-Key")
):
    """
    Receive eSSL punch data webhook
    
    Supports both encrypted and unencrypted formats:
    - Encrypted: {"data": "base64_encrypted_string"}
    - Unencrypted: {"UserId": "1255", "LogDateTime": "2023-05-19 16:27:09", ...}
    
    Returns:
        {"StatusCode": "200", "Message": "Success"}
    """
    try:
        # Get request body
        body = await request.json()
        
        # Use custom encryption key from header if provided, otherwise use default
        encryption_key = x_essl_key if x_essl_key else None
        
        # Parse webhook data (handles both encrypted and unencrypted)
        transaction_data = parse_essl_webhook(body, encryption_key)
        
        # Validate required fields
        required_fields = ["UserId", "LogDateTime", "SerialNumber"]
        for field in required_fields:
            if field not in transaction_data:
                logger.error(f"Missing required field: {field}")
                raise HTTPException(status_code=400, detail=f"Missing required field: {field}")
        
        logger.info(f"Received eSSL transaction: UserId={transaction_data['UserId']}, SerialNumber={transaction_data['SerialNumber']}")
        
        # Get device location
        location_id = await get_device_location(transaction_data["SerialNumber"])
        if not location_id:
            logger.warning(f"Device {transaction_data['SerialNumber']} not found or inactive")
            # Continue processing even if device not mapped
        
        # Get user mapping (member or staff)
        user_mapping = await get_user_mapping(
            transaction_data["UserId"],
            transaction_data["SerialNumber"]
        )
        
        if not user_mapping:
            logger.warning(f"User mapping not found for eSSL UserId: {transaction_data['UserId']} on device {transaction_data['SerialNumber']}")
            # Save transaction anyway for manual processing
            await save_essl_transaction(transaction_data, None, None)
            
            return JSONResponse(
                status_code=200,
                content={"StatusCode": "200", "Message": "Received but user not mapped"}
            )
        
        # Create attendance record
        attendance_record = await create_attendance_from_essl(
            transaction_data,
            user_mapping,
            location_id
        )
        
        # Save transaction with attendance link
        transaction_id = await save_essl_transaction(transaction_data, attendance_record, user_mapping)
        
        logger.info(f"Processed eSSL transaction: {transaction_id}, Attendance: {attendance_record}")
        
        # TODO: Trigger follow-up notifications if needed
        # await trigger_followup_notifications(attendance_record, user_mapping)
        
        return JSONResponse(
            status_code=200,
            content={"StatusCode": "200", "Message": "Success"}
        )
    
    except ValueError as e:
        logger.error(f"Decryption error: {e}")
        return JSONResponse(
            status_code=400,
            content={"StatusCode": "400", "Message": f"Decryption failed: {str(e)}"}
        )
    except Exception as e:
        logger.error(f"Error processing eSSL webhook: {e}", exc_info=True)
        return JSONResponse(
            status_code=500,
            content={"StatusCode": "500", "Message": f"Internal server error: {str(e)}"}
        )


@router.get("/health")
async def health_check():
    """Health check endpoint for eSSL webhook"""
    return {"status": "ok", "service": "essl-webhook"}
