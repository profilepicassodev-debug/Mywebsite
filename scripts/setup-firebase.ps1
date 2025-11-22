# Firebase Setup Script (PowerShell)
# This script helps set up Firebase for the first time

$ErrorActionPreference = "Stop"

Write-Host "🔥 Firebase Setup for TheXL Gym" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# Check if Firebase CLI is installed
try {
    $null = Get-Command firebase -ErrorAction Stop
    Write-Host "✅ Firebase CLI found" -ForegroundColor Green
} catch {
    Write-Host "❌ Firebase CLI not found." -ForegroundColor Red
    Write-Host "📦 Installing Firebase CLI..." -ForegroundColor Yellow
    npm install -g firebase-tools
}

# Check if logged in
try {
    $null = firebase projects:list 2>&1
    Write-Host "✅ Logged in to Firebase" -ForegroundColor Green
} catch {
    Write-Host "🔐 Please login to Firebase..." -ForegroundColor Yellow
    firebase login
}

# List projects
Write-Host ""
Write-Host "📋 Available Firebase Projects:" -ForegroundColor Cyan
firebase projects:list

Write-Host ""
$projectId = Read-Host "Enter your Firebase Project ID"

# Update .firebaserc
$firebaserc = @{
    projects = @{
        default = $projectId
    }
} | ConvertTo-Json

Set-Content -Path ".firebaserc" -Value $firebaserc

Write-Host "✅ Updated .firebaserc with project ID: $projectId" -ForegroundColor Green

# Check if Firebase is initialized
if (-not (Test-Path "firebase.json")) {
    Write-Host "🚀 Initializing Firebase..." -ForegroundColor Yellow
    firebase init
} else {
    Write-Host "✅ Firebase already initialized" -ForegroundColor Green
}

Write-Host ""
Write-Host "📝 Next steps:" -ForegroundColor Cyan
Write-Host "1. Update admin-panel/.env.local with your Firebase config"
Write-Host "2. Update backend/.env with your service account credentials"
Write-Host "3. Run 'firebase deploy' to deploy everything"
Write-Host ""
Write-Host "📚 See FIREBASE_SETUP.md for detailed instructions" -ForegroundColor Yellow

