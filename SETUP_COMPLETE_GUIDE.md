# 🎯 Complete Setup Guide - Multi-Location Gym App

## ✅ What's Already Done

- ✅ Multi-location architecture implemented
- ✅ Superadmin role and permissions
- ✅ Location-based data filtering
- ✅ Backend API with location support
- ✅ Admin panel with superadmin dashboard
- ✅ Location management UI

## 🚀 Next Steps to Complete Setup

### Step 1: Download Service Account Key

1. **Open Firebase Console:**
   - Go to: https://console.firebase.google.com/project/thexlgym-63422/settings/serviceaccounts/adminsdk

2. **Generate Key:**
   - Click **"Generate new private key"** button
   - A JSON file will download

3. **Save the File:**
   - Rename it to: `serviceAccountKey.json`
   - Place it in: `backend/serviceAccountKey.json`

### Step 2: Create Locations & Superadmin

```powershell
cd backend
python setup_with_firebase_cli.py
```

This will create:
- ✅ **Sangli** location
- ✅ **Kolhapur** location
- ✅ **Superadmin** user (email: `superadmin@thexlgym.com`, password: `superadmin123`)

### Step 3: Start Backend

**Terminal 1:**
```powershell
cd backend
$env:GOOGLE_APPLICATION_CREDENTIALS="serviceAccountKey.json"
uvicorn app.main:app --reload --port 8080
```

### Step 4: Start Admin Panel

**Terminal 2:**
```powershell
cd admin-panel
npm run dev
```

### Step 5: Login as Superadmin

1. Open: http://localhost:3000/login
2. Email: `superadmin@thexlgym.com`
3. Password: `superadmin123`

## 🎉 What You Can Do Now

### As Superadmin:
- ✅ View dashboard with stats from all locations
- ✅ Create and manage locations
- ✅ Assign users to specific locations
- ✅ View aggregated reports across all locations
- ✅ Switch between locations to view location-specific data

### As Location Admin:
- ✅ View dashboard for their assigned location only
- ✅ Manage members, trainers, nutritionists for their location
- ✅ View location-specific reports and statistics

## 📁 File Structure

```
backend/
  ├── serviceAccountKey.json  ← You need to add this
  ├── setup_with_firebase_cli.py  ← Run this to create data
  └── ...

admin-panel/
  └── ...

```

## 🔐 Security Notes

**IMPORTANT:** Never commit `serviceAccountKey.json` to Git!

Add to `.gitignore`:
```
serviceAccountKey.json
*.json
!package.json
!tsconfig.json
```

## 🆘 Troubleshooting

### "Service Account Key Required"
- Make sure you downloaded the key from Firebase Console
- Check the file is named `serviceAccountKey.json`
- Verify it's in the `backend/` folder

### "Can't connect to Firestore"
- Make sure `serviceAccountKey.json` is valid
- Check your internet connection
- Verify Firebase project ID is correct: `thexlgym-63422`

### "Backend won't start"
- Make sure port 8080 is not in use
- Check Python dependencies: `pip install -r requirements.txt`

## 📚 Additional Resources

- **Quick Setup:** `backend/QUICK_SETUP_PRODUCTION.md`
- **Service Account Guide:** `backend/SETUP_WITH_SERVICE_ACCOUNT.md`
- **Start Everything:** `START_EVERYTHING.md`

---

**Ready to go!** Once you download the service account key and run the setup script, everything will be ready. 🚀

