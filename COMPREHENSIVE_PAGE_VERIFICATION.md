# Comprehensive Page Verification - All Flows

## Status: IN PROGRESS

This document tracks the verification of ALL pages across ALL user roles to ensure:
1. ✅ Database connections (location_id columns, indexes)
2. ✅ Backend APIs (auto-set location_id, filter by location)
3. ✅ Frontend implementations (location filtering, glassmorphism UI)
4. ✅ Form submissions (include location_id)

---

## ✅ COMPLETED FLOWS

### 1. Superadmin Flow
- **Status:** ✅ Complete
- **Pages:** All 32 pages verified
- **Database:** ✅ All tables have location_id
- **Backend:** ✅ All endpoints filter by location
- **Frontend:** ✅ All pages have location filtering

### 2. Admin (Location-Specific) Flow
- **Status:** ✅ Complete
- **Pages:** All pages verified
- **Database:** ✅ All tables have location_id
- **Backend:** ✅ All endpoints filter by location
- **Frontend:** ✅ All pages have location filtering

### 3. Front-Desk Flow
- **Status:** 🔄 In Progress (9/25 pages remaining)
- **Completed Pages:**
  - ✅ Dashboard
  - ✅ Enquiries
  - ✅ Attendance
  - ✅ Payments
  - ✅ Membership Expiry
  - ✅ Classes
  - ✅ Birthday Wishes
  - ✅ Buddy Referrals
  - ✅ New Member Checklist
  - ✅ Thank You Messages
  - ✅ Call Assignment
  - ✅ Monthly Service Call
  - ✅ Service Calls (just fixed)
- **Remaining Pages:**
  - ⏳ Follow-up
  - ⏳ Reports
  - ⏳ Counsellor
  - ⏳ Membership Accessories
  - ⏳ BC & Nutrition Appointment
  - ⏳ Buddy Referral Extension
  - ⏳ Phone Enquiry Process
  - ⏳ Workout Card
  - ⏳ Registrations (new)

### 4. Accountant Flow
- **Status:** ✅ Complete
- **Pages:** All 15 pages verified
- **Database:** ✅ All tables have location_id
- **Backend:** ✅ All endpoints filter by location
- **Frontend:** ✅ All pages have location filtering

### 5. Cafe Flow
- **Status:** ✅ Complete
- **Pages:** All 9 pages verified
- **Database:** ✅ All tables have location_id
- **Backend:** ✅ All endpoints filter by location
- **Frontend:** ✅ All pages have location filtering

### 6. Operations Flow
- **Status:** ✅ Complete
- **Pages:** All 9 pages verified
- **Database:** ✅ All tables have location_id
- **Backend:** ✅ All endpoints filter by location
- **Frontend:** ✅ All pages have location filtering

### 7. Back-Office Flow
- **Status:** ✅ Complete
- **Pages:** All 7 pages verified
- **Database:** ✅ All tables have location_id
- **Backend:** ✅ All endpoints filter by location
- **Frontend:** ✅ All pages have location filtering

### 8. Nutritionist Flow
- **Status:** ✅ Complete
- **Pages:** All 17 pages verified
- **Database:** ✅ All tables have location_id
- **Backend:** ✅ All endpoints filter by location
- **Frontend:** ✅ All pages have location filtering

### 9. HRM Flow
- **Status:** ✅ Complete
- **Pages:** All 9 pages verified
- **Database:** ✅ All tables have location_id
- **Backend:** ✅ All endpoints filter by location
- **Frontend:** ✅ All pages have location filtering

---

## ⏳ REMAINING FLOWS TO VERIFY

### 10. Front-Desk Remaining Pages (9 pages)
- [ ] Follow-up (`/front-desk/follow-up`)
- [ ] Reports (`/front-desk/reports`)
- [ ] Counsellor (`/front-desk/counsellor`)
- [ ] Membership Accessories (`/front-desk/membership-accessories`)
- [ ] BC & Nutrition Appointment (`/front-desk/bc-nutrition-appointment`)
- [ ] Buddy Referral Extension (`/front-desk/buddy-referral-extension`)
- [ ] Phone Enquiry Process (`/front-desk/phone-enquiry-process`)
- [ ] Workout Card (`/front-desk/workout-card`)
- [ ] Registrations New (`/front-desk/registrations/new`)

### 11. PT Manager Flow
- [ ] Dashboard (`/pt-manager/dashboard`)
- [ ] Sessions (`/pt-manager/sessions`)
- [ ] Targets (`/pt-manager/targets`)
- [ ] PT Trial (`/pt-manager/pt-trial`)
- [ ] Massage Pages (6 pages):
  - [ ] Massage Dashboard (`/pt-manager/massage`)
  - [ ] Therapist Profiles (`/pt-manager/massage/therapist-profiles`)
  - [ ] Appointment Sheet (`/pt-manager/massage/appointment-sheet`)
  - [ ] Massage Checklist (`/pt-manager/massage/checklist`)
  - [ ] Massage Stock (`/pt-manager/massage/stock`)
  - [ ] Massage Reports (`/pt-manager/massage/reports`)
- [ ] Reports (`/pt-manager/reports`)

### 12. Trainer Flow
- [ ] Dashboard (`/trainer/dashboard`)
- [ ] PT Sessions (`/trainer/pt-sessions`)
- [ ] Profile (`/trainer/profile`)
- [ ] Public Profile (`/trainer/public-profile`)

### 13. Floor Supervisor Flow
- [ ] Dashboard (`/floor-supervisor/dashboard`)
- [ ] Leave Approvals (`/floor-supervisor/leave-approvals`)
- [ ] Trainers (`/floor-supervisor/trainers`)
- [ ] Rules & Regulations (`/floor-supervisor/rules-regulations`)
- [ ] PT Targets (`/floor-supervisor/pt-targets`)
- [ ] Reports (`/floor-supervisor/reports`)

### 14. Assistant Manager Flow
- [ ] Dashboard (`/assistant-manager/dashboard`)
- [ ] Members (`/assistant-manager/members`)
- [ ] Staff (`/assistant-manager/staff`)
- [ ] Reports (`/assistant-manager/reports`)

### 15. Housekeeping Flow
- [ ] Dashboard (`/housekeeping/dashboard`)
- [ ] Reports (`/housekeeping/reports`)

### 16. Studio Manager Flow
- [ ] Dashboard (`/studio/dashboard`)
- [ ] Classes (`/studio/classes`)
- [ ] Bookings (`/studio/bookings`)
- [ ] Instructors (`/studio/instructors`)
- [ ] Equipment (`/studio/equipment`)
- [ ] Checklists (`/studio/checklists`)
- [ ] Reports (`/studio/reports`)

---

## 📋 Verification Checklist for Each Page

For each page, verify:

### Database
- [ ] Table has `location_id` column
- [ ] Index exists on `location_id`
- [ ] Foreign key constraint to `locations` table

### Backend
- [ ] GET endpoint filters by `location_id` (for non-superadmins)
- [ ] CREATE endpoint auto-sets `location_id` from user context
- [ ] UPDATE endpoint checks location access
- [ ] DELETE endpoint checks location access

### Frontend
- [ ] Imports `useLocation` hook
- [ ] Passes `location_id` to API calls
- [ ] Displays location name in header
- [ ] Uses glassmorphism UI (gray-900/gray-600 for text)
- [ ] Form submissions include `location_id`
- [ ] Client-side filtering as fallback
- [ ] `eslint-disable-next-line react-hooks/exhaustive-deps` where needed

### API Service
- [ ] Method accepts `location_id` parameter
- [ ] Endpoint path matches backend

---

## 🎯 Next Steps

1. **Fix remaining Front-Desk pages** (9 pages)
2. **Verify PT Manager flow** (10 pages)
3. **Verify Trainer flow** (4 pages)
4. **Verify Floor Supervisor flow** (6 pages)
5. **Verify Assistant Manager flow** (4 pages)
6. **Verify Housekeeping flow** (2 pages)
7. **Verify Studio Manager flow** (7 pages)

**Total Remaining:** ~42 pages

