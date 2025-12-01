# Auto-deploy script that installs gcloud if needed and deploys backend
$ErrorActionPreference = "Stop"

$PROJECT_ID = "thexlgym-63422"
$SERVICE_NAME = "thexl-gym-backend"
$REGION = "us-central1"

Write-Host "🚀 Auto-Deploy Backend to Cloud Run" -ForegroundColor Cyan
Write-Host "=" * 60 -ForegroundColor Cyan
Write-Host ""

# Check if gcloud is installed
$gcloudPath = $null
try {
    $gcloudPath = Get-Command gcloud -ErrorAction Stop | Select-Object -ExpandProperty Source
    Write-Host "✅ Google Cloud SDK found: $gcloudPath" -ForegroundColor Green
} catch {
    Write-Host "⚠️  Google Cloud SDK not found. Installing..." -ForegroundColor Yellow
    
    # Download installer
    $installerPath = "$env:TEMP\GoogleCloudSDKInstaller.exe"
    if (-not (Test-Path $installerPath)) {
        Write-Host "📥 Downloading Google Cloud SDK installer..." -ForegroundColor Cyan
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri "https://dl.google.com/dl/cloudsdk/channels/rapid/GoogleCloudSDKInstaller.exe" -OutFile $installerPath
    }
    
    Write-Host "📦 Installing Google Cloud SDK..." -ForegroundColor Cyan
    Write-Host "   This will open an installer window. Please complete the installation." -ForegroundColor Yellow
    Write-Host "   After installation, close this window and run this script again." -ForegroundColor Yellow
    Write-Host ""
    
    Start-Process -FilePath $installerPath -Wait
    
    # Check if installation was successful
    $gcloudPath = Get-Command gcloud -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
    if (-not $gcloudPath) {
        Write-Host "❌ Installation may not be complete. Please:" -ForegroundColor Red
        Write-Host "   1. Restart your terminal" -ForegroundColor Yellow
        Write-Host "   2. Run this script again" -ForegroundColor Yellow
        exit 1
    }
    
    Write-Host "✅ Google Cloud SDK installed successfully!" -ForegroundColor Green
}

Write-Host ""
Write-Host "🔐 Authenticating with Google Cloud..." -ForegroundColor Cyan

# Check authentication
try {
    $currentProject = & gcloud config get-value project 2>&1
    if ($LASTEXITCODE -ne 0 -or $currentProject -ne $PROJECT_ID) {
        Write-Host "⚠️  Not authenticated or wrong project. Opening browser..." -ForegroundColor Yellow
        & gcloud auth login
        & gcloud config set project $PROJECT_ID
    } else {
        Write-Host "✅ Already authenticated" -ForegroundColor Green
    }
} catch {
    Write-Host "⚠️  Authentication check failed. Opening browser..." -ForegroundColor Yellow
    & gcloud auth login
    & gcloud config set project $PROJECT_ID
}

Write-Host ""
Write-Host "🔧 Enabling required APIs..." -ForegroundColor Cyan
& gcloud services enable run.googleapis.com --quiet
& gcloud services enable cloudbuild.googleapis.com --quiet
Write-Host "✅ APIs enabled" -ForegroundColor Green

Write-Host ""
Write-Host "📦 Building and deploying backend to Cloud Run..." -ForegroundColor Cyan
Write-Host "   This may take 5-10 minutes..." -ForegroundColor Yellow
Write-Host ""

# Deploy to Cloud Run
& gcloud run deploy $SERVICE_NAME `
    --source . `
    --platform managed `
    --region $REGION `
    --project $PROJECT_ID `
    --allow-unauthenticated `
    --memory 512Mi `
    --cpu 1 `
    --timeout 300 `
    --max-instances 10 `
    --set-env-vars="PROJECT_ID=$PROJECT_ID"

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✅ Deployment successful!" -ForegroundColor Green
    Write-Host ""
    
    # Get service URL
    $serviceUrl = & gcloud run services describe $SERVICE_NAME --region $REGION --format 'value(status.url)' 2>&1
    if ($LASTEXITCODE -eq 0 -and $serviceUrl) {
        Write-Host "🌐 Your backend is live at:" -ForegroundColor Cyan
        Write-Host "   $serviceUrl" -ForegroundColor Green
        Write-Host ""
        Write-Host "📝 Update your admin panel .env.local:" -ForegroundColor Yellow
        Write-Host "   NEXT_PUBLIC_API_URL=$serviceUrl" -ForegroundColor White
        Write-Host ""
        
        # Test health endpoint
        Write-Host "🔍 Testing health endpoint..." -ForegroundColor Cyan
        try {
            $response = Invoke-WebRequest -Uri "$serviceUrl/health" -UseBasicParsing -TimeoutSec 10
            if ($response.StatusCode -eq 200) {
                Write-Host "✅ Backend is responding!" -ForegroundColor Green
            }
        } catch {
            Write-Host "⚠️  Health check failed (may need a moment to start)" -ForegroundColor Yellow
        }
    }
} else {
    Write-Host ""
    Write-Host "❌ Deployment failed. Check the error messages above." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "=" * 60 -ForegroundColor Cyan
Write-Host "✅ All done!" -ForegroundColor Green

