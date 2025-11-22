# TheXL Gym - Firebase Deployment Script (PowerShell)
# This script deploys all Firebase services

$ErrorActionPreference = "Stop"

Write-Host "🚀 Starting Firebase deployment..." -ForegroundColor Cyan

# Check if Firebase CLI is installed
try {
    $null = Get-Command firebase -ErrorAction Stop
} catch {
    Write-Host "❌ Firebase CLI not found. Please install it: npm install -g firebase-tools" -ForegroundColor Red
    exit 1
}

# Check if logged in
try {
    $null = firebase projects:list 2>&1
} catch {
    Write-Host "❌ Not logged in to Firebase. Please run: firebase login" -ForegroundColor Red
    exit 1
}

# Deploy Firestore rules and indexes
Write-Host "📝 Deploying Firestore rules and indexes..." -ForegroundColor Yellow
firebase deploy --only firestore:rules,firestore:indexes

# Deploy Storage rules
Write-Host "💾 Deploying Storage rules..." -ForegroundColor Yellow
firebase deploy --only storage

# Deploy Cloud Functions
Write-Host "⚙️  Deploying Cloud Functions..." -ForegroundColor Yellow
firebase deploy --only functions

# Build and deploy Frontend
Write-Host "🎨 Building Next.js frontend..." -ForegroundColor Yellow
Set-Location admin-panel
npm run build:firebase
Set-Location ..

Write-Host "🌐 Deploying frontend to Firebase Hosting..." -ForegroundColor Yellow
firebase deploy --only hosting:admin-panel

Write-Host "✅ Deployment complete!" -ForegroundColor Green
$projectId = (Get-Content .firebaserc | ConvertFrom-Json).projects.default
Write-Host "📊 View your app at: https://$projectId.web.app" -ForegroundColor Cyan

