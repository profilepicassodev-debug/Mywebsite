# Frontend Comprehensive Update Plan

## Status: In Progress

### ✅ Completed
1. Created comprehensive API service layer (`admin-panel/src/lib/services/api.service.ts`)
2. Implemented glassmorphism design system (`admin-panel/src/styles/glassmorphism.css`)
3. Updated global styles with animated gradient background
4. Updated dashboard layout with glassmorphism UI
5. Started replacing mock data in members page

### 🔄 In Progress
1. Replacing mock data with API calls across all pages (38 files identified)
2. Updating UI components with glassmorphism effects

### 📋 Remaining Tasks

#### High Priority - Core Pages
- [ ] `admin-panel/src/app/admin/members/page.tsx` - ✅ Started
- [ ] `admin-panel/src/app/admin/payments/page.tsx`
- [ ] `admin-panel/src/app/admin/enquiries/page.tsx`
- [ ] `admin-panel/src/app/admin/classes/page.tsx`
- [ ] `admin-panel/src/app/admin/equipment/page.tsx`
- [ ] `admin-panel/src/app/admin/staff/page.tsx`
- [ ] `admin-panel/src/app/admin/attendance/page.tsx`
- [ ] `admin-panel/src/app/admin/membership-plans/page.tsx`
- [ ] `admin-panel/src/app/admin/workout-plans/page.tsx`
- [ ] `admin-panel/src/app/admin/nutrition-plans/page.tsx`

#### Medium Priority - Role-Specific Pages
- [ ] `admin-panel/src/app/nutritionist/appointments/page.tsx`
- [ ] `admin-panel/src/app/cafe/orders/page.tsx`
- [ ] `admin-panel/src/app/pt-manager/sessions/page.tsx`
- [ ] `admin-panel/src/app/front-desk/registrations/page.tsx`
- [ ] `admin-panel/src/app/accountant/*` pages
- [ ] `admin-panel/src/app/hrm/*` pages
- [ ] `admin-panel/src/app/maintenance/*` pages

#### UI/UX Enhancements
- [ ] Update all card components with glassmorphism
- [ ] Update all table components with glass styling
- [ ] Update all form inputs with glass styling
- [ ] Update all buttons with glass effects
- [ ] Add loading states with shimmer effects
- [ ] Add error states with glass modals
- [ ] Update dashboard components with glass stat cards

#### Flutter App Review
- [ ] Review Flutter app for missing features
- [ ] Check for mock data in Flutter
- [ ] Ensure all API calls are dynamic
- [ ] Update Flutter UI to match web design

## Implementation Strategy

### Phase 1: API Integration (Current)
1. Replace all `mockData` with API calls
2. Add proper error handling
3. Add loading states
4. Add toast notifications

### Phase 2: UI Enhancement
1. Apply glassmorphism to all components
2. Update color schemes
3. Add animations
4. Improve responsiveness

### Phase 3: Testing & Polish
1. Test all API integrations
2. Fix any errors
3. Optimize performance
4. Final UI polish

## Files to Update

### Pages with Mock Data (38 files)
1. admin/members/page.tsx ✅
2. admin/payments/page.tsx
3. admin/enquiries/page.tsx
4. admin/classes/page.tsx
5. admin/equipment/page.tsx
6. admin/attendance/page.tsx
7. admin/membership-plans/page.tsx
8. admin/workout-plans/page.tsx
9. admin/nutrition-plans/page.tsx
10. admin/front-desk/page.tsx
11. nutritionist/appointments/page.tsx
12. cafe/orders/page.tsx
13. trainer/pt-sessions/page.tsx
14. front-desk/registrations/page.tsx
15. front-desk/follow-up/page.tsx
16. floor-supervisor/leave-approvals/page.tsx
17. accountant/gym-stock/page.tsx
18. accountant/gym-checklist/page.tsx
19. cafe/member-nutrition-plans/page.tsx
20. cafe/asset-checklist/page.tsx
21. cafe/stock/page.tsx
22. nutritionist/member-assignment/page.tsx
23. nutritionist/bc-counselling/page.tsx
24. pt-manager/massage/page.tsx
25. maintenance/checklist/page.tsx
26. assistant-manager/staff/page.tsx
27. assistant-manager/members/page.tsx
28. admin/audit-trail/page.tsx
29. (admin)/payments/page.tsx
30. (admin)/staff/page.tsx
31. (admin)/members/page.tsx
32. register/page.tsx
33. admin/members/new/page.tsx
34. front-desk/registrations/new/page.tsx
35. api/staff/route.ts
36. api/staff/route-jwt.ts
37. api/auth/refresh/route.ts
38. login/page.tsx

## Notes
- All API calls should use the service layer (`api.service.ts`)
- All UI components should use glassmorphism classes
- Error handling should be consistent across all pages
- Loading states should use shimmer effects
- Toast notifications for all user actions

