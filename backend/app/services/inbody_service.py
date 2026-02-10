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
            
            # Try to fetch detailed measurement data from InBody API (REQUIRED for full result sheet)
            # This fetches the complete InBody result sheet with all metrics
            detailed_data = {}
            try:
                detailed_data = await InBodyService.fetch_measurement_details(
                    device=device,
                    user_id=user_id,
                    user_token=user_token,
                    test_datetime=test_datetime
                )
                if not detailed_data:
                    logger.warning(f"Empty detailed data returned from InBody API for UserID={user_id}, UserToken={user_token}, TestDatetime={test_datetime}")
            except Exception as api_error:
                logger.error(f"Failed to fetch detailed data from InBody API: {str(api_error)}. Measurement will be stored with webhook data only.", exc_info=True)
            
            # Store the full detailed data as raw_data (complete result sheet)
            # If detailed_data is available, use it as the primary data source
            # Otherwise, use webhook data as fallback
            if detailed_data:
                # Merge webhook metadata with detailed data
                raw_data = {
                    **detailed_data,  # Full result sheet data (Name, Weight, Height, etc.)
                    **webhook_data,   # Webhook metadata (EquipSerial, Account, etc.)
                    "webhook_received": True,
                    "webhook_data": webhook_data  # Keep original webhook for reference
                }
            else:
                # Fallback: use webhook data only (will need to fetch details later)
                raw_data = {
                    **webhook_data,
                    "detailed_data": None,
                    "needs_detail_fetch": True
                }
            
            # Extract common metrics from detailed data (if available)
            # This populates the extracted columns for easy querying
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
        Extract ALL metrics and member details from InBody API response
        Handles both abbreviated (GetInBodyData) and full field names (GetFullInBodyData)
        
        Extracts complete result sheet data including:
        - Member details: Name, ID, Height, DateofBirth, Gender, Age, MobileNumber, E-mail, DateofRegistration, Memo
        - Measurement data: TestDate/Time, Weight, LowerLimit, UpperLimit, TBW, etc.
        - All InBody metrics as per documentation
        
        Args:
            api_data: Raw API response data from GetFullInBodyDataByID or GetFullInBodyData
            
        Returns:
            dict: Extracted metrics and member details ready for database storage
        """
        if not api_data or not isinstance(api_data, dict):
            return {}
        
        metrics = {}
        
        # ============================================
        # MEMBER DETAILS (from InBody dashboard)
        # ============================================
        # Name
        if "Name" in api_data:
            metrics["inbody_name"] = str(api_data.get("Name", "")).strip()
        
        # ID (InBody UserID)
        if "ID" in api_data:
            metrics["inbody_user_id_from_api"] = str(api_data.get("ID", "")).strip()
        
        # Height
        height = api_data.get("Height") or api_data.get("Ht")
        if height:
            try:
                metrics["inbody_height"] = float(height)
            except (ValueError, TypeError):
                pass
        
        # Date of Birth
        if "DateofBirth" in api_data:
            metrics["inbody_date_of_birth"] = str(api_data.get("DateofBirth", "")).strip()
        
        # Gender
        if "Gender" in api_data:
            gender = str(api_data.get("Gender", "")).strip().upper()
            metrics["inbody_gender"] = gender if gender in ["M", "F", "MALE", "FEMALE"] else None
        
        # Age
        age = api_data.get("Age")
        if age:
            try:
                metrics["inbody_age"] = float(age)
            except (ValueError, TypeError):
                pass
        
        # Mobile Number
        if "MobileNumber" in api_data:
            metrics["inbody_mobile_number"] = str(api_data.get("MobileNumber", "")).strip()
        
        # E-mail
        if "E-mail" in api_data or "Email" in api_data:
            metrics["inbody_email"] = str(api_data.get("E-mail") or api_data.get("Email", "")).strip()
        
        # Date of Registration
        if "DateofRegistration" in api_data:
            metrics["inbody_date_of_registration"] = str(api_data.get("DateofRegistration", "")).strip()
        
        # Memo
        if "Memo" in api_data:
            metrics["inbody_memo"] = str(api_data.get("Memo", "")).strip()
        
        # Test Date/Time
        if "TestDate/Time" in api_data or "TestDateTime" in api_data:
            metrics["inbody_test_datetime"] = str(api_data.get("TestDate/Time") or api_data.get("TestDateTime", "")).strip()
        
        # ============================================
        # MEASUREMENT METRICS
        # ============================================
        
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
        
        # Weight Normal Range - Lower Limit
        lower_limit_weight = api_data.get("LowerLimit(WeightNormalRange)") or api_data.get("LowerLimitWeightNormalRange")
        if lower_limit_weight:
            try:
                metrics["weight_normal_range_lower"] = float(lower_limit_weight)
            except (ValueError, TypeError):
                pass
        
        # Weight Normal Range - Upper Limit
        upper_limit_weight = api_data.get("UpperLimit(WeightNormalRange)") or api_data.get("UpperLimitWeightNormalRange")
        if upper_limit_weight:
            try:
                metrics["weight_normal_range_upper"] = float(upper_limit_weight)
            except (ValueError, TypeError):
                pass
        
        # TBW Normal Range - Lower Limit
        lower_limit_tbw = api_data.get("LowerLimit(TBWNormalRange)") or api_data.get("LowerLimitTBWNormalRange")
        if lower_limit_tbw:
            try:
                metrics["tbw_normal_range_lower"] = float(lower_limit_tbw)
            except (ValueError, TypeError):
                pass
        
        # TBW Normal Range - Upper Limit
        upper_limit_tbw = api_data.get("UpperLimit(TBWNormalRange)") or api_data.get("UpperLimitTBWNormalRange")
        if upper_limit_tbw:
            try:
                metrics["tbw_normal_range_upper"] = float(upper_limit_tbw)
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
        
        return {}
    
    @staticmethod
    async def fetch_measurement_datetimes(
        device: Dict[str, Any],
        user_id: Optional[str] = None,
        user_token: Optional[str] = None
    ) -> List[str]:
        """
        Fetch list of measurement datetimes for a user from InBody API
        
        Uses GetDatetimesByID (for UserID) or GetDateTimes (for UserToken)
        
        Args:
            device: Device configuration from database
            user_id: InBody UserID (local parameter)
            user_token: InBody UserToken/phone (global parameter)
            
        Returns:
            list: List of datetime strings in format yyyyMMddHHmmss
        """
        try:
            api_endpoint = device.get("api_endpoint", "https://apiind.lookinbody.com")
            account_name = device.get("account_name")
            api_key = device.get("api_key")
            
            if not api_key or not account_name:
                logger.warning(f"Device {device.get('device_serial')} missing API credentials")
                return []
            
            # Choose endpoint based on available identifier
            if user_id:
                # Use GetDatetimesByID for UserID (local search)
                api_url = f"{api_endpoint}/InBody/GetDatetimesByID"
                request_data = {"UserID": user_id}
            elif user_token:
                # Use GetDateTimes for UserToken (global search)
                api_url = f"{api_endpoint}/InBody/GetDateTimes"
                clean_token = ''.join(filter(str.isdigit, str(user_token)))
                request_data = {"usertoken": clean_token}
            else:
                logger.warning("Either user_id or user_token is required to fetch measurement datetimes")
                return []
            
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
                    if isinstance(data, list):
                        logger.info(f"Successfully fetched {len(data)} measurement datetimes for {user_id or user_token}")
                        return data
                    else:
                        logger.warning(f"Unexpected response format from GetDatetimes: {data}")
                        return []
                elif response.status_code == 400:
                    logger.warning(f"InBody API returned 400 (Bad Request): {response.text}")
                    return []
                elif response.status_code == 401:
                    logger.warning(f"InBody API returned 401 (Unauthorized): {response.text}")
                    return []
                else:
                    logger.warning(f"InBody API returned {response.status_code}: {response.text}")
                    return []
                    
        except httpx.TimeoutException:
            logger.error(f"Timeout fetching measurement datetimes for {user_id or user_token}")
            return []
        except Exception as e:
            logger.error(f"Error fetching measurement datetimes: {str(e)}", exc_info=True)
            return []
    
    @staticmethod
    async def fetch_today_measurements(
        device: Dict[str, Any],
        date: Optional[str] = None
    ) -> List[Dict[str, Any]]:
        """
        Fetch all measurements for a specific date using GetTodayMeasurements
        
        Args:
            device: Device configuration from database
            date: Date in format yyyyMMdd (e.g., "20250101"). If None, uses current UTC date.
            
        Returns:
            list: List of measurement records with UserID, UserToken, and DateTimes
        """
        try:
            api_endpoint = device.get("api_endpoint", "https://apiind.lookinbody.com")
            account_name = device.get("account_name")
            api_key = device.get("api_key")
            
            if not api_key or not account_name:
                logger.warning(f"Device {device.get('device_serial')} missing API credentials")
                return []
            
            # Use current UTC date if not provided
            if not date:
                date = datetime.utcnow().strftime("%Y%m%d")
            
            api_url = f"{api_endpoint}/InBody/GetTodayMeasurements"
            request_data = {"Date": date}
            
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
                    if isinstance(data, list):
                        logger.info(f"Successfully fetched {len(data)} measurements for date {date}")
                        # Log device serials found for debugging
                        device_serials_found = set()
                        for m in data:
                            if m.get("EquipSerial"):
                                device_serials_found.add(m.get("EquipSerial"))
                        if device_serials_found:
                            logger.info(f"Device serials found in measurements: {device_serials_found}")
                        return data
                    else:
                        logger.warning(f"Unexpected response format from GetTodayMeasurements: {data}")
                        return []
                elif response.status_code == 400:
                    logger.warning(f"InBody API returned 400 (Bad Request): {response.text}")
                    return []
                elif response.status_code == 401:
                    logger.warning(f"InBody API returned 401 (Unauthorized): {response.text}")
                    return []
                else:
                    logger.warning(f"InBody API returned {response.status_code}: {response.text}")
                    return []
                    
        except httpx.TimeoutException:
            logger.error(f"Timeout fetching today measurements for date {date}")
            return []
        except Exception as e:
            logger.error(f"Error fetching today measurements: {str(e)}", exc_info=True)
            return []
    
    @staticmethod
    async def store_measurement(
        device: Dict[str, Any],
        user_id: Optional[str],
        user_token: Optional[str],
        test_datetime: str,
        member_id: Optional[str] = None,
        detailed_data: Optional[Dict[str, Any]] = None
    ) -> Optional[str]:
        """
        Store a measurement in the database
        
        Args:
            device: Device configuration
            user_id: InBody UserID
            user_token: InBody UserToken/phone
            test_datetime: Test datetime in format yyyyMMddHHmmss
            member_id: Optional member ID (will try to find if not provided)
            detailed_data: Optional detailed measurement data from API
            
        Returns:
            str: Measurement ID if successful, None otherwise
        """
        try:
            supabase = get_client()
            device_id = device.get("id")
            
            # Check if measurement already exists
            try:
                if len(test_datetime) == 14:
                    measurement_date = datetime.strptime(test_datetime, "%Y%m%d%H%M%S")
                else:
                    measurement_date = datetime.utcnow()
            except Exception:
                measurement_date = datetime.utcnow()
            
            # Check for existing measurement
            existing_query = supabase.table("inbody_measurements")\
                .select("id")\
                .eq("device_id", device_id)\
                .eq("measurement_date", measurement_date.isoformat())
            
            if user_id:
                existing_query = existing_query.eq("inbody_user_id", user_id)
            
            existing_result = existing_query.execute()
            if existing_result.data and len(existing_result.data) > 0:
                logger.info(f"Measurement already exists for {user_id or user_token} at {test_datetime}")
                return existing_result.data[0].get("id")
            
            # Find member if not provided
            if not member_id:
                if user_id:
                    mapping_result = supabase.table("inbody_user_mapping")\
                        .select("*")\
                        .eq("inbody_user_id", user_id)\
                        .eq("device_id", device_id)\
                        .eq("is_active", True)\
                        .execute()
                    
                    if mapping_result.data and len(mapping_result.data) > 0:
                        member_id = mapping_result.data[0].get("member_id")
                
                if not member_id and user_token:
                    clean_phone = ''.join(filter(str.isdigit, str(user_token)))
                    members_result = supabase.table("members")\
                        .select("id")\
                        .or_(f"phone.eq.{clean_phone},phone.eq.{user_token}")\
                        .limit(1)\
                        .execute()
                    
                    if members_result.data and len(members_result.data) > 0:
                        member_id = members_result.data[0].get("id")
            
            # Fetch detailed data if not provided
            if not detailed_data:
                detailed_data = await InBodyService.fetch_measurement_details(
                    device=device,
                    user_id=user_id,
                    user_token=user_token,
                    test_datetime=test_datetime
                )
            
            # CRITICAL: Double-check device serial from detailed data
            # This ensures we only store measurements from the correct device
            device_serial = device.get("device_serial")
            if detailed_data and detailed_data.get("EquipSerial"):
                if detailed_data.get("EquipSerial") != device_serial:
                    logger.warning(f"Skipping measurement from different device: {detailed_data.get('EquipSerial')} (expected {device_serial})")
                    return None
            
            # Extract metrics
            extracted_metrics = InBodyService.extract_metrics(detailed_data) if detailed_data else {}
            
            # Create measurement record
            measurement_data = {
                "member_id": member_id,
                "inbody_user_id": user_id,
                "device_id": device_id,
                "measurement_date": measurement_date.isoformat(),
                "raw_data": detailed_data if detailed_data else {},
                "is_temp_data": False,
                "needs_review": member_id is None,
                **extracted_metrics
            }
            
            measurement_id = create_doc("inbody_measurements", measurement_data)
            logger.info(f"Stored measurement {measurement_id} for {user_id or user_token} at {test_datetime}")
            
            return measurement_id
            
        except Exception as e:
            logger.error(f"Error storing measurement: {str(e)}", exc_info=True)
            return None
    
    @staticmethod
    async def sync_user_measurements(
        device: Dict[str, Any],
        user_id: Optional[str] = None,
        user_token: Optional[str] = None,
        member_id: Optional[str] = None,
        date_from: Optional[str] = None,
        date_to: Optional[str] = None
    ) -> Dict[str, Any]:
        """
        Sync measurements for a user from InBody API
        
        Based on InBody WebAPI documentation (https://apiind.lookinbody.com/Home/Document):
        - Uses Account and API-KEY headers for authentication
        - UserID (iD): Local parameter for specific location
        - UserToken (Phone): Global parameter for all connected locations
        
        This method fetches measurement data directly from InBody API and stores it in the database.
        It checks for new measurements that don't exist in the database yet.
        
        Args:
            device: Device configuration from database
            user_id: InBody UserID (local parameter)
            user_token: InBody UserToken/phone (global parameter)
            member_id: Member ID in our system
            date_from: Optional start date filter (format: YYYYMMDDHHmmss)
            date_to: Optional end date filter (format: YYYYMMDDHHmmss)
            
        Returns:
            dict: Sync result with count of synced measurements
        """
        try:
            supabase = get_client()
            synced_count = 0
            errors = []
            
            api_endpoint = device.get("api_endpoint", "https://apiind.lookinbody.com")
            account_name = device.get("account_name")
            api_key = device.get("api_key")
            
            if not api_key or not account_name:
                return {
                    "success": False,
                    "synced_count": 0,
                    "message": "Device missing API credentials"
                }
            
            # Get existing measurements for this user to avoid duplicates
            existing_query = supabase.table("inbody_measurements")\
                .select("measurement_date, inbody_user_id")\
                .eq("device_id", device.get("id"))
            
            if user_id:
                existing_query = existing_query.eq("inbody_user_id", user_id)
            if member_id:
                existing_query = existing_query.eq("member_id", member_id)
            
            existing_result = existing_query.execute()
            existing_datetimes = set()
            if existing_result.data:
                for m in existing_result.data:
                    if m.get("measurement_date"):
                        # Convert to InBody datetime format (YYYYMMDDHHmmss)
                        try:
                            dt = datetime.fromisoformat(str(m.get("measurement_date")).replace('Z', '+00:00'))
                            existing_datetimes.add(dt.strftime("%Y%m%d%H%M%S"))
                        except:
                            existing_datetimes.add(str(m.get("measurement_date")))
            
            # Fetch measurement datetimes from InBody API
            measurement_datetimes = await InBodyService.fetch_measurement_datetimes(
                device=device,
                user_id=user_id,
                user_token=user_token
            )
            
            if not measurement_datetimes:
                logger.warning(f"No measurement datetimes found for {user_id or user_token}")
                return {
                    "success": True,
                    "synced_count": 0,
                    "message": f"No measurements found for user {user_id or user_token}"
                }
            
            # Filter by date range if provided
            if date_from or date_to:
                filtered_datetimes = []
                for dt_str in measurement_datetimes:
                    if date_from and dt_str < date_from:
                        continue
                    if date_to and dt_str > date_to:
                        continue
                    filtered_datetimes.append(dt_str)
                measurement_datetimes = filtered_datetimes
            
            # Process each measurement datetime
            for test_datetime in measurement_datetimes:
                # Skip if already exists
                if test_datetime in existing_datetimes:
                    continue
                
                try:
                    # Fetch and store measurement
                    measurement_id = await InBodyService.store_measurement(
                        device=device,
                        user_id=user_id,
                        user_token=user_token,
                        test_datetime=test_datetime,
                        member_id=member_id
                    )
                    
                    if measurement_id:
                        synced_count += 1
                    else:
                        errors.append(f"Failed to store measurement for {test_datetime}")
                        
                except Exception as e:
                    error_msg = f"Error processing measurement {test_datetime}: {str(e)}"
                    errors.append(error_msg)
                    logger.error(error_msg)
            
            logger.info(f"Sync completed for user {user_id or user_token}: {synced_count} new measurements synced")
            
            return {
                "success": True,
                "synced_count": synced_count,
                "message": f"Synced {synced_count} new measurements for user {user_id or user_token}",
                "errors": errors if errors else None
            }
            
        except Exception as e:
            logger.error(f"Error syncing user measurements: {str(e)}", exc_info=True)
            return {
                "success": False,
                "synced_count": 0,
                "message": f"Error syncing: {str(e)}"
            }
    
    @staticmethod
    async def sync_all_measurements(
        device: Dict[str, Any],
        date: Optional[str] = None
    ) -> Dict[str, Any]:
        """
        Sync all measurements for a device using GetTodayMeasurements
        
        This is more efficient than syncing user by user as it fetches all measurements
        for a specific date in one API call.
        
        Args:
            device: Device configuration from database
            date: Date in format yyyyMMdd (e.g., "20250101"). If None, uses current UTC date.
            
        Returns:
            dict: Sync result with count of synced measurements
        """
        try:
            supabase = get_client()
            synced_count = 0
            errors = []
            
            # Fetch all measurements for the date
            measurements = await InBodyService.fetch_today_measurements(device=device, date=date)
            
            if not measurements:
                return {
                    "success": True,
                    "synced_count": 0,
                    "message": f"No measurements found for date {date or datetime.utcnow().strftime('%Y%m%d')}"
                }
            
            # Process each measurement
            device_serial = device.get("device_serial")
            current_year = datetime.utcnow().year
            min_year = current_year - 1  # Only sync data from last 2 years (filter out old test data)
            
            for measurement in measurements:
                try:
                    # Filter by device serial if available in measurement data
                    # Some InBody APIs return EquipSerial in the measurement
                    equip_serial = measurement.get("EquipSerial")
                    if equip_serial and device_serial and equip_serial != device_serial:
                        logger.debug(f"Skipping measurement from different device: {equip_serial} (expected {device_serial})")
                        continue
                    
                    user_id = measurement.get("UserID")
                    user_token = measurement.get("UserToken")
                    test_datetime = measurement.get("DateTimes")
                    
                    if not test_datetime:
                        continue
                    
                    # Check if measurement already exists
                    try:
                        if len(test_datetime) == 14:
                            measurement_date = datetime.strptime(test_datetime, "%Y%m%d%H%M%S")
                            # Filter out very old test data (older than 2 years)
                            if measurement_date.year < min_year:
                                logger.debug(f"Skipping old test data from {measurement_date.year}: {test_datetime}")
                                continue
                        else:
                            measurement_date = datetime.utcnow()
                    except Exception:
                        measurement_date = datetime.utcnow()
                    
                    existing_query = supabase.table("inbody_measurements")\
                        .select("id")\
                        .eq("device_id", device.get("id"))\
                        .eq("measurement_date", measurement_date.isoformat())
                    
                    if user_id:
                        existing_query = existing_query.eq("inbody_user_id", user_id)
                    
                    existing_result = existing_query.execute()
                    if existing_result.data and len(existing_result.data) > 0:
                        continue  # Already exists, skip
                    
                    # Store measurement
                    measurement_id = await InBodyService.store_measurement(
                        device=device,
                        user_id=user_id,
                        user_token=user_token,
                        test_datetime=test_datetime
                    )
                    
                    if measurement_id:
                        synced_count += 1
                    else:
                        errors.append(f"Failed to store measurement for {user_id or user_token} at {test_datetime}")
                        
                except Exception as e:
                    error_msg = f"Error processing measurement: {str(e)}"
                    errors.append(error_msg)
                    logger.error(error_msg)
            
            logger.info(f"Sync completed for device {device.get('device_serial')}: {synced_count} new measurements synced")
            
            return {
                "success": True,
                "synced_count": synced_count,
                "message": f"Synced {synced_count} new measurements for date {date or datetime.utcnow().strftime('%Y%m%d')}",
                "errors": errors if errors else None
            }
            
        except Exception as e:
            logger.error(f"Error syncing all measurements: {str(e)}", exc_info=True)
            return {
                "success": False,
                "synced_count": 0,
                "message": f"Error syncing: {str(e)}"
            }
