"""
InBody BC Machine Integration Service
Handles receiving, processing, and storing InBody measurement data
"""
from datetime import datetime
from typing import Optional, Dict, Any
import logging
from app.services.supabase_client import get_client

logger = logging.getLogger(__name__)


def get_member_from_inbody_user(inbody_user_id: str = None, inbody_user_token: str = None) -> Optional[str]:
    """
    Map InBody UserID or UserToken (phone) to member_id
    
    Args:
        inbody_user_id: Local UserID from InBody device
        inbody_user_token: Global UserToken (phone number) from InBody device
    
    Returns:
        member_id (UUID string) if found, None otherwise
    """
    supabase = get_client()
    
    query = supabase.table("inbody_user_mapping").select("member_id").eq("is_active", True)
    
    if inbody_user_id:
        query = query.eq("inbody_user_id", inbody_user_id)
    elif inbody_user_token:
        query = query.eq("inbody_user_token", inbody_user_token)
    else:
        return None
    
    result = query.execute()
    
    if result.data and len(result.data) > 0:
        return result.data[0].get("member_id")
    
    return None


def save_inbody_measurement(
    member_id: str,
    inbody_user_id: str,
    raw_data: Dict[str, Any],
    device_id: Optional[str] = None,
    measurement_date: Optional[datetime] = None
) -> str:
    """
    Save InBody measurement data to database
    
    Args:
        member_id: UUID of the member
        inbody_user_id: InBody UserID
        raw_data: Full JSON response from InBody API
        device_id: Optional device UUID
        measurement_date: Optional measurement timestamp (defaults to now)
    
    Returns:
        measurement_id (UUID string)
    """
    supabase = get_client()
    
    if not measurement_date:
        measurement_date = datetime.utcnow()
    
    # Extract common metrics from raw_data for easier querying
    extracted_data = {
        "member_id": member_id,
        "inbody_user_id": inbody_user_id,
        "device_id": device_id,
        "measurement_date": measurement_date.isoformat(),
        "raw_data": raw_data,
        "weight": raw_data.get("Weight") or raw_data.get("weight"),
        "bmi": raw_data.get("BMI") or raw_data.get("bmi"),
        "body_fat_percentage": raw_data.get("BodyFat") or raw_data.get("body_fat") or raw_data.get("PBF"),
        "muscle_mass": raw_data.get("MuscleMass") or raw_data.get("muscle_mass") or raw_data.get("SMM"),
        "visceral_fat_level": raw_data.get("VisceralFat") or raw_data.get("visceral_fat") or raw_data.get("VFL"),
        "basal_metabolic_rate": raw_data.get("BMR") or raw_data.get("bmr"),
        "body_water_percentage": raw_data.get("BodyWater") or raw_data.get("body_water") or raw_data.get("TBW"),
        "protein": raw_data.get("Protein") or raw_data.get("protein"),
        "minerals": raw_data.get("Minerals") or raw_data.get("minerals"),
        "right_arm_fat": raw_data.get("RightArmFat") or raw_data.get("right_arm_fat"),
        "left_arm_fat": raw_data.get("LeftArmFat") or raw_data.get("left_arm_fat"),
        "trunk_fat": raw_data.get("TrunkFat") or raw_data.get("trunk_fat"),
        "right_leg_fat": raw_data.get("RightLegFat") or raw_data.get("right_leg_fat"),
        "left_leg_fat": raw_data.get("LeftLegFat") or raw_data.get("left_leg_fat"),
        "skeletal_muscle_mass": raw_data.get("SkeletalMuscleMass") or raw_data.get("skeletal_muscle_mass") or raw_data.get("SMM"),
        "body_fat_mass": raw_data.get("BodyFatMass") or raw_data.get("body_fat_mass") or raw_data.get("BFM"),
        "lean_body_mass": raw_data.get("LeanBodyMass") or raw_data.get("lean_body_mass") or raw_data.get("LBM"),
    }
    
    result = supabase.table("inbody_measurements").insert(extracted_data).execute()
    
    if result.data and len(result.data) > 0:
        measurement_id = result.data[0].get("id")
        logger.info(f"InBody measurement saved: {measurement_id} for member {member_id}")
        return measurement_id
    
    raise Exception("Failed to save InBody measurement")


def get_member_inbody_measurements(member_id: str, limit: int = 50) -> list:
    """Get all InBody measurements for a member"""
    supabase = get_client()
    
    result = supabase.table("inbody_measurements").select(
        "*, inbody_devices(device_name, device_model), inbody_reports(id, file_url, file_name, generated_at)"
    ).eq("member_id", member_id).order("measurement_date", desc=True).limit(limit).execute()
    
    return result.data if result.data else []


def get_inbody_measurement_by_id(measurement_id: str) -> Optional[Dict[str, Any]]:
    """Get a specific InBody measurement by ID"""
    supabase = get_client()
    
    result = supabase.table("inbody_measurements").select(
        "*, members(first_name, last_name, email, phone), inbody_devices(device_name, device_model), inbody_reports(*)"
    ).eq("id", measurement_id).execute()
    
    if result.data and len(result.data) > 0:
        return result.data[0]
    
    return None


def create_inbody_user_mapping(
    member_id: str,
    inbody_user_id: str,
    inbody_user_token: Optional[str] = None,
    device_id: Optional[str] = None
) -> str:
    """Create mapping between InBody user and member"""
    supabase = get_client()
    
    # Check if mapping already exists to avoid duplicates
    query = supabase.table("inbody_user_mapping").select("id")
    if inbody_user_id:
        query = query.eq("inbody_user_id", inbody_user_id)
    if inbody_user_token:
        query = query.eq("inbody_user_token", inbody_user_token)
    if inbody_user_id and inbody_user_token:
        # If both are provided, check if either exists
        existing = query.eq("member_id", member_id).execute()
        if existing.data and len(existing.data) > 0:
            logger.info(f"Mapping already exists for member {member_id}, returning existing mapping")
            return existing.data[0].get("id")
    
    mapping_data = {
        "member_id": member_id,
        "inbody_user_id": inbody_user_id,
        "inbody_user_token": inbody_user_token,
        "device_id": device_id,
        "is_active": True
    }
    
    result = supabase.table("inbody_user_mapping").insert(mapping_data).execute()
    
    if result.data and len(result.data) > 0:
        return result.data[0].get("id")
    
    raise Exception("Failed to create InBody user mapping")
