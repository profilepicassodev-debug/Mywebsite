# Real-Time Updates Implementation Plan

## Overview
Adding real-time auto-refresh (10-second polling) to all data-fetching pages across web and mobile apps.

## Web (Next.js) Implementation

### Pattern:
1. Replace `useEffect` + manual `fetchData` with `useRealtimeQuery` hook
2. Keep all existing data transformation, error handling, and filtering logic
3. Add debouncing for search inputs
4. Use React Query's cache invalidation for mutations

### Pages to Update:
- ✅ Enquiries page (already done)
- ⏳ Payments page
- ⏳ Members page  
- ⏳ All dashboard pages
- ⏳ All list pages

### Key Files:
- `admin-panel/src/hooks/useRealtimeQuery.ts` - Reusable hook
- `admin-panel/src/hooks/useDebounce.ts` - Debounce utility
- `admin-panel/src/components/providers.tsx` - QueryClient config

## Flutter Implementation

### Pattern:
1. Use `RealtimeRefreshMixin` for StatefulWidgets
2. Override `fetchData()` method
3. Call `startAutoRefresh()` in `initState()`
4. Mixin handles timer and cleanup automatically

### Key Files:
- `lib/core/utils/realtime_refresh_mixin.dart` - Reusable mixin

### Pages to Update:
- ⏳ All dashboard pages
- ⏳ All list pages (payments, members, enquiries, etc.)

## Safety Measures:
1. ✅ Preserve all existing error handling
2. ✅ Preserve all data transformation logic
3. ✅ Preserve all filtering and search functionality
4. ✅ Add proper cleanup in Flutter (dispose)
5. ✅ Handle authentication state properly
6. ✅ Maintain backward compatibility

## Testing Checklist:
- [ ] Data loads correctly on page mount
- [ ] Auto-refresh works (updates every 10 seconds)
- [ ] Search/filtering still works
- [ ] Mutations (create/update/delete) trigger refresh
- [ ] Error handling still works
- [ ] No memory leaks (Flutter timers cleaned up)
- [ ] Performance is acceptable

