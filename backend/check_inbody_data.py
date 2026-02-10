"""
Diagnostic script to check InBody data in database
"""
import os
import sys
from dotenv import load_dotenv
from supabase import create_client, Client

# Fix Unicode encoding for Windows
if sys.platform == 'win32':
    sys.stdout.reconfigure(encoding='utf-8')

load_dotenv()

def check_inbody_data():
    """Check InBody data in database"""
    supabase_url = os.getenv("SUPABASE_URL")
    supabase_key = os.getenv("SUPABASE_SERVICE_ROLE_KEY") or os.getenv("SUPABASE_ANON_KEY")
    
    if not supabase_url or not supabase_key:
        print("ERROR: SUPABASE_URL and SUPABASE_KEY not found in environment variables")
        return
    
    supabase: Client = create_client(supabase_url, supabase_key)
    
    print("=" * 60)
    print("INBODY DATA DIAGNOSTIC")
    print("=" * 60)
    
    # Check devices
    print("\n1. Checking InBody Devices...")
    devices_result = supabase.table("inbody_devices").select("*").eq("is_active", True).execute()
    devices = devices_result.data or []
    print(f"   Found {len(devices)} active device(s)")
    for device in devices:
        print(f"   - {device.get('device_name')} (Serial: {device.get('device_serial')}, Location: {device.get('location_id')})")
    
    # Check user mappings
    print("\n2. Checking User Mappings...")
    mappings_result = supabase.table("inbody_user_mapping").select("*").eq("is_active", True).execute()
    mappings = mappings_result.data or []
    print(f"   Found {len(mappings)} active mapping(s)")
    for mapping in mappings[:5]:  # Show first 5
        print(f"   - Member: {mapping.get('member_id')}, UserID: {mapping.get('inbody_user_id')}, Token: {mapping.get('inbody_user_token')}")
    
    # Check measurements
    print("\n3. Checking Measurements...")
    measurements_result = supabase.table("inbody_measurements").select("id, measurement_date, device_id, member_id, inbody_user_id").order("measurement_date", desc=True).limit(10).execute()
    measurements = measurements_result.data or []
    print(f"   Found {len(measurements)} measurement(s) (showing latest 10)")
    for m in measurements:
        print(f"   - Date: {m.get('measurement_date')}, Device: {m.get('device_id')}, Member: {m.get('member_id')}, UserID: {m.get('inbody_user_id')}")
    
    # Get total count
    count_result = supabase.table("inbody_measurements").select("id", count="exact").execute()
    total_count = count_result.count if hasattr(count_result, 'count') else len(count_result.data or [])
    print(f"\n   Total measurements in database: {total_count}")
    
    # Check by device
    print("\n4. Measurements by Device...")
    for device in devices:
        device_measurements = supabase.table("inbody_measurements")\
            .select("id", count="exact")\
            .eq("device_id", device.get("id"))\
            .execute()
        device_count = device_measurements.count if hasattr(device_measurements, 'count') else len(device_measurements.data or [])
        print(f"   - {device.get('device_name')}: {device_count} measurement(s)")
    
    # Check raw_data
    print("\n5. Checking Raw Data (sample)...")
    if measurements:
        sample = measurements[0]
        raw_data_result = supabase.table("inbody_measurements")\
            .select("raw_data")\
            .eq("id", sample.get("id"))\
            .single()\
            .execute()
        if raw_data_result.data:
            raw_data = raw_data_result.data.get("raw_data", {})
            print(f"   Sample measurement raw_data keys: {list(raw_data.keys())[:10]}")
            if "Name" in raw_data:
                print(f"   - Name: {raw_data.get('Name')}")
            if "Weight" in raw_data:
                print(f"   - Weight: {raw_data.get('Weight')}")
    
    print("\n" + "=" * 60)
    print("DIAGNOSTIC COMPLETE")
    print("=" * 60)

if __name__ == "__main__":
    check_inbody_data()
