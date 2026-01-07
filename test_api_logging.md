# API Logging Test Results

## Expected Console Output Format

When the app makes API calls, you should see logs like this:

### Successful Request (200 OK)
```
🌐 [GET] https://xlgym-backend.vercel.app/api/members?page=1
📤 Headers: Content-Type, Accept, Authorization
✅ [GET] 200 OK - https://xlgym-backend.vercel.app/api/members?page=1
📥 Response Size: 1234 bytes
```

### Unauthorized Error (401)
```
🌐 [GET] https://xlgym-backend.vercel.app/api/members
📤 Headers: Content-Type, Accept
⚠️ [GET] 401 Unauthorized - https://xlgym-backend.vercel.app/api/members
📥 Response Body: {"detail": "Authentication credentials were not provided."}
📋 Response Headers: {content-type: application/json, ...}
🔴 Unauthorized (401) - Authentication token missing or invalid
```

### Not Found Error (404)
```
🌐 [GET] https://xlgym-backend.vercel.app/api/nonexistent
📤 Headers: Content-Type, Accept, Authorization
⚠️ [GET] 404 Not Found - https://xlgym-backend.vercel.app/api/nonexistent
📥 Response Body: {"detail": "Not found"}
📋 Response Headers: {content-type: application/json, ...}
🔴 Not Found (404) - Endpoint does not exist: https://xlgym-backend.vercel.app/api/nonexistent
```

### Method Not Allowed (405)
```
🌐 [POST] https://xlgym-backend.vercel.app/api/members/123
📤 Headers: Content-Type, Accept, Authorization
📦 Body: {"name": "Test"}
⚠️ [POST] 405 Method Not Allowed - https://xlgym-backend.vercel.app/api/members/123
📥 Response Body: {"detail": "Method 'POST' not allowed."}
📋 Response Headers: {content-type: application/json, ...}
🔴 Method Not Allowed (405) - HTTP method not supported for this endpoint
```

### Server Error (500)
```
🌐 [GET] https://xlgym-backend.vercel.app/api/members
📤 Headers: Content-Type, Accept, Authorization
❌ [GET] 500 Internal Server Error - https://xlgym-backend.vercel.app/api/members
📥 Response Body: {"detail": "Internal server error"}
📋 Response Headers: {content-type: application/json, ...}
🔴 Internal Server Error (500) - Server encountered an error
```

## How to View Logs

1. **VS Code**: Open Debug Console (View → Debug Console)
2. **Android Studio**: Open Logcat tab
3. **Terminal**: Where you ran `flutter run`
4. **Chrome DevTools**: If running on web, open DevTools Console

## Filter Logs

Search for:
- `🌐` - All API requests
- `⚠️` - Client errors (400-499)
- `❌` - Server errors (500-599)
- `401`, `404`, `405` - Specific status codes
- `[GET]`, `[POST]`, etc. - Specific HTTP methods
