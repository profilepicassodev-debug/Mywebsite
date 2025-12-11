Write-Host "Starting Backend Server..." -ForegroundColor Green
Write-Host ""
Write-Host "Make sure you have set the following environment variables:" -ForegroundColor Yellow
Write-Host "- SUPABASE_URL"
Write-Host "- SUPABASE_ANON_KEY"
Write-Host "- JWT_SECRET"
Write-Host "- JWT_REFRESH_SECRET"
Write-Host ""
Write-Host "Server will start on http://localhost:8080" -ForegroundColor Cyan
Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Yellow
Write-Host ""
python -m uvicorn app.main:app --host 0.0.0.0 --port 8080 --reload

