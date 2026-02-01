"""
Script to register InBody device in the database
Run this script to register your InBody device with the new API key
"""
import os
import sys
from app.services.supabase_client import get_client
from app.services.supabase import create_doc

# Device configuration - UPDATE THESE VALUES
DEVICE_CONFIG = {
    "device_name": "InBody 770 - Main Location",
    "device_model": "InBody 770",
    "device_serial": "CC71700163",  # From webhook payload
    "location_id": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",  # Sangli location - UPDATE if different
    "api_endpoint": "https://apiind.lookinbody.com",
    "account_name": "thexlgym2",
    "api_key": "BJEXWrT7s6D7Uy/HFRUp29/LSnROGC3u5td49DSaJqk=",  # NEW API KEY
    "webhook_secret": "xlgym-inbody-secret-2025",
    "is_active": True
}

def register_device():
    """Register the InBody device in the database"""
    try:
        print("Registering InBody device...")
        print(f"Device Serial: {DEVICE_CONFIG['device_serial']}")
        print(f"Location ID: {DEVICE_CONFIG['location_id']}")
        
        # Check if device already exists
        supabase = get_client()
        existing = supabase.table("inbody_devices")\
            .select("*")\
            .eq("device_serial", DEVICE_CONFIG["device_serial"])\
            .execute()
        
        if existing.data and len(existing.data) > 0:
            print(f"\n⚠️  Device with serial '{DEVICE_CONFIG['device_serial']}' already exists!")
            print("Updating existing device with new API key...")
            
            device_id = existing.data[0]["id"]
            update_result = supabase.table("inbody_devices")\
                .update({
                    "api_key": DEVICE_CONFIG["api_key"],
                    "account_name": DEVICE_CONFIG["account_name"],
                    "api_endpoint": DEVICE_CONFIG["api_endpoint"],
                    "webhook_secret": DEVICE_CONFIG["webhook_secret"],
                    "is_active": DEVICE_CONFIG["is_active"],
                    "updated_at": "now()"
                })\
                .eq("id", device_id)\
                .execute()
            
            print(f"✅ Device updated successfully!")
            print(f"Device ID: {device_id}")
            return device_id
        else:
            # Create new device
            device_id = create_doc("inbody_devices", DEVICE_CONFIG)
            print(f"✅ Device registered successfully!")
            print(f"Device ID: {device_id}")
            return device_id
            
    except Exception as e:
        print(f"ERROR: Error registering device: {str(e)}")
        import traceback
        traceback.print_exc()
        sys.exit(1)

if __name__ == "__main__":
    # Change to backend directory
    script_dir = os.path.dirname(os.path.abspath(__file__))
    os.chdir(script_dir)
    
    register_device()
    print("\n✅ Done! Your InBody device is now registered.")
    print("You can now test the webhook again in the InBody dashboard.")
