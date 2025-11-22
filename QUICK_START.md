# Firebase Quick Start Guide

## 🚀 Quick Setup (5 minutes)

### 1. Login to Firebase
```bash
firebase login
```

### 2. Set Your Project ID
Edit `.firebaserc` and replace `your-firebase-project-id` with your actual Firebase project ID.

### 3. Get Firebase Config
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Go to Project Settings > General
4. Scroll to "Your apps" and click on Web app (or create one)
5. Copy the config values

### 4. Configure Environment Variables

**Admin Panel** (`admin-panel/.env.local`):
```env
NEXT_PUBLIC_FIREBASE_API_KEY=your_api_key
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=your-project.firebaseapp.com
NEXT_PUBLIC_FIREBASE_PROJECT_ID=your-project-id
NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=your-project.appspot.com
NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=your_sender_id
NEXT_PUBLIC_FIREBASE_APP_ID=your_app_id
NEXT_PUBLIC_API_URL=https://your-project.cloudfunctions.net/api
```

**Backend** (`backend/.env`):
```env
PROJECT_ID=your-project-id
ALLOW_ORIGINS=https://your-project.web.app,https://your-project.firebaseapp.com
ENVIRONMENT=production
```

### 5. Enable Firebase Services
In Firebase Console, enable:
- ✅ Authentication (Email/Password)
- ✅ Firestore Database
- ✅ Cloud Storage
- ✅ Cloud Functions
- ✅ Cloud Messaging

### 6. Deploy Everything
```bash
# Windows
.\deploy.ps1

# Linux/Mac
chmod +x deploy.sh
./deploy.sh
```

Or deploy individually:
```bash
# Deploy rules
firebase deploy --only firestore:rules,firestore:indexes,storage

# Deploy functions
firebase deploy --only functions

# Deploy frontend
cd admin-panel
npm run build:firebase
cd ..
firebase deploy --only hosting:admin-panel
```

## 📱 Flutter App Setup

1. Install FlutterFire CLI:
```bash
dart pub global activate flutterfire_cli
```

2. Configure Firebase:
```bash
flutterfire configure
```

3. Install dependencies:
```bash
flutter pub get
```

## ✅ Verification

After deployment:
- Frontend: `https://your-project.web.app`
- API: `https://your-project.cloudfunctions.net/api`
- Check logs: `firebase functions:log`

## 🆘 Need Help?

See `FIREBASE_SETUP.md` for detailed instructions.

