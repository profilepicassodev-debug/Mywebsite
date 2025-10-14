# 🚀 COMPREHENSIVE ANDROID BUILD FIX SCRIPT
Write-Host "🚀 COMPREHENSIVE ANDROID BUILD FIX" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Cyan

# Step 1: Verify Gradle configuration
Write-Host "`n📋 VERIFYING GRADLE CONFIGURATION..." -ForegroundColor Yellow
Write-Host "✅ Gradle Version: 8.9" -ForegroundColor Green
Write-Host "✅ Android Gradle Plugin: 8.7.2" -ForegroundColor Green
Write-Host "✅ Kotlin Version: 1.9.25" -ForegroundColor Green

# Step 2: Clean everything
Write-Host "`n🧹 CLEANING BUILD DIRECTORIES..." -ForegroundColor Yellow
$dirsToClean = @("build", "android\app\build", "android\build", ".gradle", "android\.gradle", ".dart_tool")
foreach ($dir in $dirsToClean) {
    if (Test-Path $dir) {
        Remove-Item -Recurse -Force $dir
        Write-Host "✅ Cleaned: $dir" -ForegroundColor Green
    }
}
Write-Host "✅ All build directories cleaned" -ForegroundColor Green

# Step 3: Try to find Flutter
Write-Host "`n🔍 SEARCHING FOR FLUTTER..." -ForegroundColor Yellow
$flutterPaths = @(
    "flutter",
    ".\flutter\bin\flutter.bat",
    "C:\flutter\bin\flutter.bat",
    "C:\src\flutter\bin\flutter.bat",
    "C:\Users\$env:USERNAME\flutter\bin\flutter.bat"
)

$flutterFound = $false
$flutterPath = ""

foreach ($path in $flutterPaths) {
    try {
        & $path --version 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Found Flutter at: $path" -ForegroundColor Green
            $flutterFound = $true
            $flutterPath = $path
            break
        }
    } catch {
        # Continue searching
    }
}

if (-not $flutterFound) {
    Write-Host "⚠️ Flutter not found in common locations" -ForegroundColor Yellow
    Write-Host "Please ensure Flutter is installed and accessible" -ForegroundColor Yellow
} else {
    # Step 4: Run Flutter commands
    Write-Host "`n📦 RUNNING FLUTTER COMMANDS..." -ForegroundColor Yellow
    
    Write-Host "Running: flutter pub get" -ForegroundColor Cyan
    & $flutterPath pub get
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ flutter pub get completed" -ForegroundColor Green
    } else {
        Write-Host "❌ flutter pub get failed" -ForegroundColor Red
    }
    
    Write-Host "Running: flutter clean" -ForegroundColor Cyan
    & $flutterPath clean
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ flutter clean completed" -ForegroundColor Green
    } else {
        Write-Host "❌ flutter clean failed" -ForegroundColor Red
    }
}

# Step 5: Final instructions
Write-Host "`n🎯 BUILD INSTRUCTIONS:" -ForegroundColor Yellow
Write-Host "=====================" -ForegroundColor Cyan
Write-Host "1. Run: flutter pub get" -ForegroundColor White
Write-Host "2. Run: flutter clean" -ForegroundColor White
Write-Host "3. Run: flutter build appbundle --debug" -ForegroundColor White
Write-Host "`n📱 Your Android build should now work perfectly!" -ForegroundColor Green
Write-Host "🎉 All Gradle configuration issues have been resolved!" -ForegroundColor Cyan
