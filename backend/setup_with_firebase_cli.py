"""
Create locations and superadmin using Firebase Admin with explicit project
This works when Firebase CLI is authenticated
"""
import sys
import os

# Add parent directory to path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from datetime import datetime
import bcrypt

try:
    import firebase_admin
    from firebase_admin import credentials, firestore
except ImportError:
    print("❌ firebase-admin not installed. Run: pip install firebase-admin")
    sys.exit(1)

# Initialize Firebase Admin with explicit project
if not firebase_admin._apps:
    try:
        # Use Application Default Credentials
        cred = credentials.ApplicationDefault()
        firebase_admin.initialize_app(cred, {
            'projectId': 'thexlgym-63422'
        })
        print("✅ Firebase Admin initialized")
    except Exception as e:
        print(f"❌ Error: {e}")
        print("\nTo fix this:")
        print("1. Install gcloud SDK: https://cloud.google.com/sdk/docs/install")
        print("2. Run: gcloud auth application-default login")
        print("OR")
        print("1. Get service account key from Firebase Console")
        print("2. Set: $env:GOOGLE_APPLICATION_CREDENTIALS='path/to/key.json'")
        sys.exit(1)

db = firestore.client()

def location_exists(name):
    """Check if location already exists"""
    try:
        query = db.collection('locations').where('name', '==', name).limit(1)
        docs = list(query.stream())
        return docs[0].id if docs else None
    except:
        return None

def create_location(name, address, city, state, country="India", phone=None, email=None):
    """Create a location"""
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
        print(f"✅ Created location: {name} (ID: {doc_ref.id})")
        return doc_ref.id
    except Exception as e:
        print(f"❌ Error: {e}")
        return None

def create_superadmin(email, password, name="Super Admin"):
    """Create superadmin"""
    try:
        query = db.collection('users').where('email', '==', email).limit(1)
        docs = list(query.stream())
        if docs:
            print(f"⚠️  User '{email}' already exists (ID: {docs[0].id})")
            return docs[0].id
    except:
        pass
    
    hashed = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt())
    
    user_data = {
        "email": email,
        "password": hashed.decode('utf-8'),
        "name": name,
        "role": "superadmin",
        "permissions": [
            "view_all_locations", "manage_all_locations",
            "view_all_members", "edit_all_members", "delete_members",
            "view_all_trainers", "edit_trainers",
            "view_all_nutritionists", "edit_nutritionists",
            "view_all_diet_plans", "edit_all_diet_plans", "delete_diet_plans",
            "view_all_workouts", "edit_all_workouts",
            "view_all_statistics", "manage_attendance", "manage_bookings",
            "view_reports", "manage_settings", "manage_users",
        ],
        "isActive": True,
        "is_active": True,
        "created_at": datetime.utcnow().isoformat(),
        "updated_at": datetime.utcnow().isoformat(),
        "location_id": None
    }
    
    try:
        doc_ref = db.collection('users').document()
        doc_ref.set(user_data)
        print(f"✅ Created superadmin: {email} (ID: {doc_ref.id})")
        return doc_ref.id
    except Exception as e:
        print(f"❌ Error: {e}")
        return None

def main():
    print("=" * 70)
    print("Creating Locations and Superadmin in PRODUCTION")
    print("Project: thexlgym-63422")
    print("=" * 70)
    print()
    
    locations = [
        {"name": "Sangli", "address": "Main Street, Sangli", "city": "Sangli", 
         "state": "Maharashtra", "country": "India", 
         "phone": "+91-1234567890", "email": "sangli@thexlgym.com"},
        {"name": "Kolhapur", "address": "City Center, Kolhapur", "city": "Kolhapur",
         "state": "Maharashtra", "country": "India",
         "phone": "+91-1234567891", "email": "kolhapur@thexlgym.com"}
    ]
    
    print("Creating locations...")
    location_ids = {}
    for loc in locations:
        loc_id = create_location(**loc)
        if loc_id:
            location_ids[loc["name"]] = loc_id
    
    print("\nCreating superadmin...")
    superadmin_id = create_superadmin("superadmin@thexlgym.com", "superadmin123")
    
    print("\n" + "=" * 70)
    print("✅ Complete!")
    print("=" * 70)
    if location_ids:
        print("\nLocations:")
        for name, id in location_ids.items():
            print(f"  {name}: {id}")
    if superadmin_id:
        print(f"\nSuperadmin: superadmin@thexlgym.com (ID: {superadmin_id})")
    print("\nLogin: http://localhost:3000/login")
    print("  Email: superadmin@thexlgym.com")
    print("  Password: superadmin123")

if __name__ == "__main__":
    main()

