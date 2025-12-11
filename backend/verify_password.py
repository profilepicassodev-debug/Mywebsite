"""
Verify password hash for TheXL@Gym2024!Secure
"""
import bcrypt

password = "TheXL@Gym2024!Secure"
hash_from_db = "$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/X4.SbRKzKg7jQQbAS"

# Test if password matches
try:
    result = bcrypt.checkpw(password.encode('utf-8'), hash_from_db.encode('utf-8'))
    print(f"✅ Password hash is CORRECT: {result}")
    
    if not result:
        print("\n❌ Password hash doesn't match! Generating new hash...")
        new_hash = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt(12))
        print(f"New hash: {new_hash.decode('utf-8')}")
except Exception as e:
    print(f"❌ Error verifying password: {e}")
    print("\nGenerating new hash...")
    new_hash = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt(12))
    print(f"New hash: {new_hash.decode('utf-8')}")

