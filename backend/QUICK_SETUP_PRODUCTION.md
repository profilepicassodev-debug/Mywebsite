# 🚀 Quick Setup - Production Firestore

## Step 1: Download Service Account Key

1. **Go to Firebase Console:**
   - Open: https://console.firebase.google.com/project/thexlgym-63422/settings/serviceaccounts/adminsdk

2. **Click "Generate new private key"**
   - A JSON file will download

3. **Save the file:**
   - Rename it to: `serviceAccountKey.json`
   - Place it in: `backend/serviceAccountKey.json`

## Step 2: Run Setup

```powershell
cd backend
python setup_with_firebase_cli.py
```

The script will automatically find `serviceAccountKey.json` in the backend folder.

## ✅ What Gets Created

- ✅ **Sangli** location
- ✅ **Kolhapur** location  
- ✅ **Superadmin** user:
  - Email: `superadmin@thexlgym.com`
  - Password: `superadmin123`

## Step 3: Start Services

**Terminal 1 (Backend):**
```powershell
cd backend
$env:GOOGLE_APPLICATION_CREDENTIALS="serviceAccountKey.json"
uvicorn app.main:app --reload --port 8080
```

**Terminal 2 (Admin Panel):**
```powershell
cd admin-panel
npm run dev
```

## Step 4: Login

1. Open: http://localhost:3000/login
2. Email: `superadmin@thexlgym.com`
3. Password: `superadmin123`

---

**That's it!** You're now set up with production Firestore.

