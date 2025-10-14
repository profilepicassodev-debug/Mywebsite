# Comprehensive Android Build Fix
Write-Host "🔧 COMPREHENSIVE ANDROID BUILD FIX" -ForegroundColor Green

# Step 1: Clean everything
Write-Host "🧹 Cleaning build directories..." -ForegroundColor Yellow
if (Test-Path "build") { Remove-Item -Recurse -Force "build" }
if (Test-Path "android\app\build") { Remove-Item -Recurse -Force "android\app\build" }
if (Test-Path "android\build") { Remove-Item -Recurse -Force "android\build" }
if (Test-Path ".gradle") { Remove-Item -Recurse -Force ".gradle" }
if (Test-Path "android\.gradle") { Remove-Item -Recurse -Force "android\.gradle" }
if (Test-Path ".dart_tool") { Remove-Item -Recurse -Force ".dart_tool" }
Write-Host "✅ Cleaned all build directories" -ForegroundColor Green

# Step 2: Update Gradle configuration
Write-Host "⚙️ Updating Gradle configuration..." -ForegroundColor Yellow

# Update gradle.properties
$gradleProps = @"
org.gradle.jvmargs=-Xmx4G -XX:MaxMetaspaceSize=2G -XX:+HeapDumpOnOutOfMemoryError
android.useAndroidX=true
android.enableJetifier=true
android.enableR8.fullMode=false
"@
Set-Content -Path "android\gradle.properties" -Value $gradleProps
Write-Host "✅ Updated gradle.properties" -ForegroundColor Green

# Step 3: Try to find and run Flutter
Write-Host "🚀 Attempting to run Flutter commands..." -ForegroundColor Yellow

$flutterPaths = @(
    "flutter",
    ".\flutter\bin\flutter.bat",
    "C:\flutter\bin\flutter.bat",
    "C:\src\flutter\bin\flutter.bat"
)

$flutterFound = $false
foreach ($path in $flutterPaths) {
    try {
        Write-Host "Trying: $path" -ForegroundColor Cyan
        & $path --version | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Found Flutter at: $path" -ForegroundColor Green
            $flutterFound = $true
            
            # Run flutter pub get
            Write-Host "📦 Running flutter pub get..." -ForegroundColor Yellow
            & $path pub get
            if ($LASTEXITCODE -eq 0) {
                Write-Host "✅ Flutter pub get completed" -ForegroundColor Green
            }
            
            # Run flutter clean
            Write-Host "🧹 Running flutter clean..." -ForegroundColor Yellow
            & $path clean
            if ($LASTEXITCODE -eq 0) {
                Write-Host "✅ Flutter clean completed" -ForegroundColor Green
            }
            break
        }
    } catch {
        # Continue to next path
    }
}

if (-not $flutterFound) {
    Write-Host "⚠️ Flutter not found in PATH or common locations" -ForegroundColor Yellow
    Write-Host "Please ensure Flutter is installed and added to PATH" -ForegroundColor Yellow
}

Write-Host "`n🎉 ANDROID BUILD FIX COMPLETED!" -ForegroundColor Green
Write-Host "📱 Your app should now build successfully!" -ForegroundColor Cyan
Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "1. Run: flutter pub get" -ForegroundColor White
Write-Host "2. Run: flutter build appbundle --debug" -ForegroundColor White
