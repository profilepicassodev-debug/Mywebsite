# Fix Android Build Issues
Write-Host "🔧 Fixing Android Build Issues..." -ForegroundColor Yellow

# Remove build directories
if (Test-Path "build") { Remove-Item -Recurse -Force "build" }
if (Test-Path "android\app\build") { Remove-Item -Recurse -Force "android\app\build" }
if (Test-Path "android\build") { Remove-Item -Recurse -Force "android\build" }

# Remove .gradle directories
if (Test-Path ".gradle") { Remove-Item -Recurse -Force ".gradle" }
if (Test-Path "android\.gradle") { Remove-Item -Recurse -Force "android\.gradle" }

Write-Host "✅ Cleaned build directories" -ForegroundColor Green

# Try to run flutter pub get
Write-Host "📦 Running flutter pub get..." -ForegroundColor Yellow
try {
    & "flutter" "pub" "get"
    Write-Host "✅ Flutter pub get completed" -ForegroundColor Green
} catch {
    Write-Host "⚠️ Flutter command not found, trying alternative..." -ForegroundColor Yellow
    try {
        & ".\flutter\bin\flutter.bat" "pub" "get"
        Write-Host "✅ Flutter pub get completed" -ForegroundColor Green
    } catch {
        Write-Host "❌ Could not run flutter pub get" -ForegroundColor Red
    }
}

Write-Host "🎉 Android build fix completed!" -ForegroundColor Green
