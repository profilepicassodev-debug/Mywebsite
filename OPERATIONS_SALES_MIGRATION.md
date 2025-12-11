# Operations Manager - Sales & Target Management Migration

## Summary
Sales features have been moved from Accountant to Operations Manager. Operations Manager now handles all sales management, merchandising, and target assignment for both Front Office and Back Office teams.

## Changes Made

### 1. Navigation & Permissions (`admin-panel/src/types/user.ts`)

#### Accountant - Removed:
- ❌ Monthly Sales
- ❌ Merchandising
- ❌ Sales Tracking
- ❌ Department Sales Report

#### Operations Manager - Added:
- ✅ Front Office Targets (assign targets for enquiries, conversions, sales, revenue)
- ✅ Back Office Targets (assign targets for followups, expired conversions, sales)
- ✅ Monthly Sales
- ✅ Merchandising
- ✅ Sales Tracking
- ✅ Department Sales Report

### 2. Database Schema (`backend/supabase_schema.sql`)

#### New Tables:
- **`back_office_targets`**: Stores targets for back office users
  - `target_followups`: Target number of follow-up calls
  - `target_expired_conversions`: Target conversions of expired/dead memberships
  - `target_revenue`: Target revenue from conversions

- **`back_office_performance`**: Auto-calculated performance metrics
  - `followups_completed`: Actual follow-up calls made
  - `expired_conversions`: Actual expired memberships converted
  - `total_revenue`: Revenue from conversions
  - `conversion_rate`: Percentage of expired members converted

#### Indexes Added:
- `idx_back_office_targets_user`
- `idx_back_office_targets_period`
- `idx_back_office_performance_user`
- `idx_back_office_performance_period`
- `idx_back_office_performance_period_type`
- `idx_followups_created_by`

### 3. Backend Endpoints (`backend/app/routers/operations.py`)

#### Back Office Targets:
- `GET /operations/back_office/targets` - Get back office targets
- `POST /operations/back_office/targets` - Create/update back office target (operations manager only)
- `GET /operations/back_office/performance` - Get back office performance stats

#### Sales Management (Moved from Accountant):
- `GET /operations/monthly_sales` - Get monthly sales sheet
- `GET /operations/merchandise/items` - Get merchandise items
- `POST /operations/merchandise/items` - Create merchandise item
- `GET /operations/merchandise/sales` - Get merchandise sales
- `POST /operations/merchandise/sales` - Record merchandise sale
- `GET /operations/sales` - Get sales tracking
- `POST /operations/sales` - Record sale
- `GET /operations/department_sales_report` - Get department-wise sales report

#### Front Office Targets (Already Exists):
- Uses existing `/front_desk/performance/targets` endpoints
- Targets include: enquiries, registrations, conversions, revenue

### 4. Frontend API Service (`admin-panel/src/lib/services/api.service.ts`)

#### Removed from `accountantApi`:
- `getMonthlySales`
- `getMerchandiseItems`
- `createMerchandiseItem`
- `getMerchandiseSales`
- `createMerchandiseSale`
- `getSales`
- `createSale`
- `getDepartmentSalesReport`

#### Added `operationsApi`:
- **Back Office Targets:**
  - `getBackOfficeTargets()`
  - `createBackOfficeTarget()`
  - `getBackOfficePerformance()`
  
- **Front Office Targets:**
  - `getFrontOfficeTargets()` (uses existing front_desk endpoints)
  - `createFrontOfficeTarget()` (uses existing front_desk endpoints)
  - `getFrontOfficePerformance()` (uses existing front_desk endpoints)
  
- **Sales Management:**
  - `getMonthlySales()`
  - `getMerchandiseItems()`
  - `createMerchandiseItem()`
  - `getMerchandiseSales()`
  - `createMerchandiseSale()`
  - `getSales()`
  - `createSale()`
  - `getDepartmentSalesReport()`

## Target Assignment Structure

### Front Office Targets (Operations Manager Assigns):
1. **Enquiries** - Target number of enquiries to create
2. **Registrations** - Target number of member registrations
3. **Conversions** - Target enquiry-to-member conversion rate
4. **Revenue** - Target revenue amount from registrations

### Back Office Targets (Operations Manager Assigns):
1. **Followups** - Target number of follow-up calls to complete
2. **Expired Conversions** - Target number of expired/dead memberships to convert
3. **Revenue** - Target revenue from converting expired memberships

## Performance Tracking

### Front Office Performance:
- Automatically tracked from:
  - `enquiries.created_by` → Count enquiries created
  - `members.created_by` → Count registrations
  - `members.enquiry_id` → Count conversions
  - `payments` linked to members → Calculate revenue

### Back Office Performance:
- Automatically tracked from:
  - `followups.created_by` → Count followups completed
  - `members.created_by` where membership was expired → Count expired conversions
  - `payments` linked to converted expired members → Calculate revenue

## Migration Notes

### For Existing Data:
- Sales data remains in the same tables (`sales`, `merchandise_sales`, etc.)
- Only the API endpoints have moved from `/accountant/*` to `/operations/*`
- Front office targets already exist and are working
- Back office targets are new and need to be set up

### For Frontend Pages:
- Accountant pages for sales should be moved/updated to use `operationsApi`
- Operations manager needs new pages for:
  - Front Office Target Assignment
  - Back Office Target Assignment
  - Sales Management Dashboard

## Next Steps

1. **Create Frontend Pages:**
   - `/operations/front-office-targets` - Assign targets to front desk users
   - `/operations/back-office-targets` - Assign targets to back office users
   - `/operations/monthly-sales` - View monthly sales (moved from accountant)
   - `/operations/merchandising` - Manage merchandising (moved from accountant)
   - `/operations/sales-tracking` - Track sales (moved from accountant)
   - `/operations/department-sales-report` - View department reports (moved from accountant)

2. **Update Existing Pages:**
   - Update accountant pages to remove sales features
   - Update operations dashboard to show sales overview

3. **Database Migration:**
   - Run `backend/supabase_schema.sql` to create new tables
   - Existing data remains intact

## Result

✅ **Operations Manager** now has complete control over:
- Sales management and reporting
- Merchandising
- Front Office target assignment (enquiries, conversions, sales, revenue)
- Back Office target assignment (followups, expired conversions, sales)

✅ **Accountant** now focuses on:
- PT Sessions
- Staff Attendance
- Appointment Letters
- Leaves
- Gym Checklist & Stock
- Gym Expenses
- PT Slot Sheet
- Cash Handover
- Reports (non-sales)

