"""
Create locations and superadmin in PRODUCTION Firestore using Firebase Admin SDK
This uses Application Default Credentials from Firebase CLI
"""
import sys
import os

# Add parent directory to path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from datetime import datetime
import bcrypt
import firebase_admin
from firebase_admin import credentials, firestore

# Initialize Firebase Admin (uses Application Default Credentials)
if not firebase_admin._apps:
    try:
        # Try to use Application Default Credentials (from Firebase CLI)
        cred = credentials.ApplicationDefault()
        firebase_admin.initialize_app(cred, {
            'projectId': 'thexlgym-63422'
        })
        print("✅ Firebase Admin initialized with Application Default Credentials")
    except Exception as e:
        print(f"❌ Error initializing Firebase: {e}")
        print("\nMake sure you're logged in with Firebase CLI:")
        print("  firebase login")
        sys.exit(1)

db = firestore.client()

def location_exists(name):
    """Check if location already exists"""
    try:
        locations_ref = db.collection('locations')
        query = locations_ref.where('name', '==', name).limit(1)
        docs = list(query.stream())
        if docs:
            return docs[0].id
    except Exception as e:
        print(f"Error checking locations: {e}")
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
        doc_ref = db.collection('locations').document()
        doc_ref.set(location_data)
        location_id = doc_ref.id
        print(f"✅ Created location: {name} (ID: {location_id})")
        return location_id
    except Exception as e:
        print(f"❌ Error creating location {name}: {e}")
        return None

def create_superadmin(email, password, name="Super Admin"):
    """Create a superadmin user in Firestore"""
    # Check if user already exists
    try:
        users_ref = db.collection('users')
        query = users_ref.where('email', '==', email).limit(1)
        docs = list(query.stream())
        if docs:
            print(f"⚠️  User '{email}' already exists (ID: {docs[0].id})")
            return docs[0].id
    except Exception as e:
        print(f"Error checking users: {e}")
    
    # Hash the password
    hashed = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt())
    
    # Create user data
    user_data = {
        "email": email,
        "password": hashed.decode('utf-8'),
        "name": name,
        "role": "superadmin",
        "permissions": [
            "view_all_locations",
            "manage_all_locations",
            "view_all_members",
            "edit_all_members",
            "delete_members",
            "view_all_trainers",
            "edit_trainers",
            "view_all_nutritionists",
            "edit_nutritionists",
            "view_all_diet_plans",
            "edit_all_diet_plans",
            "delete_diet_plans",
            "view_all_workouts",
            "edit_all_workouts",
            "view_all_statistics",
            "manage_attendance",
            "manage_bookings",
            "view_reports",
            "manage_settings",
            "manage_users",
        ],
        "isActive": True,
        "is_active": True,
        "created_at": datetime.utcnow().isoformat(),
        "updated_at": datetime.utcnow().isoformat(),
        "location_id": None  # Superadmin has access to all locations
    }
    
    try:
        doc_ref = db.collection('users').document()
        doc_ref.set(user_data)
        user_id = doc_ref.id
        print(f"✅ Created superadmin user: {email} (ID: {user_id})")
        return user_id
    except Exception as e:
        print(f"❌ Error creating superadmin user {email}: {e}")
        return None

def main():
    """Create Sangli, Kolhapur locations and superadmin"""
    print("=" * 70)
    print("Creating Locations and Superadmin in PRODUCTION Firestore")
    print("Project: thexlgym-63422")
    print("=" * 70)
    print()
    
    # Create locations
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
    
    print("Creating locations...")
    location_ids = {}
    for location in locations:
        location_id = create_location(**location)
        if location_id:
            location_ids[location["name"]] = location_id
    
    print()
    print("Creating superadmin...")
    superadmin_id = create_superadmin(
        "superadmin@thexlgym.com",
        "superadmin123",
        "Super Admin"
    )
    
    print()
    print("=" * 70)
    print("✅ Setup Complete!")
    print("=" * 70)
    
    if location_ids:
        print()
        print("📝 Location IDs:")
        for name, loc_id in location_ids.items():
            print(f"   {name:15} → {loc_id}")
    
    if superadmin_id:
        print()
        print("📝 Superadmin Created:")
        print("   Email: superadmin@thexlgym.com")
        print("   Password: superadmin123")
        print(f"   ID: {superadmin_id}")
    
    print()
    print("🚀 You can now login at your admin panel!")

if __name__ == "__main__":
    main()

