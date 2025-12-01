# 🚀 Deploy to Firebase (Blaze Plan)

## Architecture

```
Firebase Hosting (your-domain.web.app)
├── Admin Panel (Static) → /admin/*
├── API Proxy → /api/** → Cloud Run Backend
└── Firebase Storage → File uploads
```

## ✅ What You Get with Blaze Plan

- ✅ **Firebase Hosting** - Host admin panel
- ✅ **Cloud Run** - Host FastAPI backend
- ✅ **Firebase Storage** - File uploads (profile pics, documents)
- ✅ **Firestore** - Database (already set up)
- ✅ **Custom Domain** - Add your domain later

## 🚀 Deployment Steps

### Step 1: Deploy Backend to Cloud Run

**Option A: Via Google Cloud Console (Easiest - No CLI needed!)**

1. **Open Cloud Run Console:**
   - Go to: https://console.cloud.google.com/run?project=thexlgym-63422

2. **Create Service:**
   - Click "Create Service"
   - Select "Deploy one revision from a source repository"
   - Connect GitHub (if not connected):
     - Click "Set up with Cloud Build"
     - Authorize GitHub
     - Select your repository: `thexl_gym_app`
   
3. **Configure:**
   - **Service name:** `thexl-gym-backend`
   - **Region:** `us-central1`
   - **Source:** `backend/` (set as root directory)
   - **Port:** `8080`
   - **Memory:** `512Mi`
   - **CPU:** `1`
   - **Max instances:** `10`
   - **Timeout:** `300s`
   - **Allow unauthenticated:** ✅ Yes

4. **Environment Variables:**
   - Add: `PROJECT_ID` = `thexlgym-63422`
   - Cloud Run will automatically use service account for Firestore

5. **Click "Create"**
   - Wait 5-10 minutes for deployment
   - Copy the service URL (e.g., `https://thexl-gym-backend-xxxxx.run.app`)

**Option B: Via Firebase CLI + gcloud (if installed)**

```powershell
cd backend
.\deploy-cloud-run.ps1
```

### Step 2: Update Firebase Hosting Config

The `firebase.json` is already configured to proxy `/api/**` to Cloud Run!

### Step 3: Deploy Everything

```powershell
# Build admin panel
cd admin-panel
npm run build
cd ..

# Deploy to Firebase
firebase deploy --project thexlgym-63422
```

Or use the automated script:

```powershell
.\deploy-firebase.ps1
```

## 📝 Configuration

### Firebase Hosting Rewrites

Your `firebase.json` is configured to:
- Serve admin panel from `/admin-panel/out`
- Proxy `/api/**` requests to Cloud Run backend
- Serve static files with proper caching

### Environment Variables

**Admin Panel** (`admin-panel/.env.local`):
```
NEXT_PUBLIC_API_URL=https://thexlgym-63422.web.app/api
NEXT_PUBLIC_FIREBASE_API_KEY=your-api-key
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=thexlgym-63422.firebaseapp.com
NEXT_PUBLIC_FIREBASE_PROJECT_ID=thexlgym-63422
NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=thexlgym-63422.appspot.com
```

**Backend** (Cloud Run):
- `PROJECT_ID` = `thexlgym-63422`
- Service account automatically configured for Firestore

## 🔐 Firebase Storage Setup

Storage is already configured! Your backend can upload files using:

```python
from app.services.storage import upload_file

# Upload to Firebase Storage
url = upload_file(file, "profile-pictures/user123.jpg")
```

Storage rules are in `storage.rules` - update as needed.

## 🌐 URLs After Deployment

- **Admin Panel:** `https://thexlgym-63422.web.app`
- **API:** `https://thexlgym-63422.web.app/api`
- **API Direct:** `https://thexl-gym-backend-xxxxx.run.app` (Cloud Run URL)

## ✅ Verify Deployment

1. **Check Admin Panel:**
   ```bash
   curl https://thexlgym-63422.web.app
   ```

2. **Check API Health:**
   ```bash
   curl https://thexlgym-63422.web.app/api/health
   ```

3. **Check Cloud Run:**
   ```bash
   curl https://thexl-gym-backend-xxxxx.run.app/health
   ```

## 🔄 Auto-Deploy on Git Push

Set up GitHub Actions for automatic deployment:

1. Go to: https://console.cloud.google.com/cloud-build/triggers?project=thexlgym-63422
2. Create trigger:
   - Source: GitHub
   - Repository: your repo
   - Branch: `main`
   - Build config: Cloud Run
   - Service: `thexl-gym-backend`

## 💰 Blaze Plan Benefits

With Blaze plan, you get:
- ✅ **Generous free tier** (then pay-as-you-go)
- ✅ **No cold starts** on Cloud Run (can keep instances warm)
- ✅ **Global CDN** for hosting
- ✅ **Unlimited** Firebase Storage
- ✅ **Custom domains** support

## 🆘 Troubleshooting

### "Service not found" in Firebase Hosting
- Make sure Cloud Run service is deployed first
- Check service name matches in `firebase.json`

### "Permission denied"
- Ensure you're logged in: `firebase login`
- Check project: `firebase use thexlgym-63422`

### "Build failed"
- Check `admin-panel/package.json` has all dependencies
- Run `npm install` in admin-panel directory

### "API returns 404"
- Verify Cloud Run service is running
- Check Firebase Hosting rewrites in `firebase.json`
- Ensure service name matches: `thexl-gym-backend`

---

**Everything is configured! Just deploy via Cloud Console and Firebase CLI.** 🚀

