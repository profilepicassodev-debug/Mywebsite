# Quick Start Guide - Start Everything

## 🚀 Complete Setup Instructions

### Step 1: Start Backend Server

**Open Terminal 1:**
```bash
cd backend
uvicorn app.main:app --reload --port 8080
```

Wait until you see: `Uvicorn running on http://127.0.0.1:8080`

### Step 2: Setup Firestore (Choose One Option)

#### Option A: Firestore Emulator (Recommended for Development)

**Open Terminal 2:**
```bash
# Install Firebase CLI if not installed
npm install -g firebase-tools

# Start Firestore emulator
firebase emulators:start --only firestore
```

**Open Terminal 3:**
```bash
cd backend
$env:FIRESTORE_EMULATOR_HOST="localhost:8081"
python setup_initial_locations.py
python create_superadmin.py
```

#### Option B: Production Firestore

**Get Service Account:**
1. Go to Firebase Console → Project Settings → Service Accounts
2. Generate new private key
3. Download JSON file

**Set Environment Variable:**
```bash
$env:GOOGLE_APPLICATION_CREDENTIALS="C:\path\to\service-account.json"
```

**Run Setup:**
```bash
cd backend
python setup_initial_locations.py
python create_superadmin.py
```

### Step 3: Start Admin Panel

**Open Terminal 4:**
```bash
cd admin-panel
npm run dev
```

Wait until you see: `Ready on http://localhost:3000`

### Step 4: Login as Superadmin

1. Open browser: `http://localhost:3000/login`
2. Enter credentials:
   - **Email:** `superadmin@thexlgym.com`
   - **Password:** `superadmin123`
3. Click "Sign In"

### Step 5: Create Locations (If Not Done)

1. After login, go to `/admin/locations`
2. Click "Add Location"
3. Create:
   - **Sangli** (Main location)
   - **Kolhapur** (Second location)

### Step 6: Assign Users to Locations

1. Go to `/admin/users`
2. For each user, set their `location_id`:
   - Sangli staff → Select "Sangli" location
   - Kolhapur staff → Select "Kolhapur" location

## ✅ You're All Set!

Now you have:
- ✅ Backend running on port 8080
- ✅ Admin panel running on port 3000
- ✅ Superadmin account created
- ✅ Locations created (Sangli & Kolhapur)
- ✅ Multi-location system ready

## 🔍 Verify Everything Works

1. **Login as superadmin** → Should see Super Admin Dashboard
2. **Check locations** → Should see Sangli and Kolhapur
3. **Create a member at Sangli** → Should only appear for Sangli staff
4. **Create a member at Kolhapur** → Should only appear for Kolhapur staff
5. **Login as superadmin** → Should see both members

## 🛑 To Stop Everything

- **Backend:** Press `Ctrl+C` in Terminal 1
- **Firestore Emulator:** Press `Ctrl+C` in Terminal 2
- **Admin Panel:** Press `Ctrl+C` in Terminal 4

---

**Need Help?** Check the error messages and make sure:
- Firestore is accessible (emulator running or credentials set)
- Backend is running on port 8080
- Admin panel is running on port 3000
- No port conflicts

