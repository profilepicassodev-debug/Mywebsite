# Member Visibility and Deletion Fix

## Issues Fixed

### 1. Members Not Visible in Dropdowns and Pages
**Problem**: Members (including member 1835) were not appearing in dropdowns or the members page.

**Root Cause**: Location filtering was excluding members with `NULL` location_id values.

**Solution**: Updated the members API (`backend/app/routers/members.py`) to:
- Include members with `NULL` location_id in all queries
- For non-superadmins: Show members with their location_id OR NULL location_id
- For superadmins: Show all members (no location filter)
- Updated count queries to include NULL location_id members
- Updated search queries to include NULL location_id members

**Files Modified**:
- `backend/app/routers/members.py` - Updated `list_members()` and `get_members_count()` functions

### 2. Cannot Delete Members
**Problem**: Members could not be deleted due to foreign key constraint violations.

**Root Cause**: Many foreign key constraints referencing `members(id)` did not have `ON DELETE CASCADE` or `ON DELETE SET NULL`, blocking deletion when related records existed.

**Solution**: Created migration scripts to update all foreign key constraints:
- Most tables: Changed to `ON DELETE CASCADE` (deletes related records when member is deleted)
- Reference fields (buddy_referrals, enquiries): Changed to `ON DELETE SET NULL` (preserves records but clears member reference)

**Migration Scripts Created**:
- `backend/migrations/fix_member_deletion_constraints.sql` - Manual approach with specific table updates
- `backend/migrations/fix_member_deletion_constraints_v2.sql` - **RECOMMENDED** - Automatic approach that finds and updates all constraints dynamically

## How to Apply the Fixes

### Step 1: Update Location Filtering (Already Applied)
The location filtering fixes are already in the code. No action needed unless you need to redeploy.

### Step 2: Run Migration Script to Enable Member Deletion

1. **Open Supabase SQL Editor**:
   - Go to your Supabase dashboard
   - Navigate to SQL Editor

2. **Run the Migration Script**:
   - Copy the contents of `backend/migrations/fix_member_deletion_constraints_v2.sql`
   - Paste into the SQL Editor
   - Click "Run" to execute

3. **Verify the Migration**:
   - The script will output NOTICE messages for each constraint updated
   - Check the output to ensure all constraints were updated successfully

### Step 3: Test Member Visibility

1. **Check Members Page**:
   - Navigate to `/admin/members`
   - Verify that all members (including member 1835) are visible
   - Check that members with NULL location_id are also visible

2. **Check Dropdowns**:
   - Test member dropdowns in:
     - Cafe orders page
     - Bookings page
     - Payments page
     - Any other pages with member dropdowns
   - Verify that all members appear in the dropdowns

### Step 4: Test Member Deletion

1. **Try Deleting a Member**:
   - Go to `/admin/members`
   - Click delete on a member
   - The member and all related records should be deleted automatically

2. **Verify Cascading Deletes**:
   - Check that related records (payments, bookings, attendance, etc.) are also deleted
   - This confirms the CASCADE constraints are working

## What Changed

### Location Filtering Logic

**Before**:
- Members with NULL location_id were excluded from queries
- Non-superadmins only saw members with their exact location_id

**After**:
- Members with NULL location_id are included in all queries
- Non-superadmins see members with their location_id OR NULL location_id
- Superadmins see all members (no filter)

### Foreign Key Constraints

**Before**:
- Most constraints: `REFERENCES members(id)` (no ON DELETE action)
- Blocks deletion when related records exist

**After**:
- Most constraints: `REFERENCES members(id) ON DELETE CASCADE`
- Reference fields: `REFERENCES members(id) ON DELETE SET NULL`
- Allows deletion and automatically handles related records

## Tables Updated by Migration

The migration script updates foreign key constraints on these tables (and any others that reference members):

- `attendance` - CASCADE
- `payments` - CASCADE
- `bookings` - CASCADE
- `pt_sessions` - CASCADE
- `pt_trial_sessions` - CASCADE
- `bc_counselling` - CASCADE
- `cafe_orders` - CASCADE
- `nutrition_plans` - CASCADE
- `nutrition_consultations` - CASCADE
- `nutrition_followups` - CASCADE
- `nutrition_sheets` - CASCADE
- `cafe_sales` - CASCADE
- `nutrition_assignments` - CASCADE
- `pt_assignments` - CASCADE
- `pt_session_bookings` - CASCADE
- `massage_bookings` - CASCADE
- `massage_messages` - CASCADE
- `freezes` - CASCADE
- `inbody_measurements` - CASCADE
- `buddy_referrals` - SET NULL (reference fields)
- `enquiries` - SET NULL (reference field)
- `swimming_bookings` - CASCADE
- And any other tables with member_id foreign keys

## Important Notes

1. **Data Safety**: The CASCADE delete will permanently remove all related records. Make sure you have backups before deleting members with important data.

2. **Reference Fields**: Some fields like `buddy_referrals.referrer_id` use SET NULL instead of CASCADE to preserve referral records even if the member is deleted.

3. **Testing**: After running the migration, test deletion on a test member first before deleting production members.

4. **Rollback**: If you need to rollback, you can restore the original constraints, but this requires manual SQL commands for each table.

## Troubleshooting

### Members Still Not Visible

1. **Clear Browser Cache**: Hard refresh (Ctrl+Shift+R or Cmd+Shift+R)
2. **Check API Response**: Open browser DevTools → Network tab → Check `/members` API response
3. **Verify Location Filtering**: Check that the API is including NULL location_id members
4. **Check User Role**: Ensure you're logged in as a user with proper permissions

### Deletion Still Fails

1. **Verify Migration Ran**: Check Supabase SQL Editor history to confirm migration executed
2. **Check Constraint Names**: Some constraints might have different names - the v2 script handles this automatically
3. **Check Error Message**: The error message will indicate which constraint is blocking deletion
4. **Manual Update**: If needed, manually update the specific constraint that's blocking deletion

## Support

If you encounter any issues:
1. Check the migration script output for errors
2. Verify all constraints were updated
3. Test with a member that has minimal related records first
4. Check Supabase logs for detailed error messages
