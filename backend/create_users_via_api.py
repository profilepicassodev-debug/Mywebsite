"""
Create test users via backend API endpoint
"""
import requests
import json

BASE_URL = "http://localhost:8080"

test_users = [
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

def create_user(user_data):
    """Create user via API"""
    try:
        response = requests.post(
            f"{BASE_URL}/users",
            json=user_data,
            headers={"Content-Type": "application/json"}
        )
        if response.status_code in [200, 201]:
            print(f"✅ Created {user_data['role']:15} | {user_data['email']}")
            return True
        else:
            print(f"❌ Failed {user_data['email']}: {response.status_code} - {response.text}")
            return False
    except Exception as e:
        print(f"❌ Error creating {user_data['email']}: {e}")
        return False

def main():
    print("Creating test users via API...\n")
    print("=" * 70)
    
    created_count = 0
    for user in test_users:
        if create_user(user):
            created_count += 1
    
    print("=" * 70)
    print(f"\n✅ Successfully created {created_count}/{len(test_users)} users\n")
    
    if created_count > 0:
        print("📝 Test Credentials:")
        print("=" * 70)
        for user in test_users:
            print(f"Role: {user['role']:15} | Email: {user['email']:30} | Password: {user['password']}")
        print("=" * 70)
        print("\n🚀 Login at: http://localhost:3000/login")
    else:
        print("\n⚠️  No users created. Make sure:")
        print("   1. Backend is running: http://localhost:8080")
        print("   2. Firestore is configured")
        print("   3. /users endpoint exists and accepts POST requests")

if __name__ == "__main__":
    main()

