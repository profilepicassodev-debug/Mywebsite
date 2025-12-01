# ⚡ Quick Deploy to Firebase (Blaze Plan)

## 🎯 What We're Deploying

1. **Backend (FastAPI)** → Cloud Run
2. **Admin Panel (Next.js)** → Firebase Hosting
3. **Storage** → Firebase Storage (already configured)

## 🚀 Fastest Way: Use Google Cloud Console

### Step 1: Deploy Backend (5 minutes)

1. **Open Cloud Run Console:**
   ```
   https://console.cloud.google.com/run?project=thexlgym-63422
   ```

2. **Click "Create Service"**

3. **Configure:**
   - **Deploy from:** Source repository
   - **Repository:** Connect GitHub → Select `thexl_gym_app`
   - **Branch:** `main`
   - **Build type:** Dockerfile
   - **Dockerfile path:** `backend/Dockerfile`
   - **Service name:** `thexl-gym-backend`
   - **Region:** `us-central1`
   - **Port:** `8080`
   - **Memory:** `512Mi`
   - **CPU:** `1`
   - **Max instances:** `10`
   - **Allow unauthenticated:** ✅ Yes

4. **Environment Variables:**
   - Add: `PROJECT_ID` = `thexlgym-63422`

5. **Click "Create"** → Wait 5-10 minutes

6. **Copy the URL:** `https://thexl-gym-backend-xxxxx.run.app`

### Step 2: Deploy Admin Panel (2 minutes)

```powershell
# Build admin panel
cd admin-panel
npm run build

# Deploy to Firebase Hosting
cd ..
firebase deploy --only hosting:admin-panel --project thexlgym-63422
```

### Step 3: Update API URL

Update `admin-panel/.env.local`:
```
NEXT_PUBLIC_API_URL=https://thexlgym-63422.web.app/api
```

## ✅ Done!

Your app is live:
- **Admin Panel:** https://thexlgym-63422.web.app
- **API:** https://thexlgym-63422.web.app/api
- **Storage:** Already configured in Firebase Storage

## 🔄 Auto-Deploy (Optional)

Set up GitHub Actions to auto-deploy on push:

1. Go to: https://console.cloud.google.com/cloud-build/triggers
2. Create trigger for Cloud Run
3. Every push to `main` will auto-deploy!

---

**That's it! Everything is configured and ready to deploy.** 🎉

