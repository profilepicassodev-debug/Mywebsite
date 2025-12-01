# 🚀 Quick Setup - Do This Now

## The Issue
Firestore needs to be connected before we can create users/locations. Here's the fastest way:

## ⚡ Fastest Setup (3 Steps)

### Step 1: Setup Firestore Connection

**Choose ONE option:**

#### Option A: Use Firestore Emulator (Easiest)
```bash
# Terminal 1: Start Firestore Emulator
firebase emulators:start --only firestore
```

#### Option B: Use Production Firestore
```bash
# Set your service account path
$env:GOOGLE_APPLICATION_CREDENTIALS="C:\path\to\your-service-account.json"
```

### Step 2: Create Locations & Superadmin

**In a NEW terminal (Terminal 2):**
```bash
cd backend

# If using emulator, set this first:
$env:FIRESTORE_EMULATOR_HOST="localhost:8081"

# Create locations
python setup_initial_locations.py

# Create superadmin
python create_superadmin.py
```

### Step 3: Start Backend & Admin Panel

**Terminal 3 (Backend):**
```bash
cd backend
uvicorn app.main:app --reload --port 8080
```

**Terminal 4 (Admin Panel):**
```bash
cd admin-panel
npm run dev
```

### Step 4: Login

1. Open: `http://localhost:3000/login`
2. Email: `superadmin@thexlgym.com`
3. Password: `superadmin123`

## ✅ Done!

You should now be logged in as superadmin and can:
- See Super Admin Dashboard
- Manage locations
- Assign users to locations

---

## 🔧 If Firestore Emulator Not Installed

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase (if needed)
firebase login

# Initialize Firebase in your project (if not done)
firebase init
```

## 📝 What Gets Created

1. **Locations:**
   - Sangli (Main location)
   - Kolhapur (Second location)

2. **Superadmin User:**
   - Email: superadmin@thexlgym.com
   - Password: superadmin123
   - Role: superadmin
   - Access: All locations

---

**Need help?** The scripts will show you exactly what's created and any errors.

