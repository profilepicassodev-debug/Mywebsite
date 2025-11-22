# Firebase Setup Guide for TheXL Gym

This guide will help you set up Firebase for TheXL Gym application with all services configured.

## Prerequisites

1. Firebase Blaze Plan (Pay-as-you-go) - Already upgraded ✅
2. Node.js 18+ installed
3. Python 3.11+ installed
4. Firebase CLI installed (already done ✅)

## Step 1: Login to Firebase

```bash
firebase login
```

This will open a browser window for you to authenticate with your Google account.

## Step 2: Initialize Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or select your existing project
3. Enable the following services:
   - **Authentication** (Email/Password, Google, Phone)
   - **Firestore Database**
   - **Cloud Storage**
   - **Cloud Messaging (FCM)**
   - **Cloud Functions**
   - **Remote Config**
   - **Analytics**

## Step 3: Update Project Configuration

1. Update `.firebaserc` with your Firebase project ID:
   ```json
   {
     "projects": {
       "default": "your-actual-firebase-project-id"
     }
   }
   ```

2. Get your Firebase config from Firebase Console:
   - Go to Project Settings > General
   - Scroll down to "Your apps" section
   - Click on Web app or create one
   - Copy the config values

3. Create `.env` files:

### For Admin Panel (`admin-panel/.env.local`):
```env
NEXT_PUBLIC_API_URL=https://your-project.cloudfunctions.net/api
NEXT_PUBLIC_FIREBASE_API_KEY=your_api_key
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=your-project.firebaseapp.com
NEXT_PUBLIC_FIREBASE_PROJECT_ID=your-project-id
NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=your-project.appspot.com
NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=your_sender_id
NEXT_PUBLIC_FIREBASE_APP_ID=your_app_id
```

### For Backend (`backend/.env`):
```env
PROJECT_ID=your-project-id
GOOGLE_APPLICATION_CREDENTIALS=path/to/service-account-key.json
ALLOW_ORIGINS=https://your-project.web.app,https://your-project.firebaseapp.com
ENVIRONMENT=production
```

## Step 4: Set Up Service Account

1. Go to Firebase Console > Project Settings > Service Accounts
2. Click "Generate New Private Key"
3. Save the JSON file securely
4. Update `GOOGLE_APPLICATION_CREDENTIALS` in backend `.env`

## Step 5: Deploy Firestore Rules and Indexes

```bash
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes
```

## Step 6: Deploy Storage Rules

```bash
firebase deploy --only storage
```

## Step 7: Set Up Cloud Functions

1. Install Python dependencies:
   ```bash
   cd functions
   pip install -r requirements.txt
   ```

2. Deploy functions:
   ```bash
   firebase deploy --only functions
   ```

## Step 8: Deploy Frontend (Admin Panel)

1. Build the Next.js app:
   ```bash
   cd admin-panel
   npm run build:firebase
   ```

2. Deploy to Firebase Hosting:
   ```bash
   firebase deploy --only hosting:admin-panel
   ```

## Step 9: Set Up Flutter App

1. Install FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```

2. Configure Firebase for Flutter:
   ```bash
   flutterfire configure
   ```
   Select your Firebase project and platforms (Android, iOS, Web)

3. Install dependencies:
   ```bash
   flutter pub get
   ```

## Step 10: Configure Firebase Services

### Authentication
- Enable Email/Password authentication
- Enable Google Sign-In (optional)
- Enable Phone authentication (optional)

### Firestore
- Create collections as needed:
  - `users`
  - `members`
  - `staff`
  - `bookings`
  - `attendance`
  - `notifications`
  - etc.

### Cloud Storage
- Create buckets for:
  - Profile images
  - Member documents
  - Equipment images
  - Menu items
  - Workout videos

### Cloud Messaging
- Set up FCM for push notifications
- Configure notification channels for Android
- Set up APNs for iOS (if needed)

## Step 11: Set Up Custom Claims

Create a Cloud Function to set custom claims for user roles:

```javascript
// functions/index.js (if using Node.js)
const functions = require('firebase-functions');
const admin = require('firebase-admin');

exports.setCustomClaims = functions.https.onCall(async (data, context) => {
  // Only admins can set custom claims
  if (!context.auth.token.admin) {
    throw new functions.https.HttpsError('permission-denied', 'Only admins can set custom claims');
  }
  
  const { uid, role } = data;
  await admin.auth().setCustomUserClaims(uid, { role });
  return { success: true };
});
```

## Deployment Commands

### Deploy Everything
```bash
firebase deploy
```

### Deploy Specific Services
```bash
# Frontend only
firebase deploy --only hosting:admin-panel

# Backend only
firebase deploy --only functions

# Firestore rules only
firebase deploy --only firestore:rules

# Storage rules only
firebase deploy --only storage
```

## Environment Variables for Cloud Functions

Set environment variables for Cloud Functions:
```bash
firebase functions:config:set app.environment="production"
firebase functions:config:set app.allow_origins="https://your-project.web.app"
```

## Monitoring and Logs

- View function logs: `firebase functions:log`
- View hosting analytics in Firebase Console
- Monitor usage in Firebase Console > Usage and Billing

## Security Checklist

- ✅ Firestore security rules deployed
- ✅ Storage security rules deployed
- ✅ CORS configured correctly
- ✅ Service account keys secured
- ✅ Environment variables set
- ✅ Custom claims configured
- ✅ HTTPS enforced

## Troubleshooting

### Functions deployment fails
- Check Python version (should be 3.11)
- Verify all dependencies in requirements.txt
- Check function logs: `firebase functions:log`

### Hosting deployment fails
- Ensure Next.js build completes successfully
- Check `out` directory exists after build
- Verify firebase.json hosting configuration

### Authentication issues
- Verify Firebase config in .env files
- Check custom claims are set correctly
- Verify Auth domain in Firebase Console

## Support

For issues, check:
- [Firebase Documentation](https://firebase.google.com/docs)
- [Firebase Status](https://status.firebase.google.com/)
- Project logs in Firebase Console

