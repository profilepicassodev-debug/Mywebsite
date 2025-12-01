"""
Script to create test users in Firestore for development
"""
import bcrypt
import sys
import os

# Add parent directory to path
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from app.services.firestore import create_doc
from datetime import datetime

def create_user(email, password, name, role, permissions=None, location_id=None):
    """Create a user in Firestore with hashed password"""
    # Hash the password
    hashed = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt())
    
    # Create user data
    user_data = {
        "email": email,
        "password": hashed.decode('utf-8'),
        "name": name,
        "role": role,
        "permissions": permissions or [],
        "isActive": True,
        "is_active": True,
        "created_at": datetime.utcnow().isoformat(),
        "updated_at": datetime.utcnow().isoformat()
    }
    
    # Add location_id if provided (None for superadmin means access to all)
    if location_id is not None:
        user_data["location_id"] = location_id
    
    # Save to Firestore
    try:
        user_id = create_doc("users", user_data)
        print(f"✅ Created {role} user: {email} (ID: {user_id})")
        return user_id
    except Exception as e:
        print(f"❌ Error creating user {email}: {e}")
        return None

def main():
    """Create test users for all roles"""
    print("Creating test users in Firestore...\n")
    
    # Set Firestore emulator for local development
    os.environ['FIRESTORE_EMULATOR_HOST'] = 'localhost:8081'
    
    test_users = [
        {
            "email": "superadmin@thexlgym.com",
            "password": "superadmin123",
            "name": "Super Admin",
            "role": "superadmin",
            "permissions": ["all"],
            "location_id": None  # Superadmin has access to all locations
        },
        {
            "email": "admin@thexlgym.com",
            "password": "admin123",
            "name": "Admin User",
            "role": "admin",
            "permissions": ["all"]
        },
        {
            "email": "frontdesk@thexlgym.com",
            "password": "frontdesk123",
            "name": "Front Desk User",
            "role": "front_desk",
            "permissions": ["enquiries", "registrations", "payments"]
        },
        {
            "email": "trainer@thexlgym.com",
            "password": "trainer123",
            "name": "Trainer User",
            "role": "trainer",
            "permissions": ["pt_sessions", "classes"]
        },
        {
            "email": "accountant@thexlgym.com",
            "password": "accountant123",
            "name": "Accountant User",
            "role": "accountant",
            "permissions": ["payments", "expenses", "reports"]
        },
        {
            "email": "nutritionist@thexlgym.com",
            "password": "nutritionist123",
            "name": "Nutritionist User",
            "role": "nutritionist",
            "permissions": ["nutrition_plans", "appointments"]
        },
        {
            "email": "cafe@thexlgym.com",
            "password": "cafe123",
            "name": "Cafe Manager",
            "role": "cafe",
            "permissions": ["menu", "orders", "stock"]
        },
        {
            "email": "ptmanager@thexlgym.com",
            "password": "ptmanager123",
            "name": "PT Manager",
            "role": "pt_manager",
            "permissions": ["pt_sessions", "massage", "targets"]
        },
        {
            "email": "member@thexlgym.com",
            "password": "member123",
            "name": "Member User",
            "role": "member",
            "permissions": ["bookings", "attendance"]
        }
    ]
    
    created_count = 0
    for user in test_users:
        # Extract location_id if present
        location_id = user.get("location_id")
        user_copy = {k: v for k, v in user.items() if k != "location_id"}
        user_id = create_user(location_id=location_id, **user_copy)
        if user_id:
            created_count += 1
    
    print(f"\n✅ Successfully created {created_count}/{len(test_users)} users")
    print("\n📝 Test Credentials:")
    print("=" * 50)
    for user in test_users:
        print(f"Role: {user['role']:15} | Email: {user['email']:30} | Password: {user['password']}")
    print("=" * 50)
    print("\n🚀 Login at: http://localhost:3000/login")

if __name__ == "__main__":
    main()

