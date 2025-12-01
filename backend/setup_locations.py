"""
Script to set up initial locations: Sangli (main) and Kolhapur
Run this script to create the two main locations for the gym.
"""
import sys
import os

# Add parent directory to path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.services.firestore import create_doc
from datetime import datetime

def create_location(name, address, city, state, country="India", phone=None, email=None):
    """Create a location in Firestore"""
    location_data = {
        "name": name,
        "address": address,
        "city": city,
        "state": state,
        "country": country,
        "phone": phone,
        "email": email,
        "is_active": True,
        "created_at": datetime.utcnow().isoformat(),
        "updated_at": datetime.utcnow().isoformat()
    }
    
    try:
        location_id = create_doc("locations", location_data)
        print(f"✅ Created location: {name} (ID: {location_id})")
        return location_id
    except Exception as e:
        print(f"❌ Error creating location {name}: {e}")
        return None

def main():
    """Create Sangli and Kolhapur locations"""
    print("Setting up initial locations...\n")
    print("=" * 70)
    
    # Set Firestore emulator for local development (comment out for production)
    # os.environ['FIRESTORE_EMULATOR_HOST'] = 'localhost:8081'
    
    locations = [
        {
            "name": "Sangli",
            "address": "Main Street, Sangli",
            "city": "Sangli",
            "state": "Maharashtra",
            "country": "India",
            "phone": "+91-1234567890",
            "email": "sangli@thexlgym.com"
        },
        {
            "name": "Kolhapur",
            "address": "City Center, Kolhapur",
            "city": "Kolhapur",
            "state": "Maharashtra",
            "country": "India",
            "phone": "+91-1234567891",
            "email": "kolhapur@thexlgym.com"
        }
    ]
    
    location_ids = {}
    for location in locations:
        location_id = create_location(**location)
        if location_id:
            location_ids[location["name"]] = location_id
    
    print("=" * 70)
    print(f"\n✅ Successfully created {len(location_ids)}/{len(locations)} locations\n")
    
    if location_ids:
        print("📝 Location IDs (use these to assign users):")
        print("=" * 70)
        for name, loc_id in location_ids.items():
            print(f"   {name:15} → {loc_id}")
        print("=" * 70)
        print("\n💡 Next steps:")
        print("   1. Create superadmin: python create_superadmin.py")
        print("   2. Assign users to locations via Admin Panel")
        print("   3. Test location isolation")

if __name__ == "__main__":
    main()

