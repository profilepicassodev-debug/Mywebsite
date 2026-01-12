import '../models/user_role.dart';

class AppRoutes {
  // Auth Routes
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String changePasswordFirstLogin = '/change-password-first-login';
  static const String unauthorized = '/unauthorized';
  
  // Main App Routes
  static const String home = '/';
  
  // Dashboard Routes
  static const String adminDashboard = '/admin/dashboard';
  static const String superadminDashboard = '/admin/superadmin-dashboard';
  static const String memberDashboard = '/member/dashboard';
  static const String frontDeskDashboard = '/front-desk/dashboard';
  static const String cafeDashboard = '/cafe/dashboard';
  
  // Member Routes (Mobile-Only Feature)
  static const String memberAttendance = '/member/attendance';
  static const String memberWorkouts = '/member/workouts';
  static const String memberMembership = '/member/membership';
  static const String memberDietPlans = '/member/diet-plans';
  static const String memberBookings = '/member/bookings';
  static const String memberBilling = '/member/billing';
  static const String memberTrainingPlan = '/member/training-plan-view';
  static const String memberHelpCenter = '/member/help-center';
  static const String memberWorkoutCardDetail = '/member/workout-card-detail';
  static const String memberBookingDetail = '/member/booking-detail';
  static const String memberPaymentDetail = '/member/payment-detail';
  static const String memberStore = '/member/store';
  static const String memberCafe = '/member/cafe';
  static const String memberCafeProductDetail = '/member/cafe/product-detail';
  static const String memberSpiviDetail = '/member/spivi-detail';
  static const String editProfile = '/profile/edit';
  static const String trainerDashboard = '/trainer/dashboard';
  static const String nutritionistDashboard = '/nutritionist/dashboard';
  static const String ptManagerDashboard = '/pt-manager/dashboard';
  static const String floorSupervisorDashboard = '/floor-supervisor/dashboard';
  static const String backOfficeDashboard = '/back-office/dashboard';
  static const String accountantDashboard = '/accountant/dashboard';
  
  // Other Routes
  static const String profile = '/profile';
  static const String settings = '/settings';
  
  // Admin Routes
  static const String adminUsers = '/admin/users';
  static const String adminMembers = '/admin/members';
  static const String adminStaff = '/admin/staff';
  static const String adminPayments = '/admin/payments';
  static const String adminReports = '/admin/reports';
  static const String adminAuditTrail = '/admin/audit-trail';
  static const String adminSettings = '/admin/settings';
  static const String adminLocations = '/admin/locations';
  static const String adminMembershipPlans = '/admin/membership-plans';
  static const String adminEquipment = '/admin/equipment';
  static const String adminAnnouncements = '/admin/announcements';
  static const String adminClasses = '/admin/classes';
  static const String adminEnquiries = '/admin/enquiries';
  
  // Additional Admin Routes
  static const String adminAttendance = '/admin/attendance';
  static const String adminClassesSchedule = '/admin/classes/schedule';
  static const String adminMembershipFreeze = '/admin/membership-freeze';
  static const String adminNutritionPlans = '/admin/nutrition-plans';
  static const String adminWorkoutPlans = '/admin/workout-plans';
  static const String adminAnalytics = '/admin/analytics';
  static const String adminReportsAttendance = '/admin/reports/attendance';
  static const String adminReportsFinancial = '/admin/reports/financial';
  static const String adminReportsMembership = '/admin/reports/membership';
  static const String adminSettingsGeneral = '/admin/settings/general';
  static const String adminSettingsEmail = '/admin/settings/email';
  static const String adminSettingsIntegrations = '/admin/settings/integrations';
  static const String adminInBody = '/admin/inbody';
  static const String adminEssl = '/admin/essl';
  static const String memberInBodyReports = '/member/inbody-reports';
  
  // Accountant Routes
  static const String accountantPTSessions = '/accountant/pt-sessions';
  static const String accountantStaffAttendance = '/accountant/staff-attendance';
  static const String accountantAppointmentLetters = '/accountant/appointment-letters';
  static const String accountantLeaves = '/accountant/leaves';
  static const String accountantGymChecklist = '/accountant/gym-checklist';
  static const String accountantGymStock = '/accountant/gym-stock';
  static const String accountantCashHandover = '/accountant/cash-handover';
  static const String accountantMonthlySales = '/accountant/monthly-sales';
  static const String accountantReports = '/accountant/reports';
  static const String accountantSalesTracking = '/accountant/sales-tracking';
  static const String accountantDepartmentSalesReport = '/accountant/department-sales-report';
  static const String accountantGymExpenses = '/accountant/gym-expenses';
  static const String accountantPTSlotSheet = '/accountant/pt-slot-sheet';
  static const String accountantMerchandising = '/accountant/merchandising';
  static const String accountantSalarySheet = '/accountant/salary-sheet';
  static const String accountantMonthlySalesSheet = '/accountant/monthly-sales-sheet';
  static const String accountantAnnualSales = '/accountant/annual-sales';
  
  // Front Desk Routes
  static const String frontDeskEnquiries = '/front-desk/enquiries';
  static const String frontDeskServiceCalls = '/front-desk/service-calls';
  static const String frontDeskCallAssignment = '/front-desk/call-assignment';
  static const String frontDeskMonthlyServiceCall = '/front-desk/monthly-service-call';
  static const String frontDeskFollowUp = '/front-desk/follow-up';
  static const String frontDeskRegistrations = '/front-desk/registrations';
  static const String frontDeskRegistrationNew = '/front-desk/registration/new';
  static const String frontDeskPayments = '/front-desk/payments';
  static const String frontDeskClasses = '/front-desk/classes';
  static const String frontDeskReports = '/front-desk/reports';
  static const String frontDeskCounsellor = '/front-desk/counsellor';
  static const String frontDeskAttendance = '/front-desk/attendance';
  static const String frontDeskBookings = '/front-desk/bookings';
  static const String frontDeskOfficialEnquiry = '/front-desk/official-enquiry';
  static const String frontDeskBirthdayWishes = '/front-desk/birthday-wishes';
  static const String frontDeskBuddyReferrals = '/front-desk/buddy-referrals';
  static const String frontDeskBuddyReferralExtension = '/front-desk/buddy-referral-extension';
  static const String frontDeskMembershipExpiry = '/front-desk/membership-expiry';
  static const String frontDeskMembershipAccessories = '/front-desk/membership-accessories';
  static const String frontDeskNewMemberChecklist = '/front-desk/new-member-checklist';
  static const String frontDeskWorkoutCard = '/front-desk/workout-card';
  static const String frontDeskBCNutritionAppointment = '/front-desk/bc-nutrition-appointment';
  static const String frontDeskPhoneEnquiryProcess = '/front-desk/phone-enquiry-process';
  static const String frontDeskThankYouMessage = '/front-desk/thank-you-message';
  
  // Back Office Routes
  static const String backOfficeReports = '/back-office/reports';
  static const String backOfficeAbsentFollowup = '/back-office/absent-followup';
  static const String backOfficeBirthdayWishes = '/back-office/birthday-wishes';
  
  // Floor Supervisor Routes (Mobile-only)
  static const String floorSupervisorTrainersDuty = '/floor-supervisor/trainers-duty';
  static const String floorSupervisorTargets = '/floor-supervisor/targets';
  static const String floorSupervisorCardPlans = '/floor-supervisor/card-plans';
  
  // PT Manager Routes
  static const String ptManagerProfile = '/pt-manager/profile';
  static const String ptManagerSessions = '/pt-manager/sessions';
  static const String ptManagerTargets = '/pt-manager/targets';
  static const String ptManagerTrial = '/pt-manager/pt-trial';
  static const String ptManagerMassage = '/pt-manager/massage';
  static const String ptManagerReports = '/pt-manager/reports';
  static const String ptManagerLeaveApprovals = '/pt-manager/leave-approvals';
  static const String ptManagerMassageAppointmentSheet = '/pt-manager/massage/appointment-sheet';
  static const String ptManagerMassageChecklist = '/pt-manager/massage/checklist';
  static const String ptManagerMassageMaterialRequisition = '/pt-manager/massage/material-requisition';
  static const String ptManagerMassageStock = '/pt-manager/massage/stock';
  static const String ptManagerTherapistProfiles = '/pt-manager/massage/therapist-profiles';
  
  // Trainer Routes
  static const String trainerPTSessions = '/trainer/pt-sessions';
  static const String trainerAssignedMembers = '/trainer/assigned-members';
  static const String trainerTrainingPlanBuilder = '/trainer/training-plan-builder';
  static const String trainerSlotAllocation = '/trainer/slot-allocation';
  static const String trainerMemberMedicalView = '/trainer/member-medical-view';
  
  // Nutritionist Routes
  static const String nutritionistAppointments = '/nutritionist/appointments';
  static const String nutritionistPendingMembers = '/nutritionist/pending-members';
  static const String nutritionistBCCounselling = '/nutritionist/bc-counselling';
  static const String nutritionistSupplements = '/nutritionist/supplements';
  static const String nutritionistShiftTimings = '/nutritionist/shift-timings';
  static const String nutritionistMemberAssignment = '/nutritionist/member-assignment';
  static const String nutritionistFollowUpTracking = '/nutritionist/follow-up-tracking';
  static const String nutritionistReports = '/nutritionist/reports';
  static const String nutritionistBCReports = '/nutritionist/bc-reports';
  static const String nutritionistBCChecklist = '/nutritionist/bc-checklist';
  static const String nutritionistBirthdayWishes = '/nutritionist/birthday-wishes';
  static const String nutritionistFollowUpCalls = '/nutritionist/follow-up-calls';
  static const String nutritionistManagerApproval = '/nutritionist/manager-approval';
  static const String nutritionistNonMemberBC = '/nutritionist/non-member-bc';
  static const String nutritionistPaidNutritionPlan = '/nutritionist/paid-nutrition-plan';
  static const String nutritionistPlanNotifications = '/nutritionist/plan-notifications';
  static const String nutritionistResultSheet = '/nutritionist/result-sheet';
  static const String nutritionistSupplementOrders = '/nutritionist/supplement-orders';
  
  // Cafe Routes
  static const String cafeMenu = '/cafe/menu';
  static const String cafeOrders = '/cafe/orders';
  static const String cafeStaffAttendance = '/cafe/staff-attendance';
  static const String cafeStock = '/cafe/stock';
  static const String cafeSettings = '/cafe/settings';
  static const String cafeAssetChecklist = '/cafe/asset-checklist';
  static const String cafeMemberNutritionPlans = '/cafe/member-nutrition-plans';
  static const String cafeBirthdayWishes = '/cafe/birthday-wishes';
  static const String cafeFollowUps = '/cafe/follow-ups';
  static const String cafeReports = '/cafe/reports';
  static const String cafeDietQueue = '/cafe/diet-queue';
  static const String cafeMealServed = '/cafe/meal-served';
  
  // Maintenance Routes - REMOVED (not in web)
  // Housekeeping Routes - REMOVED (not in web)
  // Assistant Manager Routes - REMOVED (not in web)
  
  // HRM Routes
  static const String hrmDashboard = '/hrm/dashboard';
  static const String hrmOfferLetters = '/hrm/offer-letters';
  static const String hrmAppointmentLetters = '/hrm/appointment-letters';
  static const String hrmPromotions = '/hrm/promotions';
  static const String hrmWarningLetters = '/hrm/warning-letters';
  static const String hrmTerminationLetters = '/hrm/termination-letters';
  static const String hrmSalary = '/hrm/salary';
  static const String hrmStaffOnboarding = '/hrm/staff-onboarding';
  static const String hrmNotices = '/hrm/notices';
  
  
  // Profile & Help Routes
  static const String helpCenter = '/help-center';
  static const String aboutGym = '/about-gym';
  static const String privacyPolicy = '/privacy-policy';
  static const String termsConditions = '/terms-conditions';
  
  // Common Routes - REMOVED (not used in mobile app)
  
  // Helper to get initial route based on user role
  static String getInitialRoute(UserRole role) {
    switch (role) {
      case UserRole.superadmin:
        return superadminDashboard; // Superadmin uses superadmin dashboard
      case UserRole.admin:
        return adminDashboard;
      case UserRole.trainer:
        return trainerDashboard;
      case UserRole.nutritionist:
        return nutritionistDashboard;
      case UserRole.ptManager:
        return ptManagerDashboard;
      case UserRole.floorSupervisor:
        return floorSupervisorDashboard;
      case UserRole.backOffice:
        return backOfficeDashboard;
      case UserRole.accountant:
        return accountantDashboard;
      case UserRole.frontDesk:
        return frontDeskDashboard;
      case UserRole.caffe:
        return cafeDashboard;
      case UserRole.member:
        return memberDashboard;
      default:
        return memberDashboard;
    }
  }
}
