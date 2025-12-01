# 🚀 Deploy Backend to Google Cloud Run

## ✅ Prerequisites

1. **Google Cloud SDK (gcloud CLI) installed**
   - Download: https://cloud.google.com/sdk/docs/install
   - Install and restart terminal

2. **Firebase project connected**
   - Project ID: `thexlgym-63422`
   - Already configured ✅

3. **Service Account Key**
   - Already downloaded and used to create locations ✅

## 🚀 Deployment Steps

### Step 1: Install Google Cloud SDK (if not installed)

**Windows:**
1. Download: https://dl.google.com/dl/cloudsdk/channels/rapid/GoogleCloudSDKInstaller.exe
2. Run installer
3. Restart terminal

**Verify installation:**
```powershell
gcloud --version
```

### Step 2: Authenticate with Google Cloud

```powershell
gcloud auth login
gcloud config set project thexlgym-63422
```

### Step 3: Enable Required APIs

```powershell
gcloud services enable run.googleapis.com
gcloud services enable cloudbuild.googleapis.com
```

### Step 4: Deploy to Cloud Run

**Option A: Using the deployment script (PowerShell)**
```powershell
cd backend
.\deploy-cloud-run.ps1
```

**Option B: Manual deployment**
```powershell
cd backend
gcloud run deploy thexl-gym-backend `
  --source . `
  --platform managed `
  --region us-central1 `
  --project thexlgym-63422 `
  --allow-unauthenticated `
  --memory 512Mi `
  --cpu 1 `
  --timeout 300 `
  --max-instances 10 `
  --set-env-vars="PROJECT_ID=thexlgym-63422"
```

### Step 5: Get Your Backend URL

After deployment, get the URL:
```powershell
gcloud run services describe thexl-gym-backend --region us-central1 --format 'value(status.url)'
```

### Step 6: Update Admin Panel API URL

Update `admin-panel/.env.local` or your API configuration:
```
NEXT_PUBLIC_API_URL=https://your-backend-url.run.app
```

## 🔐 Service Account for Cloud Run

Cloud Run will automatically use the **default compute service account** which has Firestore access. No need to include the service account key file in the container (it's excluded via `.dockerignore` for security).

If you need to use a specific service account:
```powershell
gcloud run services update thexl-gym-backend `
  --service-account firebase-adminsdk-fbsvc@thexlgym-63422.iam.gserviceaccount.com `
  --region us-central1
```

## ✅ Verify Deployment

1. **Check health endpoint:**
   ```powershell
   curl https://your-backend-url.run.app/health
   ```
   Should return: `{"status": "ok"}`

2. **Check Firestore connection:**
   - The backend will automatically connect to Firestore using Application Default Credentials
   - No additional configuration needed

## 📝 Important Notes

- ✅ **Service account key is NOT included in the Docker image** (security best practice)
- ✅ **Cloud Run uses Application Default Credentials** automatically
- ✅ **Firestore is already hosted** on Firebase (no separate deployment needed)
- ✅ **Locations and superadmin are already created** in production Firestore

## 🆘 Troubleshooting

### "gcloud not found"
- Install Google Cloud SDK: https://cloud.google.com/sdk/docs/install
- Restart terminal after installation

### "Permission denied"
- Run: `gcloud auth login`
- Verify project: `gcloud config get-value project`

### "API not enabled"
- Run: `gcloud services enable run.googleapis.com`

### "Backend can't connect to Firestore"
- Cloud Run service account needs Firestore access
- Check IAM permissions in Google Cloud Console

---

**Your backend will be live at:** `https://thexl-gym-backend-xxxxx.run.app`

