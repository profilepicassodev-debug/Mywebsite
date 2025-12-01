# How to Login as Superadmin

## Quick Steps

### Step 1: Create Superadmin Account

**Option A: Using the Script (Recommended)**

```bash
cd backend
python create_superadmin.py
```

This will create a superadmin user with:
- **Email:** `superadmin@thexlgym.com`
- **Password:** `superadmin123`

**Option B: Custom Credentials**

```bash
cd backend
python create_superadmin.py --email your-email@example.com --password your-password --name "Your Name"
```

### Step 2: Login to Admin Panel

1. **Start your admin panel** (if not running):
   ```bash
   cd admin-panel
   npm run dev
   ```

2. **Go to login page:**
   - Open browser: `http://localhost:3000/login`

3. **Enter credentials:**
   - **Email:** `superadmin@thexlgym.com`
   - **Password:** `superadmin123`

4. **Click "Sign In"**

### Step 3: You're In!

After login, you'll be automatically redirected to:
- **Super Admin Dashboard:** `/admin/superadmin-dashboard`

## What You Can Do as Superadmin

### ✅ View All Locations
- See statistics from **all locations** (Sangli + Kolhapur)
- View location-wise breakdown
- See aggregated organization-wide stats

### ✅ Manage Locations
- Navigate to `/admin/locations`
- Create new locations
- Edit existing locations
- Delete locations (if needed)

### ✅ Manage Users
- Navigate to `/admin/users`
- Assign users to locations
- Change user roles
- View all users across all locations

### ✅ Location Selector
- Use the location selector in the sidebar
- Filter views by specific location
- Switch between "All Locations" and individual locations

## Troubleshooting

### Can't Login?

**Check 1: Superadmin exists in database**
```bash
# Verify the user was created
# Check Firestore "users" collection for:
# - email: superadmin@thexlgym.com
# - role: superadmin
# - location_id: null (or not set)
```

**Check 2: Backend is running**
```bash
cd backend
uvicorn app.main:app --reload --port 8080
```

**Check 3: Admin panel is running**
```bash
cd admin-panel
npm run dev
```

**Check 4: Check Firestore connection**
- Make sure Firestore is accessible
- Check `GOOGLE_APPLICATION_CREDENTIALS` environment variable
- For local dev, check Firestore emulator is running

### Wrong Password?

If you forgot the password, you can:
1. **Create a new superadmin** with different email:
   ```bash
   python create_superadmin.py --email new-superadmin@thexlgym.com --password newpassword123
   ```

2. **Or update existing user** in Firestore:
   - Go to Firestore console
   - Find user with email `superadmin@thexlgym.com`
   - Update the password hash (use bcrypt to hash new password)

### Superadmin Not Redirecting?

If you login but don't see the superadmin dashboard:
1. Check browser console for errors
2. Verify user role is `superadmin` (not `super_admin`)
3. Check that `location_id` is `null` or not set
4. Try logging out and logging back in

## Alternative: Create via Admin Panel

If you already have admin access:

1. Login as admin
2. Go to `/admin/users`
3. Create new user with:
   - Role: `superadmin`
   - Location: Leave empty (or set to `null`)
4. Save

## Default Credentials Summary

```
Email: superadmin@thexlgym.com
Password: superadmin123
```

**⚠️ Security Note:** Change the default password in production!

## Next Steps After Login

1. ✅ **Create Locations** (if not done):
   - Go to `/admin/locations`
   - Create Sangli and Kolhapur locations

2. ✅ **Assign Users to Locations**:
   - Go to `/admin/users`
   - Assign each user to their location

3. ✅ **Test Multi-Location**:
   - Create members at different locations
   - Verify location isolation works

---

**Need Help?** Check `MULTI_LOCATION_SETUP.md` for detailed documentation.

