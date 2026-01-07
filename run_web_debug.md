# Running Flutter Web with Proper Asset Serving

## Issue
The error `GET http://localhost:61034/assets/FontManifest.json net::ERR_CONNECTION_REFUSED` occurs because the Flutter web development server isn't properly serving assets in debug mode.

## Solutions

### Option 1: Run with Built Web Files (Recommended)
After building, you can serve the built web files:

```bash
# Build the web app
flutter build web

# Serve the built files (using Python)
cd build/web
python -m http.server 8080

# Or using Node.js http-server
npx http-server build/web -p 8080

# Or using Flutter's built-in server
flutter run -d chrome --release
```

### Option 2: Run in Debug Mode with Proper Port
```bash
flutter run -d chrome --web-port=8080 --web-hostname=localhost
```

### Option 3: Use Flutter DevTools
The development server should automatically generate FontManifest.json. If it doesn't:
1. Stop the current server
2. Run `flutter clean`
3. Run `flutter pub get`
4. Run `flutter run -d chrome`

## Viewing API Logs

Once the app is running, you should see API logs in the browser console:
- Open Chrome DevTools (F12)
- Go to Console tab
- Look for logs starting with:
  - 🌐 [GET/POST/PATCH/PUT/DELETE] - API requests
  - ✅ - Successful responses (200-299)
  - ⚠️ - Client errors (400-499)
  - ❌ - Server errors (500-599)
  - 📤 - Request headers
  - 📥 - Response data

## Expected API Log Format

```
🌐 [GET] https://xlgym-backend.vercel.app/api/members
📤 Headers: Content-Type, Accept, Authorization
✅ [GET] 200 OK - https://xlgym-backend.vercel.app/api/members
📥 Response Size: 1234 bytes
```

Or for errors:
```
🌐 [GET] https://xlgym-backend.vercel.app/api/members
📤 Headers: Content-Type, Accept
⚠️ [GET] 401 Unauthorized - https://xlgym-backend.vercel.app/api/members
📥 Response Body: {"detail": "Authentication credentials were not provided."}
🔴 Unauthorized (401) - Authentication token missing or invalid
```
