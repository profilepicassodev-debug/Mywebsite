# Floor Supervisor Merged into Operations Manager

## Summary
The `floor_supervisor` role has been successfully merged into the `operations` role since they represent the same person. All floor supervisor functionality is now accessible to operations managers.

## Changes Made

### 1. Frontend Type Definitions (`admin-panel/src/types/user.ts`)
- ✅ Removed `floor_supervisor` from `UserRole` type
- ✅ Merged `floor_supervisor` permissions into `operations`:
  - Added `staff:update` permission (for approving trainer leaves)
  - Kept all existing operations permissions
- ✅ Merged `floor_supervisor` navigation items into `operations`:
  - Leave Approvals
  - Trainers
  - Trainer Profiles
  - Rules & Regulations
  - PT Targets
  - Reports (existing)

### 2. Backend Router (`backend/app/routers/floor_supervisor.py`)
- ✅ All endpoints now allow both `operations` and `floor_supervisor` roles
- ✅ Updated all `user.get("uid")` to `user.get("userId") or user.get("id")`
- ✅ Added role checks to all endpoints:
  - `/floor_supervisor/leave_applications`
  - `/floor_supervisor/leave_applications/{leave_id}/approve`
  - `/floor_supervisor/trainers`
  - `/floor_supervisor/reports`
  - `/floor_supervisor/renewal_targets`
  - `/floor_supervisor/renewal_followup_calls`
  - `/floor_supervisor/expected_renewals`
  - `/floor_supervisor/rules_regulations`
  - `/floor_supervisor/disciplinary_actions`

### 3. Trainer Router (`backend/app/routers/trainer.py`)
- ✅ Updated leave approval endpoint to allow `operations` role
- ✅ Fixed `user.get("uid")` to `user.get("userId") or user.get("id")`

### 4. Frontend Pages
All floor-supervisor pages now allow `operations` role:
- ✅ `/floor-supervisor/dashboard`
- ✅ `/floor-supervisor/leave-approvals`
- ✅ `/floor-supervisor/trainers`
- ✅ `/floor-supervisor/reports`
- ✅ `/floor-supervisor/pt-targets`
- ✅ `/floor-supervisor/rules-regulations`
- ✅ `/trainer/dashboard` (also allows operations)

### 5. Login & Redirects
- ✅ Login page: `floor_supervisor` redirects to `/operations`
- ✅ Middleware: `operations` can access `/floor-supervisor` routes
- ✅ Unauthorized page: `floor_supervisor` redirects to `/operations`

### 6. Database Schema (`backend/supabase_schema.sql`)
- ✅ Updated seed data: Changed `floorsupervisor@thexlgym.com` to `operations@thexlgym.com`
- ✅ Updated role from `floor_supervisor` to `operations`

### 7. Staff Management
- ✅ Removed `floor_supervisor` from role selection dropdowns
- ✅ Updated role lists to exclude `floor_supervisor`

## Operations Manager Now Has Access To:

### Existing Operations Features:
1. Dashboard
2. Staff management
3. Call Assignment
4. Monthly Service Call
5. Reports
6. Sales Target Management (for front desk)

### Newly Added Floor Supervisor Features:
1. **Leave Approvals** - First-level approval for trainer leaves
2. **Trainers** - View and manage all trainers
3. **Trainer Profiles** - View public trainer profiles
4. **Rules & Regulations** - Manage fitness floor rules
5. **PT Targets** - Set and manage PT targets for trainers
6. **Renewal Targets** - Distribute renewal targets to trainers
7. **Renewal Follow-up Calls** - Track renewal follow-up calls
8. **Expected Renewals** - View expected renewals for current month
9. **Disciplinary Actions** - Issue warnings and disciplinary actions

## Backward Compatibility

- ✅ Existing `floor_supervisor` users in database will still work
- ✅ All `/floor_supervisor/*` endpoints still exist and work
- ✅ Frontend pages at `/floor-supervisor/*` still exist
- ✅ Both roles can access the same functionality
- ✅ No breaking changes for existing floor_supervisor users

## Migration Notes

If you want to migrate existing `floor_supervisor` users to `operations`:

```sql
-- Update existing floor_supervisor users to operations
UPDATE users 
SET role = 'operations' 
WHERE role = 'floor_supervisor';
```

## Result

✅ **Operations Manager** now has complete access to all floor supervisor functionality
✅ **No duplicate roles** - Single unified role for operations management
✅ **All features preserved** - Nothing was lost in the merge
✅ **Backward compatible** - Existing floor_supervisor users still work

