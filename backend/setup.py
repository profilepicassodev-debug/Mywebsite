"""
TheXL Gym - Initial Setup Script

This script sets up:
1. Gym locations (Sangli, Kolhapur)
2. Superadmin user
3. Optional: Sample test users

Usage:
  python setup.py                    # Full setup
  python setup.py --locations-only   # Only create locations
  python setup.py --admin-only       # Only create superadmin

Requires SUPABASE_URL and SUPABASE_ANON_KEY environment variables.
"""
import sys
import os
import argparse
from datetime import datetime
import bcrypt

# Add parent directory to path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from app.services.supabase import create_doc, list_docs


def location_exists(name):
    """Check if location already exists"""
    try:
        locations = list_docs("locations", limit=100)
        for loc in locations:
            if loc.get("name", "").lower() == name.lower():
                return loc.get("id")
    except Exception as e:
        print(f"  Warning: Could not check existing locations: {e}")
    return None


def user_exists(email):
    """Check if user already exists"""
    try:
        users = list_docs("users", limit=1, where=[("email", "==", email)])
        if users:
            return users[0].get("id")
    except Exception as e:
        print(f"  Warning: Could not check existing users: {e}")
    return None


def create_location(name, address, city, state="Maharashtra", country="India", phone=None, email=None):
    """Create a gym location"""
    existing_id = location_exists(name)
    if existing_id:
        print(f"  ⚠️  Location '{name}' already exists (ID: {existing_id})")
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
    }
    
    try:
        location_id = create_doc("locations", location_data)
        print(f"  ✅ Created location: {name} (ID: {location_id})")
        return location_id
    except Exception as e:
        print(f"  ❌ Error creating location {name}: {e}")
        return None


def create_user(email, password, name, role, permissions=None, location_id=None):
    """Create a user with hashed password"""
    existing_id = user_exists(email)
    if existing_id:
        print(f"  ⚠️  User '{email}' already exists (ID: {existing_id})")
        return existing_id
    
    hashed = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt())
    
    user_data = {
        "email": email,
        "password": hashed.decode('utf-8'),
        "name": name,
        "role": role,
        "permissions": permissions or [],
        "is_active": True,
        "location_id": location_id,
        "created_at": datetime.utcnow().isoformat(),
    }
    
    try:
        user_id = create_doc("users", user_data)
        print(f"  ✅ Created {role}: {email}")
        return user_id
    except Exception as e:
        print(f"  ❌ Error creating user {email}: {e}")
        return None


def setup_locations():
    """Create default gym locations"""
    print("\n📍 Setting up locations...")
    print("-" * 50)
    
    locations = [
        {
            "name": "Sangli",
            "address": "Main Street, Sangli",
            "city": "Sangli",
            "phone": "+91-1234567890",
            "email": "sangli@thexlgym.com"
        },
        {
            "name": "Kolhapur",
            "address": "City Center, Kolhapur",
            "city": "Kolhapur",
            "phone": "+91-1234567891",
            "email": "kolhapur@thexlgym.com"
        }
    ]
    
    location_ids = {}
    for loc in locations:
        loc_id = create_location(**loc)
        if loc_id:
            location_ids[loc["name"]] = loc_id
    
    return location_ids


def setup_superadmin():
    """Create superadmin user"""
    print("\n👤 Setting up superadmin...")
    print("-" * 50)
    
    return create_user(
        email="superadmin@thexlgym.com",
        password="superadmin123",
        name="Super Admin",
        role="superadmin",
        permissions=["all"],
        location_id=None  # Access to all locations
    )


def setup_test_users(location_ids):
    """Create test users for each role"""
    print("\n👥 Setting up test users...")
    print("-" * 50)
    
    # Get first location ID for test users
    default_location = list(location_ids.values())[0] if location_ids else None
    
    test_users = [
        ("admin@thexlgym.com", "admin123", "Admin User", "admin", ["all"]),
        ("frontdesk@thexlgym.com", "frontdesk123", "Front Desk", "front_desk", ["enquiries", "registrations"]),
        ("trainer@thexlgym.com", "trainer123", "Trainer", "trainer", ["pt_sessions", "classes"]),
        ("accountant@thexlgym.com", "accountant123", "Accountant", "accountant", ["payments", "expenses"]),
        ("nutritionist@thexlgym.com", "nutritionist123", "Nutritionist", "nutritionist", ["nutrition_plans"]),
        ("cafe@thexlgym.com", "cafe123", "Cafe Manager", "cafe", ["menu", "orders"]),
    ]
    
    for email, password, name, role, permissions in test_users:
        create_user(email, password, name, role, permissions, default_location)


def main():
    parser = argparse.ArgumentParser(description="TheXL Gym - Initial Setup")
    parser.add_argument("--locations-only", action="store_true", help="Only create locations")
    parser.add_argument("--admin-only", action="store_true", help="Only create superadmin")
    parser.add_argument("--with-test-users", action="store_true", help="Also create test users")
    args = parser.parse_args()

    print("=" * 60)
    print("  TheXL Gym - Initial Setup")
    print("=" * 60)
    
    location_ids = {}
    
    if args.locations_only:
        location_ids = setup_locations()
    elif args.admin_only:
        setup_superadmin()
    else:
        location_ids = setup_locations()
        setup_superadmin()
        
        if args.with_test_users:
            setup_test_users(location_ids)
    
    print("\n" + "=" * 60)
    print("  ✅ Setup Complete!")
    print("=" * 60)
    
    if location_ids:
        print("\n📍 Location IDs:")
        for name, loc_id in location_ids.items():
            print(f"   {name}: {loc_id}")
    
    print("\n📝 Default Credentials:")
    print("   Superadmin: superadmin@thexlgym.com / superadmin123")
    
    print("\n🚀 Next Steps:")
    print("   1. Deploy backend: npx vercel (in backend folder)")
    print("   2. Deploy admin panel: npx vercel (in admin-panel folder)")
    print("   3. Login at your deployed admin panel URL")
    print()


if __name__ == "__main__":
    main()
