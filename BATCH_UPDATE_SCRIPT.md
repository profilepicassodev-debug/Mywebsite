# Batch Update Script for Remaining Pages

## Quick Update Pattern

For each page with mock data, apply this pattern:

### 1. Add Imports
```typescript
import { toast } from "sonner"
import { [module]Api } from "@/lib/services/api.service"
```

### 2. Replace Mock Data Loading
```typescript
// Find: const mockData = [...] or useEffect with mock data
// Replace with:
const fetchData = async () => {
  setIsLoading(true)
  try {
    const response = await [module]Api.getAll({ params })
    const data = Array.isArray(response.data) ? response.data : response
    setData(data.map((item: any) => ({
      // Map API fields to component interface
    })))
  } catch (error: any) {
    toast.error(error?.response?.data?.message || 'Failed to fetch')
    setData([])
  } finally {
    setIsLoading(false)
  }
}
```

### 3. Update CRUD Operations
```typescript
// Create: await [module]Api.create(data)
// Update: await [module]Api.update(id, data)
// Delete: await [module]Api.delete(id)
```

## Remaining Pages to Update

### Admin Pages (3 remaining)
- [ ] admin/reports/page.tsx
- [ ] admin/analytics/page.tsx
- [ ] admin/settings/page.tsx
- [ ] admin/audit-trail/page.tsx
- [ ] admin/users/page.tsx

### Role-Specific Pages (50+ remaining)
- [ ] nutritionist/member-assignment/page.tsx
- [ ] nutritionist/shift-timings/page.tsx
- [ ] nutritionist/follow-up-tracking/page.tsx
- [ ] nutritionist/supplements/page.tsx
- [ ] nutritionist/bc-counselling/page.tsx
- [ ] nutritionist/pending-members/page.tsx
- [ ] nutritionist/reports/page.tsx
- [ ] cafe/menu/page.tsx
- [ ] cafe/stock/page.tsx
- [ ] cafe/staff-attendance/page.tsx
- [ ] cafe/member-nutrition-plans/page.tsx
- [ ] cafe/monthly-audit/page.tsx
- [ ] cafe/asset-checklist/page.tsx
- [ ] pt-manager/sessions/page.tsx
- [ ] pt-manager/targets/page.tsx
- [ ] pt-manager/pt-trial/page.tsx
- [ ] pt-manager/massage/page.tsx
- [ ] pt-manager/reports/page.tsx
- [ ] front-desk/registrations/page.tsx
- [ ] front-desk/call-assignment/page.tsx
- [ ] front-desk/monthly-service-call/page.tsx
- [ ] front-desk/enquiries/page.tsx
- [ ] front-desk/counsellor/page.tsx
- [ ] accountant/* (9 pages)
- [ ] hrm/* (7 pages)
- [ ] maintenance/* (4 pages)
- [ ] back-office/* (4 pages)
- [ ] floor-supervisor/* (4 pages)
- [ ] assistant-manager/* (4 pages)
- [ ] housekeeping/* (3 pages)
- [ ] Other pages (vendors, merchandise, transportation, etc.)

## Status: 13 pages completed, ~90 remaining

