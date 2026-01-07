@echo off
echo Building TheXL Gym APK...
echo.

cd /d "%~dp0"

echo Step 1: Cleaning build...
flutter clean
if errorlevel 1 (
    echo ERROR: Flutter clean failed. Make sure Flutter is installed and in PATH.
    pause
    exit /b 1
)

echo.
echo Step 2: Getting dependencies...
flutter pub get
if errorlevel 1 (
    echo ERROR: Flutter pub get failed.
    pause
    exit /b 1
)

echo.
echo Step 3: Building APK (Release)...
flutter build apk --release
if errorlevel 1 (
    echo ERROR: APK build failed.
    pause
    exit /b 1
)

echo.
echo ========================================
echo APK Build Successful!
echo ========================================
echo.
echo APK Location: build\app\outputs\flutter-apk\app-release.apk
echo.
pause
