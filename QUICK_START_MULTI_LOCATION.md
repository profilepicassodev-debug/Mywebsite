# Quick Start: Multi-Location Setup (Sangli & Kolhapur)

## 🚀 Quick Setup (3 Steps)

### Step 1: Create Locations
```bash
cd backend
python setup_initial_locations.py
```

This creates:
- ✅ **Sangli** (Main location)
- ✅ **Kolhapur** (Second location)

### Step 2: Create Superadmin
```bash
cd backend
python create_superadmin.py
```

**Login Credentials:**
- Email: `superadmin@thexlgym.com`
- Password: `superadmin123`

### Step 3: Assign Users to Locations

1. Login as superadmin at `http://localhost:3000/login`
2. Go to `/admin/users`
3. Assign each user to their location:
   - Sangli staff → Assign to "Sangli"
   - Kolhapur staff → Assign to "Kolhapur"

## ✅ What's Working

### Location Isolation
- ✅ **Sangli staff** see ONLY Sangli data
- ✅ **Kolhapur staff** see ONLY Kolhapur data
- ✅ **Superadmin** sees ALL locations

### All Dashboards Are Location-Filtered
- ✅ Admin Dashboard → Shows only their location
- ✅ Front Desk Dashboard → Shows only their location
- ✅ Accountant Dashboard → Shows only their location
- ✅ PT Manager Dashboard → Shows only their location
- ✅ Nutritionist Dashboard → Shows only their location
- ✅ Cafe Dashboard → Shows only their location
- ✅ All other dashboards → Location-filtered automatically

### Superadmin Features
- ✅ Super Admin Dashboard → Shows all locations + aggregated stats
- ✅ Location Management → Create/edit/delete locations
- ✅ Location Selector → Filter views by location
- ✅ Location-wise Statistics → See breakdown by location

## 🎯 How It Works

### For Regular Staff
1. Staff logs in
2. System checks their `location_id`
3. All API calls automatically filter by their location
4. Dashboards show only their location's data
5. Location badge shows which location they're viewing

### For Superadmin
1. Superadmin logs in
2. System sees `role: "superadmin"` and `location_id: null`
3. All API calls return data from ALL locations
4. Super Admin Dashboard shows aggregated stats
5. Can use location selector to filter by specific location

## 📊 Testing

### Test 1: Location Isolation
1. Create a member at Sangli (login as Sangli admin)
2. Login as Kolhapur admin → Should NOT see Sangli member
3. Login as superadmin → Should see member from both locations

### Test 2: Dashboard Stats
1. Login as Sangli staff → Dashboard shows only Sangli numbers
2. Login as Kolhapur staff → Dashboard shows only Kolhapur numbers
3. Login as superadmin → Super Admin Dashboard shows combined + breakdown

## 🔧 Troubleshooting

**Staff can see all locations?**
- Check user has `location_id` set in Firestore
- Verify user role is not "superadmin"

**Location badge not showing?**
- Check user has `location_id` set
- Location must exist in Firestore

**Can't create locations?**
- Must be logged in as superadmin or admin
- Check backend is running

## 📝 Next Steps

1. ✅ Run setup scripts
2. ✅ Assign users to locations
3. ✅ Test with real data
4. ✅ Create members at each location
5. ✅ Verify dashboards show correct data

---

**Need more details?** See `SETUP_SANGLI_KOLHAPUR.md` for comprehensive guide.

