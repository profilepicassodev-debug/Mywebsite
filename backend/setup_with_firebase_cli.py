"""
Create locations and superadmin using Firebase Admin with service account key
Usage: python setup_with_firebase_cli.py [path/to/serviceAccountKey.json]
Or set: $env:GOOGLE_APPLICATION_CREDENTIALS="path/to/serviceAccountKey.json"
"""
import sys
import os
import json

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

# Get service account key path
service_account_path = None

# Check command line argument
if len(sys.argv) > 1:
    service_account_path = sys.argv[1]
# Check environment variable
elif os.getenv('GOOGLE_APPLICATION_CREDENTIALS'):
    service_account_path = os.getenv('GOOGLE_APPLICATION_CREDENTIALS')
# Check for common locations
else:
    possible_paths = [
        'serviceAccountKey.json',
        '../serviceAccountKey.json',
        'backend/serviceAccountKey.json',
        os.path.expanduser('~/Downloads/serviceAccountKey.json')
    ]
    for path in possible_paths:
        if os.path.exists(path):
            service_account_path = path
            break

# Initialize Firebase Admin
if not firebase_admin._apps:
    if not service_account_path or not os.path.exists(service_account_path):
        print("\n" + "=" * 70)
        print("📥 SERVICE ACCOUNT KEY REQUIRED")
        print("=" * 70)
        print("\nTo create locations and superadmin, you need a service account key.")
        print("\n📋 Steps:")
        print("1. Go to Firebase Console:")
        print("   https://console.firebase.google.com/project/thexlgym-63422/settings/serviceaccounts/adminsdk")
        print("\n2. Click 'Generate new private key' button")
        print("\n3. A JSON file will download (e.g., thexlgym-63422-firebase-adminsdk-xxxxx.json)")
        print("\n4. Rename it to: serviceAccountKey.json")
        print("\n5. Place it in: backend/serviceAccountKey.json")
        print("\n6. Run this script again:")
        print("   python setup_with_firebase_cli.py")
        print("\n" + "=" * 70)
        print("\n💡 Alternative: Specify the path directly:")
        print("   python setup_with_firebase_cli.py \"C:\\path\\to\\serviceAccountKey.json\"")
        print("=" * 70)
        sys.exit(1)
    
    try:
        # Use service account key file
        cred = credentials.Certificate(service_account_path)
        firebase_admin.initialize_app(cred)
        print(f"✅ Firebase Admin initialized with service account: {service_account_path}")
    except Exception as e:
        print(f"❌ Error initializing Firebase: {e}")
        print(f"\nMake sure the file exists and is a valid service account key JSON.")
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

