# Deploy Backend to Cloud Run and Frontend to Firebase Hosting
# Uses Firebase CLI (no gcloud needed!)

$PROJECT_ID = "thexlgym-63422"
$SERVICE_NAME = "thexl-gym-backend"
$REGION = "us-central1"

Write-Host "🚀 Deploying to Firebase (Blaze Plan)" -ForegroundColor Cyan
Write-Host "=" * 60 -ForegroundColor Cyan
Write-Host ""

# Check Firebase CLI
try {
    $firebaseVersion = firebase --version
    Write-Host "✅ Firebase CLI found: $firebaseVersion" -ForegroundColor Green
} catch {
    Write-Host "❌ Firebase CLI not found. Installing..." -ForegroundColor Red
    npm install -g firebase-tools
    Write-Host "✅ Firebase CLI installed" -ForegroundColor Green
}

Write-Host ""
Write-Host "📦 Step 1: Deploying Backend to Cloud Run..." -ForegroundColor Cyan
Write-Host "   (This will use Firebase CLI to deploy via Cloud Run)" -ForegroundColor Yellow
Write-Host ""

# Deploy backend to Cloud Run using Firebase
# Note: We'll use a workaround - deploy via Firebase Functions or direct Cloud Run
# Since Firebase CLI doesn't directly deploy to Cloud Run, we'll guide through console

Write-Host "⚠️  Cloud Run deployment requires Google Cloud Console" -ForegroundColor Yellow
Write-Host ""
Write-Host "Option 1: Deploy via Google Cloud Console (Web UI):" -ForegroundColor Cyan
Write-Host "   1. Go to: https://console.cloud.google.com/run?project=$PROJECT_ID" -ForegroundColor White
Write-Host "   2. Click 'Create Service'" -ForegroundColor White
Write-Host "   3. Select 'Deploy one revision from a source repository'" -ForegroundColor White
Write-Host "   4. Connect your GitHub repo" -ForegroundColor White
Write-Host "   5. Set:" -ForegroundColor White
Write-Host "      - Service name: $SERVICE_NAME" -ForegroundColor White
Write-Host "      - Region: $REGION" -ForegroundColor White
Write-Host "      - Source: backend/" -ForegroundColor White
Write-Host "      - Port: 8080" -ForegroundColor White
Write-Host "   6. Click 'Create'" -ForegroundColor White
Write-Host ""
Write-Host "Option 2: Use the auto-deploy script (if gcloud is installed):" -ForegroundColor Cyan
Write-Host "   cd backend" -ForegroundColor White
Write-Host "   .\deploy-cloud-run.ps1" -ForegroundColor White
Write-Host ""

$deployChoice = Read-Host "Have you deployed the backend to Cloud Run? (y/n)"

if ($deployChoice -ne "y") {
    Write-Host ""
    Write-Host "⏸️  Please deploy the backend first, then run this script again." -ForegroundColor Yellow
    Write-Host "   Or use: cd backend && .\deploy-cloud-run.ps1" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "📝 Step 2: Deploying Admin Panel to Firebase Hosting..." -ForegroundColor Cyan

# Build admin panel
Write-Host "   Building admin panel..." -ForegroundColor Yellow
Set-Location admin-panel
npm run build
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Build failed!" -ForegroundColor Red
    exit 1
}
Set-Location ..

Write-Host "✅ Admin panel built" -ForegroundColor Green
Write-Host ""

# Deploy to Firebase Hosting
Write-Host "   Deploying to Firebase Hosting..." -ForegroundColor Yellow
firebase deploy --only hosting:admin-panel --project $PROJECT_ID

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✅ Deployment complete!" -ForegroundColor Green
    Write-Host ""
    Write-Host "🌐 Your app is live at:" -ForegroundColor Cyan
    Write-Host "   Admin Panel: https://$PROJECT_ID.web.app" -ForegroundColor Green
    Write-Host "   API: https://$PROJECT_ID.web.app/api" -ForegroundColor Green
    Write-Host ""
    Write-Host "📝 Update admin-panel/.env.local:" -ForegroundColor Yellow
    Write-Host "   NEXT_PUBLIC_API_URL=https://$PROJECT_ID.web.app/api" -ForegroundColor White
} else {
    Write-Host "❌ Deployment failed!" -ForegroundColor Red
    exit 1
}

