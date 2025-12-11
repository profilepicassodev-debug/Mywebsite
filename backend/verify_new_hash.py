import bcrypt

password = "TheXL@Gym2024!Secure"
new_hash = "$2b$12$ZXNgvBz5hFNa8GAj/dxreeIiKGaBw2uYwtRU/c7J3H2I/z5vaygCu"

result = bcrypt.checkpw(password.encode('utf-8'), new_hash.encode('utf-8'))
print(f"✅ New hash is CORRECT: {result}")

