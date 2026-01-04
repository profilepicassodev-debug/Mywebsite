"""
eSSL Biometric Device Webhook Service
Handles decryption, processing, and mapping of eSSL punch machine data
"""
import json
import base64
from datetime import datetime
from typing import Optional, Dict, Any
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
from cryptography.hazmat.backends import default_backend
from app.services.supabase_client import get_client

# eSSL encryption key (32 characters)
# If password is less than 32 chars, pad with '1' to make it 32 chars
# Password from eBioserver: "Thexlgym@2025" (13 chars) -> padded to 32 chars
# Username: thexlgymsngli@gmil.com
# Password: Thexlgym@2025
# Padded key: Thexlgym@2025 + (19 '1's) = 32 characters
ESSL_ENCRYPTION_KEY = "Thexlgym@20251111111111111111111"


def decrypt_essl_data(encrypted_data: str, key: str = ESSL_ENCRYPTION_KEY) -> Dict[str, Any]:
    """
    Decrypt eSSL encrypted data using AES-256-CBC
    
    Args:
        encrypted_data: Base64 encoded encrypted string
        key: 32-character encryption key (default: essl1234111111111111111111111111)
    
    Returns:
        Decrypted JSON data as dictionary
    """
    try:
        # Decode base64
        encrypted_bytes = base64.b64decode(encrypted_data)
        
        # Extract IV (first 16 bytes) and ciphertext
        iv = encrypted_bytes[:16]
        ciphertext = encrypted_bytes[16:]
        
        # Create cipher
        cipher = Cipher(
            algorithms.AES(key.encode('utf-8')),
            modes.CBC(iv),
            backend=default_backend()
        )
        decryptor = cipher.decryptor()
        
        # Decrypt
        decrypted_bytes = decryptor.update(ciphertext) + decryptor.finalize()
        
        # Remove PKCS7 padding
        padding_length = decrypted_bytes[-1]
        decrypted_bytes = decrypted_bytes[:-padding_length]
        
        # Parse JSON
        decrypted_json = decrypted_bytes.decode('utf-8')
        return json.loads(decrypted_json)
    
    except Exception as e:
        raise ValueError(f"Failed to decrypt eSSL data: {str(e)}")


def parse_essl_webhook(data: Dict[str, Any], encryption_key: Optional[str] = None) -> Dict[str, Any]:
    """
    Parse eSSL webhook data (handles both encrypted and unencrypted formats)
    
    Args:
        data: Webhook payload from eSSL
        encryption_key: Optional encryption key (uses default if not provided)
    
    Returns:
        Parsed transaction data
    """
    # Check if data is encrypted (has "data" key with base64 string)
    if "data" in data and isinstance(data["data"], str):
        # Encrypted format
        key = encryption_key or ESSL_ENCRYPTION_KEY
        decrypted = decrypt_essl_data(data["data"], key)
        return decrypted
    else:
        # Unencrypted format
        return data


async def get_user_mapping(essl_user_id: str, device_serial: str) -> Optional[Dict[str, Any]]:
    """
    Get member or staff mapping for eSSL UserId
    
    Args:
        essl_user_id: eSSL UserId from webhook
        device_serial: Device serial number
    
    Returns:
        Mapping dict with user_type, member_id/staff_id, or None if not found
    """
    supabase = get_client()
    
    try:
        result = supabase.table("essl_user_mapping").select(
            "id, essl_user_id, member_id, staff_id, user_type, device_serial_number"
        ).eq("essl_user_id", essl_user_id).eq("device_serial_number", device_serial).eq("is_active", True).execute()
        
        if result.data and len(result.data) > 0:
            return result.data[0]
        return None
    except Exception as e:
        print(f"Error fetching user mapping: {e}")
        return None


async def get_device_location(serial_number: str) -> Optional[str]:
    """
    Get location_id for eSSL device by serial number
    
    Args:
        serial_number: Device serial number
    
    Returns:
        location_id UUID string or None
    """
    supabase = get_client()
    
    try:
        result = supabase.table("essl_devices").select("location_id").eq("serial_number", serial_number).eq("is_active", True).single().execute()
        
        if result.data:
            return result.data.get("location_id")
        return None
    except Exception as e:
        print(f"Error fetching device location: {e}")
        return None


async def create_attendance_from_essl(
    transaction_data: Dict[str, Any],
    user_mapping: Dict[str, Any],
    location_id: Optional[str]
) -> Dict[str, Any]:
    """
    Create attendance record from eSSL transaction
    
    Args:
        transaction_data: Parsed eSSL transaction data
        user_mapping: User mapping from essl_user_mapping table
        location_id: Location ID from device
    
    Returns:
        Created attendance record
    """
    import logging
    logger = logging.getLogger(__name__)
    
    supabase = get_client()
    
    log_datetime = datetime.strptime(transaction_data["LogDateTime"], "%Y-%m-%d %H:%M:%S")
    
    if user_mapping["user_type"] == "member":
        logger.info(f"📋 Creating member attendance for member_id: {user_mapping['member_id']}, DateTime: {log_datetime.isoformat()}")
        # Create member attendance
        attendance_data = {
            "member_id": user_mapping["member_id"],
            "location_id": location_id,
            "check_in": log_datetime.isoformat(),
            "essl_transaction_id": None,  # Will be updated after transaction is saved
        }
        
        # Check if there's an open attendance (check_in without check_out) for today
        today_start = log_datetime.replace(hour=0, minute=0, second=0, microsecond=0).isoformat()
        today_end = log_datetime.replace(hour=23, minute=59, second=59, microsecond=999999).isoformat()
        
        # Get existing attendance for today
        existing_result = supabase.table("attendance").select("*").eq("member_id", user_mapping["member_id"]).gte("check_in", today_start).lte("check_in", today_end).is_("check_out", "null").execute()
        existing = existing_result.data if existing_result.data else []
        
        if len(existing) > 0:
            # Update existing record with check_out
            attendance_id = existing[0]["id"]
            logger.info(f"🔄 Updating existing attendance record {attendance_id} with check_out: {log_datetime.isoformat()}")
            supabase.table("attendance").update({
                "check_out": log_datetime.isoformat(),
                "check_out_transaction_id": None  # Will be updated
            }).eq("id", attendance_id).execute()
            return {"id": attendance_id, "type": "check_out", "updated": True}
        else:
            # Create new check_in record
            logger.info(f"✨ Creating new check_in attendance record for member_id: {user_mapping['member_id']}")
            result = supabase.table("attendance").insert(attendance_data).execute()
            if result.data:
                logger.info(f"✅ Attendance record created successfully: {result.data[0]['id']}")
                return {"id": result.data[0]["id"], "type": "check_in", "created": True}
            else:
                logger.error(f"❌ Failed to create attendance record - no data returned")
                return {"error": "Failed to create attendance record"}
    
    elif user_mapping["user_type"] == "staff":
        # Create staff attendance
        attendance_date = log_datetime.date().isoformat()
        
        # Check if staff attendance exists for today
        existing = supabase.table("staff_attendance").select("*").eq("staff_id", user_mapping["staff_id"]).eq("date", attendance_date).execute()
        
        if existing.data and len(existing.data) > 0:
            # Update existing record
            attendance_id = existing.data[0]["id"]
            update_data = {}
            
            if not existing[0].get("check_in"):
                update_data["check_in"] = log_datetime.isoformat()
            elif not existing[0].get("check_out"):
                update_data["check_out"] = log_datetime.isoformat()
            
            if update_data:
                supabase.table("staff_attendance").update(update_data).eq("id", attendance_id).execute()
                return {"id": attendance_id, "type": "update", "updated": True}
        else:
            # Create new record
            attendance_data = {
                "staff_id": user_mapping["staff_id"],
                "location_id": location_id,
                "date": attendance_date,
                "check_in": log_datetime.isoformat(),
                "status": "present",
                "essl_transaction_id": None,  # Will be updated
            }
            result = supabase.table("staff_attendance").insert(attendance_data).execute()
            if result.data:
                return {"id": result.data[0]["id"], "type": "check_in", "created": True}
    
    return {"error": "Unknown user type"}


async def save_essl_transaction(
    transaction_data: Dict[str, Any],
    attendance_record: Optional[Dict[str, Any]] = None,
    user_mapping: Optional[Dict[str, Any]] = None
) -> Optional[str]:
    """
    Save eSSL transaction to database
    
    Args:
        transaction_data: Parsed eSSL transaction data
        attendance_record: Created attendance record (if any)
        user_mapping: User mapping dict (member/staff)
    
    Returns:
        Transaction ID or None
    """
    supabase = get_client()
    
    log_datetime = datetime.strptime(transaction_data["LogDateTime"], "%Y-%m-%d %H:%M:%S")
    
    transaction_record = {
        "essl_user_id": transaction_data["UserId"],
        "log_date_time": log_datetime.isoformat(),
        "serial_number": transaction_data["SerialNumber"],
        "transaction_mode": transaction_data.get("TransactionMode", ""),
        "direction": transaction_data.get("Direction", ""),
        "raw_data": transaction_data,
        "processed": attendance_record is not None,
        "attendance_id": None,
        "staff_attendance_id": None,
    }
    
    # Set attendance IDs based on user type
    if attendance_record and user_mapping:
        if user_mapping.get("user_type") == "member":
            transaction_record["attendance_id"] = attendance_record.get("id")
        elif user_mapping.get("user_type") == "staff":
            transaction_record["staff_attendance_id"] = attendance_record.get("id")
    
    result = supabase.table("essl_transactions").insert(transaction_record).execute()
    
    if result.data:
        transaction_id = result.data[0]["id"]
        
        # Update attendance record with transaction ID
        if attendance_record and user_mapping:
            if user_mapping.get("user_type") == "member":
                if attendance_record.get("type") == "check_in":
                    supabase.table("attendance").update({
                        "check_in_transaction_id": transaction_id,
                        "essl_transaction_id": transaction_id
                    }).eq("id", attendance_record["id"]).execute()
                elif attendance_record.get("type") == "check_out":
                    supabase.table("attendance").update({
                        "check_out_transaction_id": transaction_id
                    }).eq("id", attendance_record["id"]).execute()
            elif user_mapping.get("user_type") == "staff":
                supabase.table("staff_attendance").update({
                    "essl_transaction_id": transaction_id
                }).eq("id", attendance_record["id"]).execute()
        
        return transaction_id
    
    return None
