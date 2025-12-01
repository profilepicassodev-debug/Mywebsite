# Multi-Location Setup Guide

## Overview
This guide explains how to set up and use the multi-location feature for managing multiple gym locations.

## Features Implemented

### ✅ Backend
- Location filtering on all major routers (members, bookings, attendance, enquiries, referrals, freeze, notifications, reports, users)
- Location CRUD operations
- Automatic location assignment for new members/users
- Superadmin can see all locations, others see only their assigned location

### ✅ Admin Panel (Web)
- Superadmin dashboard with organization-wide statistics
- Location management page (create, edit, delete locations)
- Location selector for superadmin to filter views
- Navigation updated with superadmin routes

### ✅ Flutter App
- Superadmin role added to UserRole enum
- Location context automatically applied (users see only their location's data)

## How to Access Super Admin

### Option 1: Create Superadmin via Script (Recommended)

1. **Navigate to backend directory:**
   ```bash
   cd backend
   ```

2. **Run the superadmin creation script:**
   ```bash
   python create_superadmin.py
   ```

   Or with custom credentials:
   ```bash
   python create_superadmin.py --email your-email@example.com --password your-password --name "Your Name"
   ```

3. **Default credentials:**
   - Email: `superadmin@thexlgym.com`
   - Password: `superadmin123`

### Option 2: Create via Test User Script

1. **Run the test user creation script:**
   ```bash
   cd backend
   python create_test_user.py
   ```

   This will create a superadmin user along with other test users.

### Option 3: Create via API (After Backend is Running)

1. **Start your backend server:**
   ```bash
   cd backend
   uvicorn app.main:app --reload --port 8080
   ```

2. **Create superadmin via API:**
   ```bash
   curl -X POST http://localhost:8080/users \
     -H "Content-Type: application/json" \
     -H "Authorization: Bearer YOUR_ADMIN_TOKEN" \
     -d '{
       "email": "superadmin@thexlgym.com",
       "password": "superadmin123",
       "name": "Super Admin",
       "role": "superadmin"
     }'
   ```

### Option 4: Create via Admin Panel (If you have admin access)

1. Login as admin
2. Navigate to `/admin/users`
3. Create a new user with role `superadmin`
4. Set `location_id` to `null` or leave it empty

## Login as Superadmin

1. **Admin Panel (Web):**
   - Go to: `http://localhost:3000/login`
   - Email: `superadmin@thexlgym.com`
   - Password: `superadmin123` (or your custom password)

2. **After login:**
   - You'll be redirected to `/admin/superadmin-dashboard`
   - You'll see the location selector in the sidebar
   - You can access "Locations" from the navigation menu

## Setting Up Locations

### Step 1: Create Locations

1. Login as superadmin
2. Navigate to `/admin/locations`
3. Click "Add Location"
4. Fill in the details:
   - Location Name
   - Address
   - City, State, Country
   - Phone (optional)
   - Email (optional)
   - Active status

### Step 2: Assign Users to Locations

1. Navigate to `/admin/users`
2. Click on a user to edit
3. Set their `location_id` to the location they should be assigned to
4. Save

**Note:** Superadmin users should have `location_id` set to `null` (or not set) to access all locations.

## How It Works

### Data Isolation
- Each location's data is isolated by `location_id`
- Members, bookings, attendance, etc. are filtered by location
- Users can only see data from their assigned location

### Superadmin Access
- Superadmin can see ALL locations and ALL data
- Superadmin can create, edit, and delete locations
- Superadmin can assign users to any location
- Superadmin can filter views by selecting a specific location

### Regular Users
- Regular users (admin, staff, etc.) only see data from their assigned location
- They cannot see or access other locations' data
- Location is automatically assigned when creating new records

## Testing Multi-Location

1. **Create multiple locations:**
   - Location 1: "Downtown Gym"
   - Location 2: "Uptown Gym"

2. **Create users for each location:**
   - Admin 1 → Location 1
   - Admin 2 → Location 2

3. **Create members:**
   - Member 1 → Location 1
   - Member 2 → Location 2

4. **Test access:**
   - Login as Admin 1 → Should only see Location 1 data
   - Login as Admin 2 → Should only see Location 2 data
   - Login as Superadmin → Should see both locations' data

## API Endpoints

### Locations
- `GET /locations` - List locations (filtered by user's location)
- `GET /locations/{id}` - Get specific location
- `POST /locations` - Create location (superadmin/admin only)
- `PATCH /locations/{id}` - Update location (superadmin/admin only)
- `DELETE /locations/{id}` - Delete location (superadmin only)

### Users
- `GET /users` - List users (filtered by location)
- `POST /users/{uid}/location` - Assign user to location
- `POST /users/{uid}/role` - Set user role and location

## Troubleshooting

### Can't see locations?
- Make sure you're logged in as superadmin
- Check that locations exist in Firestore
- Verify your user document has `role: "superadmin"` and `location_id: null`

### Users can see all data?
- Check that users have `location_id` set in their user document
- Verify `get_location_filter()` is working correctly
- Check router implementations for location filtering

### Can't create locations?
- Verify you're logged in as superadmin or admin
- Check backend logs for errors
- Verify Firestore permissions

## Security Notes

- **Superadmin is powerful:** Only create superadmin users for trusted personnel
- **Location isolation:** Regular users cannot bypass location filtering
- **API security:** All endpoints verify user role and location context
- **Data integrity:** Location_id is required for all data records (except superadmin operations)

## Next Steps

1. Create your first location
2. Assign existing users to locations
3. Test data isolation between locations
4. Set up location-specific configurations if needed

