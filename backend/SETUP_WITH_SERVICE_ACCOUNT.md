# Setup Locations and Superadmin with Service Account Key

## 📥 Step 1: Download Service Account Key

1. Go to Firebase Console:
   ```
   https://console.firebase.google.com/project/thexlgym-63422/settings/serviceaccounts/adminsdk
   ```

2. Click **"Generate new private key"** button

3. A JSON file will download (e.g., `thexlgym-63422-firebase-adminsdk-xxxxx.json`)

4. **Rename it to:** `serviceAccountKey.json`

5. **Move it to:** `backend/serviceAccountKey.json`

## 🚀 Step 2: Run Setup Script

**Option A: Place file in backend folder**
```powershell
cd backend
python setup_with_firebase_cli.py
```

**Option B: Specify path**
```powershell
cd backend
python setup_with_firebase_cli.py "C:\path\to\serviceAccountKey.json"
```

**Option C: Use environment variable**
```powershell
$env:GOOGLE_APPLICATION_CREDENTIALS="C:\path\to\serviceAccountKey.json"
cd backend
python setup_with_firebase_cli.py
```

## ✅ What Gets Created

- ✅ **Sangli** location
- ✅ **Kolhapur** location
- ✅ **Superadmin** user:
  - Email: `superadmin@thexlgym.com`
  - Password: `superadmin123`

## 🔐 Login

1. Start backend: `uvicorn app.main:app --reload --port 8080`
2. Start admin panel: `cd admin-panel && npm run dev`
3. Go to: `http://localhost:3000/login`
4. Login with superadmin credentials

## ⚠️ Security Note

**NEVER commit `serviceAccountKey.json` to Git!**

Add to `.gitignore`:
```
serviceAccountKey.json
*.json
!package.json
!tsconfig.json
```

---

**Need help?** The script will show clear error messages if something goes wrong.

