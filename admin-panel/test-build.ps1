# Build test script
Write-Host "Starting build test..." -ForegroundColor Cyan
cd admin-panel

# Run build and capture output
$buildOutput = npm run build 2>&1 | Out-String

# Check for errors
if ($LASTEXITCODE -ne 0 -or $buildOutput -match "Error|Failed|Type error") {
    Write-Host "Build failed!" -ForegroundColor Red
    Write-Host $buildOutput
    exit 1
} else {
    Write-Host "Build successful!" -ForegroundColor Green
    Write-Host $buildOutput
    exit 0
}
