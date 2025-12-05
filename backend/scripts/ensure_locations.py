"""
Script to ensure Sangli and Kolhapur locations exist in the database.
Run this script to verify/insert the two required locations.
"""
import os
import sys
from pathlib import Path

# Add parent directory to path
sys.path.insert(0, str(Path(__file__).parent.parent))

from app.services.supabase_client import get_client
from app.config import settings

# Location definitions
LOCATIONS = [
    {
        "id": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
        "name": "Sangli",
        "address": "Main Street, Sangli",
        "city": "Sangli",
        "state": "Maharashtra",
        "country": "India",
        "phone": "+91-1234567890",
        "email": "sangli@thexlgym.com",
        "is_active": True
    },
    {
        "id": "b2c3d4e5-f6a7-8901-bcde-f12345678901",
        "name": "Kolhapur",
        "address": "City Center, Kolhapur",
        "city": "Kolhapur",
        "state": "Maharashtra",
        "country": "India",
        "phone": "+91-1234567891",
        "email": "kolhapur@thexlgym.com",
        "is_active": True
    }
]


def ensure_locations():
    """Ensure both locations exist in the database."""
    try:
        supabase = get_client()
        
        print("Checking locations in database...")
        
        for location_data in LOCATIONS:
            location_id = location_data["id"]
            
            # Check if location exists
            result = supabase.table("locations").select("*").eq("id", location_id).execute()
            
            if result.data and len(result.data) > 0:
                # Location exists, update it
                print(f"✓ Location '{location_data['name']}' already exists, updating...")
                supabase.table("locations").update({
                    "name": location_data["name"],
                    "address": location_data["address"],
                    "city": location_data["city"],
                    "state": location_data["state"],
                    "country": location_data["country"],
                    "phone": location_data["phone"],
                    "email": location_data["email"],
                    "is_active": location_data["is_active"],
                    "updated_at": "now()"
                }).eq("id", location_id).execute()
            else:
                # Location doesn't exist, insert it
                print(f"✗ Location '{location_data['name']}' not found, creating...")
                supabase.table("locations").insert(location_data).execute()
                print(f"✓ Created location '{location_data['name']}'")
        
        print("\n✅ All locations verified/created successfully!")
        
        # List all locations
        all_locations = supabase.table("locations").select("*").execute()
        print(f"\n📋 Total locations in database: {len(all_locations.data)}")
        for loc in all_locations.data:
            print(f"  - {loc['name']} ({loc['city']}) - ID: {loc['id']}")
        
    except Exception as e:
        print(f"❌ Error: {e}")
        sys.exit(1)


if __name__ == "__main__":
    ensure_locations()
