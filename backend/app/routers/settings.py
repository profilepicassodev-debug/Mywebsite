from fastapi import APIRouter, Depends, HTTPException
from app.services.supabase_client import get_client
from app.deps import get_current_user
from datetime import datetime

router = APIRouter(prefix="/settings", tags=["settings"])


@router.get("")
async def get_settings(user=Depends(get_current_user)):
    """Get application settings"""
    supabase = get_client()
    
    # Fetch all settings from database
    result = supabase.table("system_settings").select("*").execute()
    settings_data = {}
    
    if result.data:
        for setting in result.data:
            key = setting.get("key")
            value = setting.get("value", {})
            if isinstance(value, dict):
                settings_data.update(value)
            else:
                settings_data[key] = value
    
    # Merge with defaults if settings don't exist
    defaults = {
        "gym_name": "TheXL Gym",
        "email": "info@thexlgym.com",
        "phone": "+91 1234567890",
        "address": "123 Fitness Street, City",
        "currency": "INR",
        "timezone": "Asia/Kolkata",
        "tax_rate": "",
        "working_hours_start": "06:00",
        "working_hours_end": "22:00",
        "email_enabled": True,
        "sms_enabled": False,
        "membership_reminders": True,
        "birthday_wishes": True,
        "essl_integration": True,
        "inbody_integration": True,
        "cafe_management": True,
        "nutrition_management": True
    }
    
    # Merge defaults with fetched settings
    merged_settings = {**defaults, **settings_data}
    
    # Structure response to match frontend expectations
    return {
        "gym_name": merged_settings.get("gym_name"),
        "gymName": merged_settings.get("gym_name"),
        "email": merged_settings.get("email"),
        "phone": merged_settings.get("phone"),
        "address": merged_settings.get("address"),
        "currency": merged_settings.get("currency"),
        "timezone": merged_settings.get("timezone"),
        "tax_rate": merged_settings.get("tax_rate"),
        "taxRate": merged_settings.get("tax_rate"),
        "working_hours_start": merged_settings.get("working_hours_start"),
        "workingHoursStart": merged_settings.get("working_hours_start"),
        "working_hours_end": merged_settings.get("working_hours_end"),
        "workingHoursEnd": merged_settings.get("working_hours_end"),
        "notifications": {
            "email_enabled": merged_settings.get("email_enabled", True),
            "sms_enabled": merged_settings.get("sms_enabled", False)
        },
        "emailNotifications": merged_settings.get("email_enabled", True),
        "smsNotifications": merged_settings.get("sms_enabled", False),
        "membershipReminders": merged_settings.get("membership_reminders", True),
        "membership_reminders": merged_settings.get("membership_reminders", True),
        "birthdayWishes": merged_settings.get("birthday_wishes", True),
        "birthday_wishes": merged_settings.get("birthday_wishes", True),
        "features": {
            "essl_integration": merged_settings.get("essl_integration", True),
            "inbody_integration": merged_settings.get("inbody_integration", True),
            "cafe_management": merged_settings.get("cafe_management", True),
            "nutrition_management": merged_settings.get("nutrition_management", True)
        }
    }


@router.patch("")
async def update_settings(settings: dict, user=Depends(get_current_user)):
    """Update application settings"""
    # Only allow superadmin/admin to update settings
    user_role = user.get("role") or ""
    if user_role not in ["superadmin", "super_admin", "admin"]:
        raise HTTPException(status_code=403, detail="Only administrators can update settings")
    
    supabase = get_client()
    
    # Separate settings into categories
    general_settings = {}
    notification_settings = {}
    
    # Map frontend fields to database structure
    field_mapping = {
        "gymName": "gym_name",
        "gym_name": "gym_name",
        "email": "email",
        "phone": "phone",
        "address": "address",
        "currency": "currency",
        "timezone": "timezone",
        "tax_rate": "tax_rate",
        "taxRate": "tax_rate",
        "working_hours_start": "working_hours_start",
        "workingHoursStart": "working_hours_start",
        "working_hours_end": "working_hours_end",
        "workingHoursEnd": "working_hours_end",
        "emailNotifications": "email_enabled",
        "email_notifications": "email_enabled",
        "smsNotifications": "sms_enabled",
        "sms_notifications": "sms_enabled",
        "membershipReminders": "membership_reminders",
        "membership_reminders": "membership_reminders",
        "birthdayWishes": "birthday_wishes",
        "birthday_wishes": "birthday_wishes"
    }
    
    for key, value in settings.items():
        mapped_key = field_mapping.get(key, key)
        
        # Categorize settings
        if mapped_key in ["gym_name", "email", "phone", "address", "currency", "timezone", "tax_rate", "working_hours_start", "working_hours_end"]:
            general_settings[mapped_key] = value
        elif mapped_key in ["email_enabled", "sms_enabled", "membership_reminders", "birthday_wishes"]:
            notification_settings[mapped_key] = value
    
    # Update or insert general settings
    if general_settings:
        general_data = {
            "key": "general",
            "value": general_settings,
            "updated_at": datetime.utcnow().isoformat()
        }
        supabase.table("system_settings").upsert(
            general_data,
            on_conflict="key"
        ).execute()
    
    # Update or insert notification settings
    if notification_settings:
        notification_data = {
            "key": "notifications",
            "value": notification_settings,
            "updated_at": datetime.utcnow().isoformat()
        }
        supabase.table("system_settings").upsert(
            notification_data,
            on_conflict="key"
        ).execute()
    
    return {"ok": True, "message": "Settings updated successfully"}
