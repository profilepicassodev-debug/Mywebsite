"""
Script to create a superadmin user in Firestore
Run this script to create your first superadmin account.
"""
import bcrypt
import sys
import os

# Add parent directory to path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.services.firestore import create_doc
from datetime import datetime

def create_superadmin(email, password, name="Super Admin"):
    """Create a superadmin user in Firestore"""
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
        # location_id is None for superadmin (means access to all locations)
        "location_id": None
    }
    
    # Save to Firestore
    try:
        user_id = create_doc("users", user_data)
        print(f"✅ Created superadmin user: {email} (ID: {user_id})")
        print(f"\n📝 Login Credentials:")
        print(f"   Email: {email}")
        print(f"   Password: {password}")
        print(f"\n🚀 Login at: http://localhost:3000/login (Admin Panel)")
        print(f"   or use the backend API: POST /auth/login")
        return user_id
    except Exception as e:
        print(f"❌ Error creating superadmin user {email}: {e}")
        return None

if __name__ == "__main__":
    import argparse
    
    parser = argparse.ArgumentParser(description="Create a superadmin user")
    parser.add_argument("--email", default="superadmin@thexlgym.com", help="Superadmin email")
    parser.add_argument("--password", default="superadmin123", help="Superadmin password")
    parser.add_argument("--name", default="Super Admin", help="Superadmin name")
    
    args = parser.parse_args()
    
    print("Creating superadmin user in Firestore...\n")
    
    # Set Firestore emulator for local development (comment out for production)
    # os.environ['FIRESTORE_EMULATOR_HOST'] = 'localhost:8081'
    
    create_superadmin(args.email, args.password, args.name)

