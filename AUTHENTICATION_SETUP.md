# JWT Authentication with MPIN & Biometric Setup

## Overview
The entire ecosystem now uses **JWT (JSON Web Tokens)** for authentication, which is **completely free**. We've also added:
- **MPIN (Mobile PIN)**: 4-6 digit PIN for quick login after initial authentication
- **Biometric Authentication**: Fingerprint/Face ID (free, uses device's native biometrics)

## Cost Analysis
✅ **JWT**: 100% Free - No service costs  
✅ **MPIN**: 100% Free - Stored in your database  
✅ **Biometric**: 100% Free - Uses device's native authentication (Touch ID, Face ID, Android Fingerprint)

## Architecture

### Backend (FastAPI)
- **JWT Tokens**: Access token (15 min) + Refresh token (7 days)
- **MPIN**: Hashed with bcrypt, stored in Firestore
- **Authentication**: `/auth/login`, `/auth/refresh`, `/auth/mpin/*`

### Frontend (Next.js)
- Uses NextAuth.js with JWT strategy
- Tokens stored in HTTP-only cookies
- Compatible with backend JWT tokens

### Mobile (Flutter)
- JWT tokens stored securely
- MPIN setup after first login
- Biometric authentication using `local_auth` package

## Setup Instructions

### 1. Backend Setup

```bash
cd backend
pip install -r requirements.txt
```

Set environment variables:
```bash
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
JWT_REFRESH_SECRET=your-super-secret-refresh-key-change-this-in-production
```

### 2. User Database Structure

Users should be stored in Firestore `users` collection with:
```json
{
  "id": "user-id",
  "email": "user@example.com",
  "password": "$2b$10$...", // bcrypt hash
  "name": "User Name",
  "role": "admin|member|trainer|...",
  "permissions": ["permission1", "permission2"],
  "mpin_hash": "$2b$10$...", // Optional, set after MPIN setup
  "mpin_setup_at": "2024-01-01T00:00:00Z" // Optional
}
```

### 3. API Endpoints

#### Authentication
- `POST /auth/login` - Login with email/password
- `POST /auth/refresh` - Refresh access token
- `POST /auth/mpin/setup` - Setup MPIN (requires auth)
- `POST /auth/mpin/verify` - Verify MPIN and get tokens
- `POST /auth/mpin/change` - Change MPIN
- `GET /auth/mpin/status` - Check if MPIN is set up

### 4. Mobile App Flow

1. **First Login**: User logs in with email/password
2. **MPIN Setup**: App prompts to set up MPIN (4-6 digits)
3. **Biometric Setup**: Optional, enable fingerprint/face ID
4. **Quick Login**: 
   - Option 1: Enter MPIN
   - Option 2: Use biometric (if enabled)
   - Option 3: Full email/password login

### 5. Frontend Integration

The frontend already uses NextAuth.js with JWT. Ensure:
- `JWT_SECRET` matches backend `JWT_SECRET`
- Token expiration times match (15 min access, 7 days refresh)

## Security Features

1. **Password Hashing**: bcrypt with salt
2. **MPIN Hashing**: bcrypt with salt
3. **Token Expiration**: Short-lived access tokens
4. **Refresh Tokens**: Long-lived, stored securely
5. **Biometric**: Device-native, never stored

## Migration from Firebase Auth

If you have existing Firebase Auth users:
1. Export user data from Firebase
2. Hash passwords with bcrypt
3. Import into Firestore `users` collection
4. Update frontend/mobile to use new endpoints

## Testing

### Test Login
```bash
curl -X POST http://localhost:8080/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email": "admin@thexlgym.com", "password": "password"}'
```

### Test MPIN Setup
```bash
curl -X POST http://localhost:8080/auth/mpin/setup \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{"mpin": "1234"}'
```

### Test MPIN Verify
```bash
curl -X POST http://localhost:8080/auth/mpin/verify \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{"mpin": "1234"}'
```

## Notes

- **Firestore**: Still used for database (free tier: 50K reads/day, 20K writes/day)
- **Firebase Admin**: Still needed for Firestore access, but not for authentication
- **JWT Secrets**: Must match between frontend and backend
- **MPIN**: Can be changed anytime by user
- **Biometric**: Works on iOS (Touch ID/Face ID) and Android (Fingerprint)

