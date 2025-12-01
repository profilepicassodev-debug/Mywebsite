"""
Script to set up initial locations: Sangli (main) and Kolhapur
Run this script to create the two main locations for the gym.
"""
import sys
import os

# Add parent directory to path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.services.firestore import create_doc, get_doc, list_docs
from datetime import datetime

def location_exists(name):
    """Check if location already exists"""
    locations = list_docs("locations", limit=100)
    for loc in locations:
        if loc.get("name", "").lower() == name.lower():
            return loc.get("id") or loc.get("__id__")
    return None

def create_location(name, address, city, state, country="India", phone=None, email=None):
    """Create a location in Firestore"""
    # Check if location already exists
    existing_id = location_exists(name)
    if existing_id:
        print(f"⚠️  Location '{name}' already exists (ID: {existing_id})")
        return existing_id
    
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
    print("=" * 70)
    print("Setting up initial locations: Sangli and Kolhapur")
    print("=" * 70)
    print()
    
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
    
    print()
    print("=" * 70)
    print(f"✅ Successfully set up {len(location_ids)}/{len(locations)} locations")
    print("=" * 70)
    
    if location_ids:
        print()
        print("📝 Location IDs (use these to assign users):")
        print("-" * 70)
        for name, loc_id in location_ids.items():
            print(f"   {name:15} → {loc_id}")
        print("-" * 70)
        print()
        print("💡 Next steps:")
        print("   1. Create superadmin: python create_superadmin.py")
        print("   2. Assign existing users to locations:")
        print("      - Sangli staff → Use Sangli location ID")
        print("      - Kolhapur staff → Use Kolhapur location ID")
        print("   3. Test location isolation by logging in as different users")
        print()
        print("🚀 Access Admin Panel: http://localhost:3000/login")

if __name__ == "__main__":
    main()

