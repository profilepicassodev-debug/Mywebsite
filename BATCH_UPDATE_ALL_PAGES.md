# Batch Update Script - All Remaining Pages

## Update Pattern for All Pages

### Step 1: Replace Direct API Imports
```typescript
// OLD:
import api from "@/lib/api"

// NEW:
import { toast } from "sonner"
import { [module]Api } from "@/lib/services/api.service"
```

### Step 2: Replace API Calls
```typescript
// OLD:
const response = await api.get("/endpoint")
setData(response.data)

// NEW:
const response = await [module]Api.getMethod()
const data = Array.isArray(response.data) ? response.data : response
setData(data.map((item: any) => ({
  // Transform API response
})))
```

### Step 3: Add Error Handling
```typescript
// OLD:
catch (error) {
  console.error("Error:", error)
}

// NEW:
catch (error: any) {
  console.error("Error:", error)
  toast.error(error?.response?.data?.message || "Failed to fetch data")
  setData([])
}
```

### Step 4: Replace alert() with toast
```typescript
// OLD:
alert("Success message")

// NEW:
toast.success("Success message")
```

## Pages to Update (Batch 1 - Direct API Calls)

### Cafe Pages
- [ ] cafe/stock/page.tsx
- [ ] cafe/menu/page.tsx
- [ ] cafe/member-nutrition-plans/page.tsx
- [ ] cafe/asset-checklist/page.tsx
- [ ] cafe/staff-attendance/page.tsx
- [ ] cafe/monthly-audit/page.tsx

### PT Manager Pages
- [ ] pt-manager/targets/page.tsx
- [ ] pt-manager/pt-trial/page.tsx
- [ ] pt-manager/massage/page.tsx
- [ ] pt-manager/reports/page.tsx

### Front Desk Pages
- [ ] front-desk/registrations/page.tsx
- [ ] front-desk/call-assignment/page.tsx
- [ ] front-desk/monthly-service-call/page.tsx
- [ ] front-desk/enquiries/page.tsx
- [ ] front-desk/counsellor/page.tsx

### Accountant Pages
- [ ] accountant/monthly-sales/page.tsx
- [ ] accountant/gym-checklist/page.tsx
- [ ] accountant/gym-stock/page.tsx
- [ ] accountant/leaves/page.tsx
- [ ] accountant/staff-attendance/page.tsx
- [ ] accountant/appointment-letters/page.tsx
- [ ] accountant/pt-sessions/page.tsx
- [ ] accountant/reports/page.tsx

### HRM Pages
- [ ] hrm/offer-letters/page.tsx
- [ ] hrm/appointment-letters/page.tsx
- [ ] hrm/promotions/page.tsx
- [ ] hrm/warning-letters/page.tsx
- [ ] hrm/termination-letters/page.tsx
- [ ] hrm/dashboard/page.tsx

### Back Office Pages
- [ ] back-office/thumb-attendance/page.tsx
- [ ] back-office/daily-followup-report/page.tsx
- [ ] back-office/swimming-tasks/page.tsx
- [ ] back-office/reports/page.tsx

### Maintenance Pages
- [ ] maintenance/vendors/page.tsx
- [ ] maintenance/reports/page.tsx
- [ ] maintenance/checklist/page.tsx
- [ ] maintenance/dashboard/page.tsx

### Floor Supervisor Pages
- [ ] floor-supervisor/leave-approvals/page.tsx
- [ ] floor-supervisor/trainers/page.tsx
- [ ] floor-supervisor/reports/page.tsx
- [ ] floor-supervisor/dashboard/page.tsx

### Assistant Manager Pages
- [ ] assistant-manager/members/page.tsx
- [ ] assistant-manager/staff/page.tsx
- [ ] assistant-manager/reports/page.tsx
- [ ] assistant-manager/dashboard/page.tsx

### Housekeeping Pages
- [ ] housekeeping/dashboard/page.tsx
- [ ] housekeeping/reports/page.tsx

### Other Pages
- [ ] vendors/page.tsx
- [ ] merchandise/page.tsx
- [ ] transportation/routes/page.tsx
- [ ] admin/reports/page.tsx
- [ ] admin/analytics/page.tsx
- [ ] admin/settings/page.tsx
- [ ] admin/users/page.tsx
- [ ] admin/audit-trail/page.tsx

## Status: 20 pages completed, ~70 remaining

Apply the pattern above to each page systematically.

