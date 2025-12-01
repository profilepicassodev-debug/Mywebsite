# Setup Guide: Sangli & Kolhapur Locations

## Quick Setup

### Step 1: Create Locations

Run the setup script to create both locations:

```bash
cd backend
python setup_initial_locations.py
```

This will create:
- **Sangli** location (Main location)
- **Kolhapur** location

### Step 2: Create Superadmin

```bash
cd backend
python create_superadmin.py
```

**Default Credentials:**
- Email: `superadmin@thexlgym.com`
- Password: `superadmin123`

### Step 3: Assign Users to Locations

1. **Login as superadmin** at `http://localhost:3000/login`

2. **Navigate to Users** (`/admin/users`)

3. **Assign users to locations:**
   - Sangli staff → Assign to "Sangli" location
   - Kolhapur staff → Assign to "Kolhapur" location
   - Superadmin → Leave location_id as `null` (access to all)

## How It Works

### Location Isolation

✅ **Each location has separate:**
- Members
- Bookings
- Attendance records
- Enquiries
- Staff
- Reports
- All dashboards

### Staff Access

**Sangli Staff:**
- Can only see Sangli location data
- All dashboards show only Sangli statistics
- Cannot access Kolhapur data

**Kolhapur Staff:**
- Can only see Kolhapur location data
- All dashboards show only Kolhapur statistics
- Cannot access Sangli data

**Superadmin:**
- Can see ALL locations
- Super Admin Dashboard shows aggregated stats from both locations
- Can switch between locations using the location selector
- Can create/edit/delete locations

## Dashboard Behavior

### Regular Staff Dashboards

All role-specific dashboards automatically filter by location:

- **Admin Dashboard** → Shows only their location's members, attendance, revenue
- **Front Desk Dashboard** → Shows only their location's enquiries, registrations
- **Accountant Dashboard** → Shows only their location's payments, expenses
- **PT Manager Dashboard** → Shows only their location's PT sessions
- **Nutritionist Dashboard** → Shows only their location's appointments
- **Cafe Dashboard** → Shows only their location's orders, stock
- **All other dashboards** → Location-filtered automatically

### Superadmin Dashboard

- Shows **overall statistics** from all locations
- Shows **location-wise breakdown** (Sangli vs Kolhapur)
- Can filter by specific location using the location selector

## Testing Multi-Location

### Test Scenario 1: Location Isolation

1. **Create a member at Sangli:**
   - Login as Sangli admin
   - Create a new member
   - Member is automatically assigned to Sangli

2. **Verify Kolhapur staff can't see it:**
   - Login as Kolhapur admin
   - Check members list
   - Sangli member should NOT appear

3. **Verify Superadmin can see both:**
   - Login as superadmin
   - Check members list
   - Should see members from both locations

### Test Scenario 2: Dashboard Statistics

1. **Sangli Dashboard:**
   - Login as Sangli staff
   - Check dashboard stats
   - Should only show Sangli numbers

2. **Kolhapur Dashboard:**
   - Login as Kolhapur staff
   - Check dashboard stats
   - Should only show Kolhapur numbers

3. **Superadmin Dashboard:**
   - Login as superadmin
   - Check superadmin dashboard
   - Should show combined stats + location breakdown

## Location Management

### Create New Location (Superadmin Only)

1. Navigate to `/admin/locations`
2. Click "Add Location"
3. Fill in details:
   - Name: e.g., "Pune"
   - Address, City, State
   - Contact information
4. Save

### Assign Users to Location

1. Navigate to `/admin/users`
2. Click on a user
3. Set their `location_id` to the appropriate location
4. Save

**Note:** Users without a `location_id` (or with `null`) will only work if they're superadmin.

## Location Badge

All dashboards now show a **location badge** in the sidebar indicating which location the user is viewing. This helps staff know they're seeing the correct location's data.

## API Behavior

All API endpoints automatically filter by location:

- `GET /members` → Returns only members from user's location
- `GET /bookings` → Returns only bookings from user's location
- `GET /attendance` → Returns only attendance from user's location
- `GET /reports/*` → Returns only reports from user's location
- And so on...

**Exception:** Superadmin gets all data (no filtering)

## Troubleshooting

### Staff can see all locations' data?

**Check:**
1. User has `location_id` set in their user document
2. Backend is properly filtering (check `get_location_filter()`)
3. User role is not "superadmin"

### Can't create locations?

**Check:**
1. You're logged in as superadmin or admin
2. Backend is running
3. Firestore permissions are correct

### Location badge not showing?

**Check:**
1. User has `location_id` set
2. Location exists in Firestore
3. API is returning location data

## Production Setup

1. **Create locations via script or Admin Panel**
2. **Create superadmin account**
3. **Assign all existing users to their respective locations**
4. **Test location isolation**
5. **Train staff on location-specific access**

## Next Steps

1. ✅ Run `setup_initial_locations.py` to create Sangli & Kolhapur
2. ✅ Create superadmin account
3. ✅ Assign existing users to locations
4. ✅ Test with real data
5. ✅ Create members at each location
6. ✅ Verify dashboards show correct data

---

**Need Help?** Check `MULTI_LOCATION_SETUP.md` for detailed documentation.

