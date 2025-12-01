"""
Setup script that uses the backend API to create locations and superadmin
This works even if Firestore is not directly accessible from scripts
"""
import requests
import json
import bcrypt
import time

BASE_URL = "http://localhost:8080"

def wait_for_backend(max_retries=30):
    """Wait for backend to be ready"""
    print("Waiting for backend to start...")
    for i in range(max_retries):
        try:
            response = requests.get(f"{BASE_URL}/docs", timeout=2)
            if response.status_code == 200:
                print("✅ Backend is running!")
                return True
        except:
            pass
        time.sleep(1)
        print(f"   Attempt {i+1}/{max_retries}...")
    return False

def create_superadmin_via_api():
    """Create superadmin user"""
    print("\n📝 Creating superadmin user...")
    
    # Hash password
    password = "superadmin123"
    hashed = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt())
    
    # Note: This requires a user creation endpoint
    # For now, we'll provide instructions
    print("⚠️  Note: User creation via API requires authentication.")
    print("   You'll need to create superadmin directly in Firestore or")
    print("   use the create_superadmin.py script with proper Firestore setup.")
    print("\n   To set up Firestore:")
    print("   1. Set GOOGLE_APPLICATION_CREDENTIALS environment variable")
    print("   2. Or start Firestore emulator: firebase emulators:start")
    print("   3. Then run: python create_superadmin.py")
    
    return False

def create_location_via_api(name, address, city, state, country="India", phone=None, email=None):
    """Create location via API (requires auth)"""
    location_data = {
        "name": name,
        "address": address,
        "city": city,
        "state": state,
        "country": country,
        "phone": phone,
        "email": email,
        "is_active": True
    }
    
    try:
        # This requires superadmin token, so we'll provide manual instructions
        print(f"   Location '{name}' - requires superadmin auth")
        return None
    except Exception as e:
        print(f"   Error: {e}")
        return None

def main():
    print("=" * 70)
    print("Multi-Location Setup via API")
    print("=" * 70)
    
    # Wait for backend
    if not wait_for_backend():
        print("\n❌ Backend is not running!")
        print("\nPlease start the backend first:")
        print("  cd backend")
        print("  uvicorn app.main:app --reload --port 8080")
        return
    
    print("\n" + "=" * 70)
    print("SETUP INSTRUCTIONS")
    print("=" * 70)
    print("\nSince Firestore requires credentials, here are your options:\n")
    
    print("OPTION 1: Use Firestore Emulator (Recommended for Development)")
    print("-" * 70)
    print("1. Install Firebase CLI: npm install -g firebase-tools")
    print("2. Start emulator: firebase emulators:start --only firestore")
    print("3. In a new terminal, run:")
    print("   cd backend")
    print("   $env:FIRESTORE_EMULATOR_HOST='localhost:8081'")
    print("   python setup_initial_locations.py")
    print("   python create_superadmin.py")
    
    print("\nOPTION 2: Use Production Firestore")
    print("-" * 70)
    print("1. Get service account JSON from Firebase Console")
    print("2. Set environment variable:")
    print("   $env:GOOGLE_APPLICATION_CREDENTIALS='path/to/service-account.json'")
    print("3. Run:")
    print("   cd backend")
    print("   python setup_initial_locations.py")
    print("   python create_superadmin.py")
    
    print("\nOPTION 3: Manual Setup via Admin Panel")
    print("-" * 70)
    print("1. If you already have an admin account, login")
    print("2. Go to /admin/locations to create locations")
    print("3. Go to /admin/users to create superadmin")
    
    print("\n" + "=" * 70)
    print("After setup, login credentials:")
    print("  Email: superadmin@thexlgym.com")
    print("  Password: superadmin123")
    print("  URL: http://localhost:3000/login")
    print("=" * 70)

if __name__ == "__main__":
    main()

