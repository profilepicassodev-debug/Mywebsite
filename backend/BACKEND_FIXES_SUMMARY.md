# Backend Fixes and Updates Summary

## ✅ Fixed Issues

### 1. **Notifications Router** (`backend/app/routers/notifications.py`)
   - **Issue**: Frontend was calling `/notifications?read=false` but backend only accepted `status` parameter
   - **Fix**: Added `read` parameter support to `list_notifications` endpoint
   - **Status**: ✅ Fixed

### 2. **Payments Router** (`backend/app/routers/payments.py`)
   - **Issue**: Frontend uses `memberId` but backend only accepted `member_id`
   - **Fix**: Added support for both `memberId` and `member_id` parameters for compatibility
   - **Fix**: Added `location_id` parameter support for explicit location filtering
   - **Status**: ✅ Fixed

### 3. **Classes API** (`admin-panel/src/lib/services/api.service.ts`)
   - **Issue**: Frontend was calling `/classes` but backend endpoint is `/crossfit_studio/classes`
   - **Fix**: Updated `classesApi` to use correct endpoint `/crossfit_studio/classes`
   - **Fix**: Updated parameter mapping: `date` → `date_from` and `date_to`
   - **Status**: ✅ Fixed (Frontend)

## ⚠️ Potential Issues to Check

### 1. **401 Unauthorized Errors**
   All endpoints are returning 401 errors, which suggests:
   - **Authentication Token Issues**: 
     - JWT token might be expired
     - Token refresh might not be working properly
     - Backend might not be validating tokens correctly
   - **CORS Issues**: 
     - Backend CORS configuration might be blocking requests
     - Check `allow_origins` in `backend/app/config.py`
   - **Session Management**:
     - NextAuth session might not be properly syncing with backend
     - Check if `accessToken` is being sent in Authorization header

### 2. **Staff Router Still Registered**
   - **Issue**: `staff` router is still in `routers_to_load` list in `backend/app/main.py` (line 50)
   - **Status**: Router exists and works, but frontend no longer uses it (consolidated into users)
   - **Action**: Consider removing from `routers_to_load` if not needed, or keep for backward compatibility

### 3. **Database Schema**
   - **Notifications Table**: Ensure `read` column exists (boolean)
   - **Payments Table**: Ensure `location_id` column exists
   - **Members Table**: Verify all required columns exist
   - **Classes Table**: Verify `studio_classes` table structure matches frontend expectations

## 📋 Endpoints Status Check

### ✅ Working Endpoints (Registered in main.py):
- `/auth/*` - Authentication
- `/members/*` - Member management
- `/payments/*` - Payment management (✅ Fixed)
- `/notifications/*` - Notifications (✅ Fixed)
- `/enquiries/*` - Enquiry management
- `/users/*` - User management
- `/locations/*` - Location management
- `/crossfit_studio/classes/*` - Classes (✅ Fixed endpoint path)
- `/front_desk/*` - Front desk operations
- `/back_office/*` - Back office operations
- `/dashboard_stats/*` - Dashboard statistics

### 🔍 Endpoints to Verify:
1. **GET /members** - Should return list of members
2. **GET /payments** - Should accept `dateFrom`, `memberId`, `location_id`
3. **GET /notifications** - Should accept `read` parameter
4. **GET /enquiries** - Should accept `type`, `search`, `location_id`
5. **GET /crossfit_studio/classes** - Should accept `date_from`, `date_to`, `class_type`
6. **GET /front_desk/attendance/stats** - Should return attendance statistics
7. **GET /front_desk/performance/dashboard** - Should return performance metrics
8. **GET /back_office/birthdays_anniversaries** - Should accept `days_ahead` parameter

## 🛠️ Recommended Actions

### Immediate:
1. **Check Authentication**:
   - Verify JWT token validation in `backend/app/deps.py`
   - Check if `get_current_user` dependency is working correctly
   - Verify token refresh endpoint `/auth/refresh` is working

2. **Test Endpoints**:
   - Use Postman or curl to test endpoints directly with valid JWT token
   - Check backend logs for authentication errors

3. **Verify Database Schema**:
   - Run `backend/supabase_schema.sql` to ensure all tables exist
   - Check if all required columns exist in each table

### Short-term:
1. **Remove Staff Router** (if not needed):
   - Remove `('staff', 'staff')` from `routers_to_load` in `main.py`
   - Or keep for backward compatibility

2. **Add Error Logging**:
   - Add more detailed logging in authentication middleware
   - Log 401 errors with user context

3. **Update API Documentation**:
   - Document all query parameters for each endpoint
   - Update OpenAPI/Swagger docs

## 📝 Notes

- All endpoints require authentication via `get_current_user` dependency
- Location filtering is automatically applied unless user is superadmin
- Most endpoints support pagination via `limit` parameter (default varies)
- Error handling should return appropriate HTTP status codes (400, 401, 403, 404, 500)

## 🔗 Related Files

- `backend/app/main.py` - Router registration
- `backend/app/deps.py` - Authentication dependencies
- `backend/app/routers/notifications.py` - Notifications endpoints (✅ Fixed)
- `backend/app/routers/payments.py` - Payments endpoints (✅ Fixed)
- `backend/app/routers/members.py` - Members endpoints
- `backend/app/routers/enquiries.py` - Enquiries endpoints
- `backend/app/routers/crossfit_studio.py` - Classes endpoints
- `backend/supabase_schema.sql` - Database schema

