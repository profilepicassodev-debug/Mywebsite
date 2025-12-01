# Complete Multi-Location Setup Script for PowerShell

Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "Complete Multi-Location Setup Script" -ForegroundColor Cyan
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Check Firestore Setup
Write-Host "Step 1: Checking Firestore Setup..." -ForegroundColor Yellow
Write-Host ""

$firestoreReady = $false

# Check if Firestore emulator is running
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8081" -TimeoutSec 2 -ErrorAction Stop
    Write-Host "[OK] Firestore emulator is running" -ForegroundColor Green
    $env:FIRESTORE_EMULATOR_HOST = "localhost:8081"
    $firestoreReady = $true
} catch {
    # Check if GOOGLE_APPLICATION_CREDENTIALS is set
    if ($env:GOOGLE_APPLICATION_CREDENTIALS) {
        Write-Host "[OK] Firestore credentials found" -ForegroundColor Green
        $firestoreReady = $true
    } else {
        Write-Host "[WARNING] Firestore not configured!" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Please choose one:" -ForegroundColor Yellow
        Write-Host "  1. Start Firestore emulator: firebase emulators:start --only firestore"
        Write-Host "  2. Set GOOGLE_APPLICATION_CREDENTIALS environment variable"
        Write-Host ""
        $continue = Read-Host "Continue anyway? (y/n)"
        if ($continue -ne "y") {
            exit 1
        }
    }
}

# Step 2: Create Locations
Write-Host ""
Write-Host "Step 2: Creating Locations (Sangli and Kolhapur)..." -ForegroundColor Yellow
Set-Location backend

try {
    python setup_initial_locations.py
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to create locations"
    }
    Write-Host "[OK] Locations created successfully" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Failed to create locations" -ForegroundColor Red
    Write-Host "Please check Firestore connection" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Step 3: Create Superadmin
Write-Host ""
Write-Host "Step 3: Creating Superadmin User..." -ForegroundColor Yellow

try {
    python create_superadmin.py
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to create superadmin"
    }
    Write-Host "[OK] Superadmin created successfully" -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Failed to create superadmin" -ForegroundColor Red
    Write-Host "Please check Firestore connection" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

# Summary
Write-Host ""
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Login Credentials:" -ForegroundColor Yellow
Write-Host "  Email: superadmin@thexlgym.com" -ForegroundColor White
Write-Host "  Password: superadmin123" -ForegroundColor White
Write-Host "  URL: http://localhost:3000/login" -ForegroundColor White
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "  1. Start backend: cd backend; uvicorn app.main:app --reload --port 8080" -ForegroundColor White
Write-Host "  2. Start admin panel: cd admin-panel; npm run dev" -ForegroundColor White
Write-Host "  3. Login and assign users to locations" -ForegroundColor White
Write-Host ""
Read-Host "Press Enter to exit"

