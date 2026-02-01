"""
InBody WebAPI Integration Service
Handles InBody device integration, webhook processing, and data management
"""
import logging
import httpx
from typing import Optional, Dict, Any, List
from datetime import datetime
from app.services.supabase_client import get_client
from app.services.supabase import create_doc, get_doc, list_docs, update_doc

logger = logging.getLogger(__name__)


class InBodyService:
    """Service for InBody WebAPI integration"""
    
    @staticmethod
    async def process_webhook_data(webhook_data: Dict[str, Any]) -> Dict[str, Any]:
        """
        Process incoming webhook data from InBody API
        
        Expected webhook payload:
        {
            "EquipSerial": "CC71700163",
            "TelHP": "01012344733",
            "UserID": "1234",
            "TestDatetimes": "20190811120103",
            "Account": "thexlgym2",
            "Equip": "InBody770",
            "Type": "InBody",
            "IsTempData": "false"
        }
        
        Returns:
            dict: Processing result with measurement_id and status
        """
        try:
            supabase = get_client()
            
            # Extract webhook data
            equip_serial = webhook_data.get("EquipSerial")
            user_token = webhook_data.get("TelHP")  # Phone number (UserToken)
            user_id = webhook_data.get("UserID")  # Local UserID
            test_datetime = webhook_data.get("TestDatetimes")
            account_name = webhook_data.get("Account")
            equip_model = webhook_data.get("Equip")
            is_temp_data = webhook_data.get("IsTempData", "false").lower() == "true"
            
            logger.info(f"Processing InBody webhook: Serial={equip_serial}, UserID={user_id}, UserToken={user_token}, DateTime={test_datetime}, IsTempData={is_temp_data}")
            
            # Note: We store TempData but mark it as needing review
            # According to InBody docs, if TempData is not reviewed, API calls will return 401
            # We'll store it and allow staff to review it in the admin panel
            
            # Find device by serial number
            device_result = supabase.table("inbody_devices")\
                .select("*")\
                .eq("device_serial", equip_serial)\
                .eq("is_active", True)\
                .execute()
            
            if not device_result.data or len(device_result.data) == 0:
                logger.warning(f"InBody device not found: {equip_serial}")
                return {
                    "success": False,
                    "message": f"Device not found: {equip_serial}",
                    "error": "device_not_found"
                }
            
            device = device_result.data[0]
            device_id = device.get("id")
            
            # Update device model if it changed (e.g., if webhook says InBody770 but DB has InBody270)
            # This handles cases where device model info might be outdated
            if equip_model and device.get("device_model") != equip_model:
                try:
                    supabase.table("inbody_devices")\
                        .update({"device_model": equip_model})\
                        .eq("id", device_id)\
                        .execute()
                    logger.info(f"Updated device model from {device.get('device_model')} to {equip_model} for device {equip_serial}")
                    device["device_model"] = equip_model
                except Exception as update_error:
                    logger.warning(f"Failed to update device model: {str(update_error)}")
            
            # Find member by UserID or UserToken (phone)
            member_id = None
            
            # Try to find by UserID first (local to device)
            if user_id:
                mapping_result = supabase.table("inbody_user_mapping")\
                    .select("*")\
                    .eq("inbody_user_id", user_id)\
                    .eq("device_id", device_id)\
                    .eq("is_active", True)\
                    .execute()
                
                if mapping_result.data and len(mapping_result.data) > 0:
                    member_id = mapping_result.data[0].get("member_id")
                    logger.info(f"Found member by UserID: {user_id} -> Member: {member_id}")
            
            # If not found by UserID, try UserToken (phone - global search)
            if not member_id and user_token:
                # Remove any non-digit characters from phone
                clean_phone = ''.join(filter(str.isdigit, user_token))
                
                # Search members by phone
                members_result = supabase.table("members")\
                    .select("id")\
                    .or_(f"phone.eq.{clean_phone},phone.eq.{user_token}")\
                    .limit(1)\
                    .execute()
                
                if members_result.data and len(members_result.data) > 0:
                    member_id = members_result.data[0].get("id")
                    logger.info(f"Found member by phone (UserToken): {user_token} -> Member: {member_id}")
                    
                    # Create or update user mapping
                    if member_id and user_id:
                        try:
                            mapping_data = {
                                "inbody_user_id": user_id,
                                "inbody_user_token": user_token,
                                "member_id": member_id,
                                "device_id": device_id,
                                "is_active": True,
                                "updated_at": datetime.utcnow().isoformat()
                            }
                            
                            # Check if mapping exists
                            existing_mapping = supabase.table("inbody_user_mapping")\
                                .select("id")\
                                .eq("inbody_user_id", user_id)\
                                .eq("device_id", device_id)\
                                .execute()
                            
                            if existing_mapping.data and len(existing_mapping.data) > 0:
                                # Update existing mapping
                                supabase.table("inbody_user_mapping")\
                                    .update(mapping_data)\
                                    .eq("id", existing_mapping.data[0].get("id"))\
                                    .execute()
                            else:
                                # Create new mapping
                                create_doc("inbody_user_mapping", mapping_data)
                            
                            logger.info(f"Created/updated user mapping: UserID={user_id} -> Member={member_id}")
                        except Exception as mapping_error:
                            logger.warning(f"Failed to create user mapping: {str(mapping_error)}")
            
            # If member not found, we'll still store the measurement for manual review
            if not member_id:
                logger.warning(f"Member not found for UserID={user_id}, UserToken={user_token}. Storing measurement for manual review.")
                # We'll continue processing but mark it as needing review
                # member_id will be NULL, which is allowed in the schema
            
            # Parse test datetime (format: YYYYMMDDHHmmss)
            try:
                if len(test_datetime) == 14:
                    measurement_date = datetime.strptime(test_datetime, "%Y%m%d%H%M%S")
                else:
                    measurement_date = datetime.utcnow()
            except Exception as date_error:
                logger.warning(f"Failed to parse test datetime: {test_datetime}, error: {str(date_error)}")
                measurement_date = datetime.utcnow()
            
            # Try to fetch detailed measurement data from InBody API (optional)
            # If API call fails, we'll use webhook data only
            detailed_data = {}
            try:
                detailed_data = await InBodyService.fetch_measurement_details(
                    device=device,
                    user_id=user_id,
                    user_token=user_token,
                    test_datetime=test_datetime
                )
            except Exception as api_error:
                logger.warning(f"Failed to fetch detailed data from InBody API: {str(api_error)}. Using webhook data only.")
            
            # Combine webhook data with detailed API data (if available)
            raw_data = {
                **webhook_data,
                "detailed_data": detailed_data if detailed_data else None
            }
            
            # Extract common metrics from detailed data (if available)
            # Otherwise, we'll store webhook data and extract metrics later if needed
            extracted_metrics = InBodyService.extract_metrics(detailed_data) if detailed_data else {}
            
            # Create measurement record
            # Note: member_id can be NULL if member not found - staff can link it later
            measurement_data = {
                "member_id": member_id,  # Can be NULL
                "inbody_user_id": user_id,
                "device_id": device_id,
                "measurement_date": measurement_date.isoformat(),
                "raw_data": raw_data,
                "is_temp_data": is_temp_data,
                "needs_review": is_temp_data or (member_id is None),  # Needs review if TempData OR member not found
                **extracted_metrics
            }
            
            measurement_id = create_doc("inbody_measurements", measurement_data)
            logger.info(f"Created InBody measurement: {measurement_id} for member {member_id} (TempData: {is_temp_data}, NeedsReview: {measurement_data['needs_review']})")
            
            # Update device last_sync
            supabase.table("inbody_devices")\
                .update({"last_sync": datetime.utcnow().isoformat()})\
                .eq("id", device_id)\
                .execute()
            
            # Create notification for staff if member not found or needs review
            if member_id is None or measurement_data["needs_review"]:
                try:
                    from app.services.notification_helper import create_notifications_for_location_admins
                    
                    location_id = device.get("location_id")
                    if location_id:
                        if member_id is None:
                            notification_title = "InBody Measurement - Member Not Found"
                            notification_body = f"InBody measurement received but member not found. UserID: {user_id}, Phone: {user_token}. Please review and link to member."
                        else:
                            notification_title = "InBody Measurement - Needs Review"
                            notification_body = f"InBody measurement received for member but requires review (TempData). Please verify and approve."
                        
                        create_notifications_for_location_admins(
                            title=notification_title,
                            body=notification_body,
                            location_id=location_id,
                            notification_type="warning",
                            action_url=f"/nutritionist/bc-reports?measurement_id={measurement_id}",
                            related_entity_type="inbody_measurement",
                            related_entity_id=measurement_id,
                            member_id=member_id
                        )
                except Exception as notif_error:
                    logger.warning(f"Failed to create notification: {str(notif_error)}")
            
            # Return appropriate response
            if member_id is None:
                return {
                    "success": True,
                    "message": f"Measurement received and stored. Member not found for UserID={user_id} or UserToken={user_token}. Staff will review and link manually.",
                    "measurement_id": measurement_id,
                    "needs_review": True,
                    "member_not_found": True,
                    "user_id": user_id,
                    "user_token": user_token
                }
            elif is_temp_data:
                return {
                    "success": True,
                    "message": "Temporary data received and stored. Requires review before it can be accessed via API.",
                    "measurement_id": measurement_id,
                    "member_id": member_id,
                    "needs_review": True,
                    "is_temp_data": True
                }
            else:
                return {
                    "success": True,
                    "message": "Measurement processed successfully",
                    "measurement_id": measurement_id,
                    "member_id": member_id
                }
            
        except Exception as e:
            logger.error(f"Error processing InBody webhook: {str(e)}", exc_info=True)
            return {
                "success": False,
                "message": f"Error processing webhook: {str(e)}",
                "error": str(e)
            }
    
    @staticmethod
    async def fetch_measurement_details(
        device: Dict[str, Any],
        user_id: Optional[str] = None,
        user_token: Optional[str] = None,
        test_datetime: Optional[str] = None
    ) -> Dict[str, Any]:
        """
        Fetch detailed measurement data from InBody API
        
        Uses GetFullInBodyDataByID (for UserID) or GetFullInBodyData (for UserToken)
        
        Args:
            device: Device configuration from database
            user_id: InBody UserID (local parameter)
            user_token: InBody UserToken/phone (global parameter)
            test_datetime: Test datetime string (format: yyyyMMddHHmmss)
            
        Returns:
            dict: Detailed measurement data from API
        """
        try:
            api_endpoint = device.get("api_endpoint", "https://apiind.lookinbody.com")
            account_name = device.get("account_name")
            api_key = device.get("api_key")
            
            if not api_key or not account_name:
                logger.warning(f"Device {device.get('device_serial')} missing API credentials")
                return {}
            
            if not test_datetime:
                logger.warning("test_datetime is required to fetch measurement details")
                return {}
            
            # Choose endpoint based on available identifier
            # UserID is local (device-specific), UserToken is global (network-wide)
            if user_id:
                # Use GetFullInBodyDataByID for UserID (local search)
                api_url = f"{api_endpoint}/InBody/GetFullInBodyDataByID"
                request_data = {
                    "UserID": user_id,
                    "Datetimes": test_datetime
                }
            elif user_token:
                # Use GetFullInBodyData for UserToken (global search)
                api_url = f"{api_endpoint}/InBody/GetFullInBodyData"
                # Clean phone number (remove non-digits)
                clean_token = ''.join(filter(str.isdigit, str(user_token)))
                request_data = {
                    "usertoken": clean_token,
                    "datetimes": test_datetime
                }
            else:
                logger.warning("Either user_id or user_token is required to fetch measurement details")
                return {}
            
            # Make API request
            async with httpx.AsyncClient(timeout=30.0) as client:
                response = await client.post(
                    api_url,
                    json=request_data,
                    headers={
                        "Account": account_name,
                        "API-KEY": api_key,
                        "Content-Type": "application/json"
                    }
                )
                
                if response.status_code == 200:
                    data = response.json()
                    logger.info(f"Successfully fetched InBody measurement details for {user_id or user_token}")
                    return data
                elif response.status_code == 400:
                    logger.warning(f"InBody API returned 400 (Bad Request): {response.text}")
                    return {}
                elif response.status_code == 401:
                    logger.warning(f"InBody API returned 401 (Unauthorized): {response.text}. Check API key and IP whitelist.")
                    return {}
                else:
                    logger.warning(f"InBody API returned {response.status_code}: {response.text}")
                    return {}
                    
        except httpx.TimeoutException:
            logger.error(f"Timeout fetching InBody measurement details for {user_id or user_token}")
            return {}
        except Exception as e:
            logger.error(f"Error fetching InBody measurement details: {str(e)}", exc_info=True)
            return {}
    
    @staticmethod
    def extract_metrics(api_data: Dict[str, Any]) -> Dict[str, Any]:
        """
        Extract common metrics from InBody API response
        Handles both abbreviated (GetInBodyData) and full field names (GetFullInBodyData)
        
        Args:
            api_data: Raw API response data from GetFullInBodyDataByID or GetFullInBodyData
            
        Returns:
            dict: Extracted metrics ready for database storage
        """
        if not api_data or not isinstance(api_data, dict):
            return {}
        
        metrics = {}
        
        # Weight - handle both "Weight" and "WT"
        weight = api_data.get("Weight") or api_data.get("WT")
        if weight:
            try:
                metrics["weight"] = float(weight)
            except (ValueError, TypeError):
                pass
        
        # BMI - handle both "BMI" and "BodyMassIndex"
        bmi = api_data.get("BMI") or api_data.get("BodyMassIndex")
        if bmi:
            try:
                metrics["bmi"] = float(bmi)
            except (ValueError, TypeError):
                pass
        
        # Body Fat Percentage - handle "PBF", "BodyFatPercentage", or calculate from BFM/Weight
        pbf = api_data.get("PBF") or api_data.get("BodyFatPercentage")
        if pbf:
            try:
                metrics["body_fat_percentage"] = float(pbf)
            except (ValueError, TypeError):
                pass
        
        # Body Fat Mass - handle "BFM" or "BodyFatMass"
        bfm = api_data.get("BFM") or api_data.get("BodyFatMass")
        if bfm:
            try:
                metrics["body_fat_mass"] = float(bfm)
            except (ValueError, TypeError):
                pass
        
        # Muscle Mass - handle "SMM", "SkeletalMuscleMass", or "MuscleMass"
        smm = api_data.get("SMM") or api_data.get("SkeletalMuscleMass") or api_data.get("MuscleMass")
        if smm:
            try:
                metrics["muscle_mass"] = float(smm)
                metrics["skeletal_muscle_mass"] = float(smm)  # Same value
            except (ValueError, TypeError):
                pass
        
        # Visceral Fat Level - handle "VFL" or "VisceralFatLevel"
        vfl = api_data.get("VFL") or api_data.get("VisceralFatLevel")
        if vfl:
            try:
                metrics["visceral_fat_level"] = int(vfl)
            except (ValueError, TypeError):
                pass
        
        # Basal Metabolic Rate - handle "BMR" or "BasalMetabolicRate"
        bmr = api_data.get("BMR") or api_data.get("BasalMetabolicRate")
        if bmr:
            try:
                metrics["basal_metabolic_rate"] = int(bmr)
            except (ValueError, TypeError):
                pass
        
        # Body Water - handle "TBW" or "TotalBodyWater" (percentage)
        tbw = api_data.get("TBW") or api_data.get("TotalBodyWater")
        if tbw:
            try:
                metrics["body_water_percentage"] = float(tbw)
            except (ValueError, TypeError):
                pass
        
        # Fat Free Mass - handle "FFM" or "FatFreeMass"
        ffm = api_data.get("FFM") or api_data.get("FatFreeMass")
        if ffm:
            try:
                metrics["lean_body_mass"] = float(ffm)  # FFM is same as Lean Body Mass
            except (ValueError, TypeError):
                pass
        
        # Protein
        protein = api_data.get("Protein")
        if protein:
            try:
                metrics["protein"] = float(protein)
            except (ValueError, TypeError):
                pass
        
        # Minerals
        minerals = api_data.get("Minerals")
        if minerals:
            try:
                metrics["minerals"] = float(minerals)
            except (ValueError, TypeError):
                pass
        
        # Segment analysis (if available)
        if "RightArmFat" in api_data:
            try:
                metrics["right_arm_fat"] = float(api_data.get("RightArmFat", 0))
            except (ValueError, TypeError):
                pass
        if "LeftArmFat" in api_data:
            try:
                metrics["left_arm_fat"] = float(api_data.get("LeftArmFat", 0))
            except (ValueError, TypeError):
                pass
        if "TrunkFat" in api_data:
            try:
                metrics["trunk_fat"] = float(api_data.get("TrunkFat", 0))
            except (ValueError, TypeError):
                pass
        if "RightLegFat" in api_data:
            try:
                metrics["right_leg_fat"] = float(api_data.get("RightLegFat", 0))
            except (ValueError, TypeError):
                pass
        if "LeftLegFat" in api_data:
            try:
                metrics["left_leg_fat"] = float(api_data.get("LeftLegFat", 0))
            except (ValueError, TypeError):
                pass
        
        return metrics
    
    @staticmethod
    async def fetch_user_info(
        device: Dict[str, Any],
        user_id: Optional[str] = None,
        user_token: Optional[str] = None
    ) -> Dict[str, Any]:
        """
        Fetch user information from InBody API
        
        Uses GetUserByID (for UserID) or GetUser (for UserToken)
        
        Args:
            device: Device configuration from database
            user_id: InBody UserID (local parameter)
            user_token: InBody UserToken/phone (global parameter)
            
        Returns:
            dict: User information from API
        """
        try:
            api_endpoint = device.get("api_endpoint", "https://apiind.lookinbody.com")
            account_name = device.get("account_name")
            api_key = device.get("api_key")
            
            if not api_key or not account_name:
                logger.warning(f"Device {device.get('device_serial')} missing API credentials")
                return {}
            
            if user_id:
                # Use GetUserByID for UserID (local search)
                api_url = f"{api_endpoint}/User/GetUserByID"
                request_data = {"UserID": user_id}
            elif user_token:
                # Use GetUser for UserToken (global search)
                api_url = f"{api_endpoint}/User/GetUser"
                clean_token = ''.join(filter(str.isdigit, str(user_token)))
                request_data = {"usertoken": clean_token}
            else:
                logger.warning("Either user_id or user_token is required to fetch user info")
                return {}
            
            async with httpx.AsyncClient(timeout=30.0) as client:
                response = await client.post(
                    api_url,
                    json=request_data,
                    headers={
                        "Account": account_name,
                        "API-KEY": api_key,
                        "Content-Type": "application/json"
                    }
                )
                
                if response.status_code == 200:
                    data = response.json()
                    logger.info(f"Successfully fetched InBody user info for {user_id or user_token}")
                    return data
                elif response.status_code == 400:
                    logger.warning(f"InBody API returned 400 (Bad Request): {response.text}")
                    return {}
                elif response.status_code == 401:
                    logger.warning(f"InBody API returned 401 (Unauthorized): {response.text}")
                    return {}
                else:
                    logger.warning(f"InBody API returned {response.status_code}: {response.text}")
                    return {}
                    
        except httpx.TimeoutException:
            logger.error(f"Timeout fetching InBody user info for {user_id or user_token}")
            return {}
        except Exception as e:
            logger.error(f"Error fetching InBody user info: {str(e)}", exc_info=True)
            return {}
        
        return metrics
