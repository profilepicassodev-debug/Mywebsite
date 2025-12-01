@echo off
echo ======================================================================
echo Complete Multi-Location Setup Script
echo ======================================================================
echo.

echo Step 1: Checking Firestore Setup...
echo.

REM Check if Firestore emulator is running
curl -s http://localhost:8081 >nul 2>&1
if %errorlevel% == 0 (
    echo [OK] Firestore emulator is running
    set FIRESTORE_EMULATOR_HOST=localhost:8081
    goto :create_data
)

REM Check if GOOGLE_APPLICATION_CREDENTIALS is set
if defined GOOGLE_APPLICATION_CREDENTIALS (
    echo [OK] Firestore credentials found
    goto :create_data
)

echo [WARNING] Firestore not configured!
echo.
echo Please choose one:
echo   1. Start Firestore emulator: firebase emulators:start --only firestore
echo   2. Set GOOGLE_APPLICATION_CREDENTIALS environment variable
echo.
echo Press any key to continue anyway (will try to use default credentials)...
pause >nul

:create_data
echo.
echo Step 2: Creating Locations (Sangli and Kolhapur)...
cd backend
if defined FIRESTORE_EMULATOR_HOST (
    set FIRESTORE_EMULATOR_HOST=localhost:8081
)
python setup_initial_locations.py
if %errorlevel% neq 0 (
    echo [ERROR] Failed to create locations
    echo Please check Firestore connection
    pause
    exit /b 1
)

echo.
echo Step 3: Creating Superadmin User...
python create_superadmin.py
if %errorlevel% neq 0 (
    echo [ERROR] Failed to create superadmin
    echo Please check Firestore connection
    pause
    exit /b 1
)

echo.
echo ======================================================================
echo Setup Complete!
echo ======================================================================
echo.
echo Login Credentials:
echo   Email: superadmin@thexlgym.com
echo   Password: superadmin123
echo   URL: http://localhost:3000/login
echo.
echo Next Steps:
echo   1. Start backend: cd backend ^&^& uvicorn app.main:app --reload --port 8080
echo   2. Start admin panel: cd admin-panel ^&^& npm run dev
echo   3. Login and assign users to locations
echo.
pause

