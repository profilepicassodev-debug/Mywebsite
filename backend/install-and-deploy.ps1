# Automated installation and deployment script for Cloud Run
# This script will install gcloud CLI if needed and deploy the backend

$ErrorActionPreference = "Stop"

$PROJECT_ID = "thexlgym-63422"
$SERVICE_NAME = "thexl-gym-backend"
$REGION = "us-central1"

Write-Host "🚀 Starting automated deployment process..." -ForegroundColor Cyan
Write-Host ""

# Check if gcloud is installed
$gcloudInstalled = $false
try {
    $null = Get-Command gcloud -ErrorAction Stop
    $gcloudInstalled = $true
    Write-Host "✅ Google Cloud SDK found" -ForegroundColor Green
} catch {
    Write-Host "⚠️  Google Cloud SDK not found. Attempting to install..." -ForegroundColor Yellow
    
    # Try winget
    try {
        $null = Get-Command winget -ErrorAction Stop
        Write-Host "Installing Google Cloud SDK via winget..." -ForegroundColor Cyan
        winget install Google.CloudSDK --silent --accept-package-agreements --accept-source-agreements
        Write-Host "✅ Google Cloud SDK installed via winget" -ForegroundColor Green
        
        # Add to PATH for current session
        $gcloudPath = "$env:ProgramFiles\Google\Cloud SDK\google-cloud-sdk\bin"
        if (Test-Path $gcloudPath) {
            $env:Path += ";$gcloudPath"
        }
        $gcloudInstalled = $true
    } catch {
        Write-Host "❌ Could not install via winget. Please install manually:" -ForegroundColor Red
        Write-Host "   Download: https://cloud.google.com/sdk/docs/install" -ForegroundColor Yellow
        Write-Host "   Or run: winget install Google.CloudSDK" -ForegroundColor Yellow
        exit 1
    }
}

if (-not $gcloudInstalled) {
    Write-Host "❌ Google Cloud SDK is required but not installed." -ForegroundColor Red
    exit 1
}

# Verify gcloud works
try {
    $version = gcloud --version 2>&1 | Select-Object -First 1
    Write-Host "✅ Google Cloud SDK version: $version" -ForegroundColor Green
} catch {
    Write-Host "❌ Google Cloud SDK installation may be incomplete. Please restart terminal and try again." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "🔐 Authenticating with Google Cloud..." -ForegroundColor Cyan

# Check if already authenticated
try {
    $currentProject = gcloud config get-value project 2>&1
    if ($currentProject -eq $PROJECT_ID) {
        Write-Host "✅ Already authenticated and project is set" -ForegroundColor Green
    } else {
        Write-Host "Setting project to $PROJECT_ID..." -ForegroundColor Yellow
        gcloud config set project $PROJECT_ID
    }
} catch {
    Write-Host "⚠️  Not authenticated. Opening browser for login..." -ForegroundColor Yellow
    gcloud auth login
    gcloud config set project $PROJECT_ID
}

Write-Host ""
Write-Host "🔧 Enabling required APIs..." -ForegroundColor Cyan
gcloud services enable run.googleapis.com --quiet
gcloud services enable cloudbuild.googleapis.com --quiet
Write-Host "✅ APIs enabled" -ForegroundColor Green

Write-Host ""
Write-Host "📦 Building and deploying backend to Cloud Run..." -ForegroundColor Cyan
Write-Host "This may take a few minutes..." -ForegroundColor Yellow
Write-Host ""

# Deploy to Cloud Run
Write-Host "Deploying..." -ForegroundColor Cyan
gcloud run deploy $SERVICE_NAME `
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
    Write-Host "✅ Deployment complete!" -ForegroundColor Green
    Write-Host ""
    
    # Get the service URL
    $serviceUrl = gcloud run services describe $SERVICE_NAME --region $REGION --format 'value(status.url)' 2>&1
    
    Write-Host "🌐 Your backend is live at:" -ForegroundColor Cyan
    Write-Host "   $serviceUrl" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "📝 Update your admin panel .env.local with:" -ForegroundColor Cyan
    Write-Host "   NEXT_PUBLIC_API_URL=$serviceUrl" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "✅ Health check: $serviceUrl/health" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "❌ Deployment failed" -ForegroundColor Red
    Write-Host ""
    Write-Host "Troubleshooting:" -ForegroundColor Yellow
    Write-Host "1. Make sure you're authenticated: gcloud auth login" -ForegroundColor White
    Write-Host "2. Check project: gcloud config get-value project" -ForegroundColor White
    Write-Host "3. Verify APIs are enabled in Google Cloud Console" -ForegroundColor White
    exit 1
}

