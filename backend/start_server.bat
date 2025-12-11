@echo off
echo Starting Backend Server...
echo.
echo Make sure you have set the following environment variables:
echo - SUPABASE_URL
echo - SUPABASE_ANON_KEY
echo - JWT_SECRET
echo - JWT_REFRESH_SECRET
echo.
echo Server will start on http://localhost:8080
echo Press Ctrl+C to stop the server
echo.
python -m uvicorn app.main:app --host 0.0.0.0 --port 8080 --reload

