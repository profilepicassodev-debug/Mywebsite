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
    request: Request
):
    """
    Receive InBody measurement data from device
    Also accessible at POST /setinbodydata (root level)
    
    Endpoint: POST /webhook/inbody/setinbodydata or /setinbodydata
    
    Body: JSON data from InBody device
    No authentication headers required - device configuration doesn't support custom headers
    """
    try:
        # Get request body
        body = await request.json()
        logger.info(f"📥 Received InBody data. Keys: {list(body.keys())}")
        logger.debug(f"Full InBody data: {body}")
        
        # Extract InBody user identifier
        # InBody API can send UserID (local) or UserToken (phone - global)
        inbody_user_id = body.get("iD") or body.get("UserID") or body.get("user_id") or body.get("UserId")
        inbody_user_token = body.get("Phone") or body.get("UserToken") or body.get("user_token") or body.get("userToken")
        inbody_name = body.get("Name") or body.get("name") or body.get("UserName") or body.get("user_name") or body.get("FullName") or body.get("full_name")
        
        logger.info(f"🔍 Extracted identifiers - UserID: {inbody_user_id}, UserToken/Phone: {inbody_user_token}, Name: {inbody_name}")
        
        if not inbody_user_id and not inbody_user_token:
            logger.error("❌ InBody data missing user identifier (iD/UserID or Phone/UserToken)")
            return {
                "StatusCode": "400",
                "Message": "Missing user identifier (iD/UserID or Phone/UserToken)"
            }
        
        # Try to find member from existing mapping first
        logger.info(f"🔎 Looking up member mapping for UserID: {inbody_user_id}, UserToken: {inbody_user_token}")
        member_id = get_member_from_inbody_user(inbody_user_id, inbody_user_token)
        
        # If no mapping exists, try to find member by phone number or name automatically
        if not member_id:
            logger.info(f"🔍 No mapping found, attempting automatic lookup by phone or name")
            supabase = get_client()
            
            # Fetch all active members for matching (include full_name for better matching)
            members_result = supabase.table("members").select("id, phone, first_name, last_name, full_name").eq("status", "active").execute()
            
            logger.info(f"🔍 Searching through {len(members_result.data or [])} active members for match")
            
            if members_result.data:
                # First try phone number matching (most reliable)
                if inbody_user_token:
                    normalized_phone = inbody_user_token.replace(" ", "").replace("-", "").replace("(", "").replace(")", "").strip()
                    logger.info(f"📞 Attempting phone match with: {normalized_phone}")
                    for member in members_result.data:
                        member_phone = (member.get("phone") or "").replace(" ", "").replace("-", "").replace("(", "").replace(")", "").strip()
                        if member_phone and (normalized_phone in member_phone or member_phone in normalized_phone or normalized_phone == member_phone):
                            member_id = member.get("id")
                            logger.info(f"✅ Auto-matched member by phone: {member_id} (Phone: {member.get('phone')})")
                            break
                
                # If phone didn't match, try name matching (check both full_name and first_name+last_name)
                if not member_id and inbody_name:
                    # Normalize name for comparison (lowercase, remove extra spaces)
                    normalized_inbody_name = " ".join(inbody_name.lower().split())
                    logger.info(f"👤 Attempting name match with: '{normalized_inbody_name}'")
                    for member in members_result.data:
                        # Try full_name first (more accurate)
                        member_full_name = member.get("full_name") or f"{member.get('first_name', '')} {member.get('last_name', '')}".strip()
                        normalized_member_name = " ".join(member_full_name.lower().split())
                        
                        # Check if names match (exact match or contains)
                        if normalized_member_name and (
                            normalized_inbody_name == normalized_member_name or
                            normalized_inbody_name in normalized_member_name or
                            normalized_member_name in normalized_inbody_name
                        ):
                            member_id = member.get("id")
                            logger.info(f"✅ Auto-matched member by name: {member_id} (InBody: '{inbody_name}' -> Member: '{member_full_name}')")
                            break
                
                # If we found a match, create mapping for future use
                if member_id:
                    try:
                        create_inbody_user_mapping(
                            member_id=member_id,
                            inbody_user_id=inbody_user_id or inbody_user_token or inbody_name,
                            inbody_user_token=inbody_user_token,
                            device_id=None
                        )
                        logger.info(f"✅ Auto-created mapping for UserID: {inbody_user_id or 'N/A'}, Phone: {inbody_user_token or 'N/A'}, Name: {inbody_name or 'N/A'}")
                    except Exception as map_err:
                        logger.warning(f"⚠️ Failed to create auto-mapping: {map_err}")
        
        if not member_id:
            logger.warning(f"⚠️ No member found for InBody user: UserID={inbody_user_id}, UserToken={inbody_user_token}, Name={inbody_name}")
            return {
                "StatusCode": "404",
                "Message": f"Member not found. No member found with phone: {inbody_user_token or 'N/A'} or name: {inbody_name or 'N/A'}"
            }
        
        logger.info(f"✅ Member found: {member_id}")
        
        # Get device info if available
        device_serial = body.get("DeviceSerial") or body.get("device_serial") or body.get("DeviceSerialNumber")
        device_id = None
        if device_serial:
            supabase = get_client()
            device_result = supabase.table("inbody_devices").select("id").eq("device_serial", device_serial).execute()
            if device_result.data and len(device_result.data) > 0:
                device_id = device_result.data[0].get("id")
                logger.info(f"📱 Device found: {device_id} (Serial: {device_serial})")
            else:
                logger.warning(f"⚠️ Device serial {device_serial} not found in database")
        
        # Parse measurement date
        measurement_date = None
        if body.get("TestDate") or body.get("test_date") or body.get("Date") or body.get("date"):
            try:
                date_str = body.get("TestDate") or body.get("test_date") or body.get("Date") or body.get("date")
                # Try various date formats
                try:
                measurement_date = datetime.fromisoformat(date_str.replace("Z", "+00:00"))
            except:
                    # Try other formats
                    try:
                        measurement_date = datetime.strptime(date_str, "%Y-%m-%d %H:%M:%S")
                    except:
                        measurement_date = datetime.utcnow()
                        logger.warning(f"Could not parse date {date_str}, using current time")
            except Exception as e:
                logger.warning(f"Error parsing date: {e}, using current time")
                measurement_date = datetime.utcnow()
        else:
            measurement_date = datetime.utcnow()
            logger.info("No date in request, using current time")
        
        logger.info(f"💾 Saving measurement for member {member_id}, date: {measurement_date}")
        
        # Save measurement
        measurement_id = save_inbody_measurement(
            member_id=member_id,
            inbody_user_id=inbody_user_id or inbody_user_token,
            raw_data=body,
            device_id=device_id,
            measurement_date=measurement_date
        )
        
        logger.info(f"✅ InBody measurement saved successfully: {measurement_id}")
        
        # Return success response (InBody expects this format)
        return {
            "StatusCode": "200",
            "Message": "Success",
            "MeasurementID": measurement_id
        }
        
    except Exception as e:
        logger.error(f"❌ Error processing InBody webhook: {str(e)}", exc_info=True)
        return {
            "StatusCode": "500",
            "Message": f"Error: {str(e)}"
        }


@router.get("/inbody/getuserinfo")
@router.post("/inbody/getuserinfo")
async def get_user_info(
    request: Request
):
    """
    Get member information for InBody device
    Called by device to look up member details by phone or member ID
    Endpoint: GET/POST /webhook/inbody/getuserinfo or /getuserinfo (root level)
    
    Query params (GET) or Body (POST):
    - phone: Phone number to search
    - member_id: Member ID to search
    - user_id: Alternative field name for member ID
    
    No authentication headers required - device configuration doesn't support custom headers
    """
    try:
        supabase = get_client()
        
        # Get parameters from query (GET) or body (POST)
        phone = None
        member_id = None
        user_id = None
        
        name = None
        if request.method == "POST":
            try:
                body = await request.json()
                phone = body.get("phone") or body.get("Phone")
                member_id = body.get("member_id") or body.get("MemberID") or body.get("memberId")
                user_id = body.get("user_id") or body.get("UserID")
                name = body.get("name") or body.get("Name") or body.get("user_name") or body.get("UserName")
            except:
                # If body parsing fails, try query params
                params = dict(request.query_params)
                phone = params.get("phone") or params.get("Phone")
                member_id = params.get("member_id") or params.get("MemberID") or params.get("memberId")
                user_id = params.get("user_id") or params.get("UserID")
                name = params.get("name") or params.get("Name")
        else:
            # GET request - get from query params
            params = dict(request.query_params)
            phone = params.get("phone") or params.get("Phone")
            member_id = params.get("member_id") or params.get("MemberID") or params.get("memberId")
            user_id = params.get("user_id") or params.get("UserID")
            name = params.get("name") or params.get("Name")
        
        logger.info(f"🔍 getuserinfo called - phone: {phone}, member_id: {member_id}, user_id: {user_id}, name: {name}")
        
        # Use user_id if provided, otherwise member_id
        search_id = user_id or member_id
        
        # Search for member by phone, ID, or name
        member = None
        if phone:
            # Normalize phone (remove spaces, dashes, etc.)
            normalized_phone = phone.replace(" ", "").replace("-", "").replace("(", "").replace(")", "").strip()
            # Search members by phone
            result = supabase.table("members").select("*").eq("status", "active").execute()
            if result.data:
                for m in result.data:
                    member_phone = (m.get("phone") or "").replace(" ", "").replace("-", "").replace("(", "").replace(")", "").strip()
                    if member_phone and (normalized_phone in member_phone or member_phone in normalized_phone or normalized_phone == member_phone):
                        member = m
                        logger.info(f"✅ Member found by phone: {member.get('id')}")
                        break
        elif search_id:
            # Search by member ID
            result = supabase.table("members").select("*").eq("id", search_id).eq("status", "active").single().execute()
            if result.data:
                member = result.data
                logger.info(f"✅ Member found by ID: {member.get('id')}")
        elif name:
            # Search by name (first try exact match, then partial)
            normalized_name = " ".join(name.lower().split())
            result = supabase.table("members").select("*").eq("status", "active").execute()
            if result.data:
                for m in result.data:
                    member_full_name = f"{m.get('first_name', '')} {m.get('last_name', '')}".strip()
                    normalized_member_name = " ".join(member_full_name.lower().split())
                    if normalized_member_name and (
                        normalized_name == normalized_member_name or
                        normalized_name in normalized_member_name or
                        normalized_member_name in normalized_name
                    ):
                        member = m
                        logger.info(f"✅ Member found by name: {member.get('id')} (Search: '{name}' -> Member: '{member_full_name}')")
                        break
        
        if not member:
            logger.warning(f"⚠️ Member not found - phone: {phone}, id: {search_id}, name: {name}")
            return {
                "StatusCode": "404",
                "Message": "Member not found"
            }
        
        # Format response for InBody device (return member information)
        return {
            "StatusCode": "200",
            "Message": "Success",
            "MemberID": member.get("id"),
            "Name": f"{member.get('first_name', '')} {member.get('last_name', '')}".strip(),
            "Phone": member.get("phone", ""),
            "Email": member.get("email", ""),
            "Gender": member.get("gender", ""),
            "BirthDate": member.get("date_of_birth", ""),
            "Status": member.get("status", "active")
        }
        
    except Exception as e:
        logger.error(f"❌ Error getting user info: {str(e)}", exc_info=True)
        return {
            "StatusCode": "500",
            "Message": f"Error: {str(e)}"
        }


@router.post("/inbody/bcmachinerecords")
async def receive_inbody_result_sheet(
    request: Request
):
    """
    Receive InBody ResultsSheet data from device (Base64 encoded)
    Called by device to send results sheet data (PDF/image)
    Endpoint: POST /webhook/inbody/bcmachinerecords or /api/BCMachineRecords
    
    Body: JSON data with Base64 encoded results sheet
    Expected fields:
    - Base64 encoded data (PDF/image) - may be in various field names (Data, Base64, Sheet, etc.)
    - UserID or Phone for member identification
    - DeviceSerial (optional)
    - TestDate (optional)
    
    No authentication headers required - device configuration doesn't support custom headers
    """
    try:
        supabase = get_client()
        
        # Get request body
        body = await request.json()
        logger.info(f"📥 Received InBody ResultsSheet data. Keys: {list(body.keys())}")
        
        # Extract user identifier and base64 data
        inbody_user_id = body.get("iD") or body.get("UserID") or body.get("user_id") or body.get("UserId")
        inbody_user_token = body.get("Phone") or body.get("UserToken") or body.get("user_token") or body.get("userToken")
        inbody_name = body.get("Name") or body.get("name") or body.get("UserName") or body.get("user_name") or body.get("FullName") or body.get("full_name")
        
        # Extract base64 encoded sheet data
        # Could be in various field names
        base64_data = body.get("Data") or body.get("data") or body.get("Base64") or body.get("base64") or body.get("Sheet") or body.get("sheet") or body.get("ResultsSheet") or body.get("result_sheet")
        
        if not inbody_user_id and not inbody_user_token:
            logger.error("❌ InBody ResultsSheet data missing user identifier")
            return {
                "StatusCode": "400",
                "Message": "Missing user identifier"
            }
        
        if not base64_data:
            logger.warning("⚠️ InBody ResultsSheet data missing Base64 content")
            # Still process if we have user info, might be in a different format
        
        # Try to find member from existing mapping first
        member_id = get_member_from_inbody_user(inbody_user_id, inbody_user_token)
        
        # If no mapping exists, try to find member by phone number or name automatically
        if not member_id:
            logger.info(f"🔍 No mapping found for results sheet, attempting automatic lookup by phone or name")
            
            # Fetch all active members for matching
            members_result = supabase.table("members").select("id, phone, first_name, last_name").eq("status", "active").execute()
            
            if members_result.data:
                # First try phone number matching (most reliable)
                if inbody_user_token:
                    normalized_phone = inbody_user_token.replace(" ", "").replace("-", "").replace("(", "").replace(")", "").strip()
                    for member in members_result.data:
                        member_phone = (member.get("phone") or "").replace(" ", "").replace("-", "").replace("(", "").replace(")", "").strip()
                        if member_phone and (normalized_phone in member_phone or member_phone in normalized_phone or normalized_phone == member_phone):
                            member_id = member.get("id")
                            logger.info(f"✅ Auto-matched member by phone for results sheet: {member_id}")
                            break
                
                # If phone didn't match, try name matching
                if not member_id and inbody_name:
                    # Normalize name for comparison (lowercase, remove extra spaces)
                    normalized_inbody_name = " ".join(inbody_name.lower().split())
                    for member in members_result.data:
                        member_full_name = f"{member.get('first_name', '')} {member.get('last_name', '')}".strip()
                        normalized_member_name = " ".join(member_full_name.lower().split())
                        
                        # Check if names match (exact match or contains)
                        if normalized_member_name and (
                            normalized_inbody_name == normalized_member_name or
                            normalized_inbody_name in normalized_member_name or
                            normalized_member_name in normalized_inbody_name
                        ):
                            member_id = member.get("id")
                            logger.info(f"✅ Auto-matched member by name for results sheet: {member_id} (InBody: '{inbody_name}' -> Member: '{member_full_name}')")
                            break
                
                # If we found a match, create mapping for future use
                if member_id:
                    try:
                        create_inbody_user_mapping(
                            member_id=member_id,
                            inbody_user_id=inbody_user_id or inbody_user_token or inbody_name,
                            inbody_user_token=inbody_user_token,
                            device_id=None
                        )
                        logger.info(f"✅ Auto-created mapping for results sheet")
                    except Exception as map_err:
                        logger.warning(f"⚠️ Failed to create auto-mapping: {map_err}")
        
        if not member_id:
            logger.warning(f"⚠️ No member found for InBody user: {inbody_user_id or 'N/A'}, Phone: {inbody_user_token or 'N/A'}, Name: {inbody_name or 'N/A'}")
            return {
                "StatusCode": "404",
                "Message": f"Member not found. No member found with phone: {inbody_user_token or 'N/A'} or name: {inbody_name or 'N/A'}"
            }
        
        # Get device info if available
        device_serial = body.get("DeviceSerial") or body.get("device_serial") or body.get("DeviceSerialNumber")
        device_id = None
        if device_serial:
            device_result = supabase.table("inbody_devices").select("id").eq("device_serial", device_serial).execute()
            if device_result.data and len(device_result.data) > 0:
                device_id = device_result.data[0].get("id")
        
        # Get member location for filtering
        member_result = supabase.table("members").select("location_id").eq("id", member_id).execute()
        location_id = member_result.data[0].get("location_id") if member_result.data else None
        
        # Store results sheet data
        # If base64 data is provided, you can decode and save to storage
        # For now, store the raw data reference
        sheet_data = {
            "member_id": member_id,
            "location_id": location_id,
            "inbody_user_id": inbody_user_id or inbody_user_token,
            "device_id": device_id,
            "raw_data": body,  # Store full request body
            "has_base64_data": bool(base64_data),
            "test_date": body.get("TestDate") or body.get("test_date") or body.get("Date"),
            "created_at": datetime.utcnow().isoformat()
        }
        
        # TODO: If base64_data is provided, decode and upload to storage
        # Then update sheet_data with file_url
        
        # Store in a results sheet table or link to measurement
        # For now, we'll store in nutrition_result_sheets table or create a new table
        # Check if there's a recent measurement to link this to
        measurement_result = supabase.table("inbody_measurements").select("id").eq("member_id", member_id).order("measurement_date", desc=True).limit(1).execute()
        if measurement_result.data and len(measurement_result.data) > 0:
            sheet_data["measurement_id"] = measurement_result.data[0].get("id")
        
        # Insert into nutrition_result_sheets table
        # Note: You may want to create a dedicated inbody_result_sheets table
        result = supabase.table("nutrition_result_sheets").insert({
            **sheet_data,
            "sheet_url": None,  # Will be set when file is uploaded to storage
            "notes": f"InBody ResultsSheet - Auto-uploaded from device",
            "uploaded_at": datetime.utcnow().isoformat(),
            "uploaded_by": "system"  # System upload
        }).execute()
        
        logger.info(f"✅ InBody ResultsSheet received and stored: {result.data[0].get('id') if result.data else 'failed'}")
        
        return {
            "StatusCode": "200",
            "Message": "Success",
            "SheetID": result.data[0].get("id") if result.data else None
        }
        
    except Exception as e:
        logger.error(f"❌ Error processing InBody ResultsSheet: {str(e)}", exc_info=True)
        return {
            "StatusCode": "500",
            "Message": f"Error: {str(e)}"
        }


@router.get("/inbody/test")
async def test_inbody_connection():
    """
    Test endpoint for InBody connection
    Returns endpoint info and test status
    """
        return {
            "success": True,
        "message": "InBody webhook endpoints are active",
        "endpoints": {
            "data": "/webhook/inbody/setinbodydata or /setinbodydata",
            "user_info": "/webhook/inbody/getuserinfo or /getuserinfo",
            "results_sheet": "/webhook/inbody/bcmachinerecords or /api/BCMachineRecords"
        },
        "note": "No authentication headers required - devices don't support custom headers"
    }
