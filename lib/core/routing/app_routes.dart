import '../models/user_role.dart';

class AppRoutes {
  // Auth Routes
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String unauthorized = '/unauthorized';
  
  // Main App Routes
  static const String home = '/';
  
  // Dashboard Routes
  static const String adminDashboard = '/admin/dashboard';
  static const String memberDashboard = '/member/dashboard';
  static const String trainerDashboard = '/trainer/dashboard';
  static const String nutritionistDashboard = '/nutritionist/dashboard';
  static const String ptManagerDashboard = '/pt-manager/dashboard';
  static const String floorSupervisorDashboard = '/floor-supervisor/dashboard';
  static const String operationsDashboard = '/operations/dashboard';
  static const String backOfficeDashboard = '/back-office/dashboard';
  static const String accountantDashboard = '/accountant/dashboard';
  static const String maintenanceDashboard = '/maintenance/dashboard';
  static const String housekeepingDashboard = '/housekeeping/dashboard';
  static const String assistantManagerDashboard = '/assistant-manager/dashboard';
  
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
  
  // Front Desk Routes
  static const String frontDeskEnquiries = '/front-desk/enquiries';
  static const String frontDeskCallAssignment = '/front-desk/call-assignment';
  static const String frontDeskMonthlyServiceCall = '/front-desk/monthly-service-call';
  static const String frontDeskFollowUp = '/front-desk/follow-up';
  static const String frontDeskRegistrations = '/front-desk/registrations';
  static const String frontDeskPayments = '/front-desk/payments';
  static const String frontDeskClasses = '/front-desk/classes';
  static const String frontDeskReports = '/front-desk/reports';
  static const String frontDeskCounsellor = '/front-desk/counsellor';
  
  // Back Office Routes
  static const String backOfficeReports = '/back-office/reports';
  
  // Floor Supervisor Routes
  static const String floorSupervisorLeaveApprovals = '/floor-supervisor/leave-approvals';
  static const String floorSupervisorTrainers = '/floor-supervisor/trainers';
  static const String floorSupervisorReports = '/floor-supervisor/reports';
  
  // PT Manager Routes
  static const String ptManagerSessions = '/pt-manager/sessions';
  static const String ptManagerTargets = '/pt-manager/targets';
  static const String ptManagerTrial = '/pt-manager/pt-trial';
  static const String ptManagerMassage = '/pt-manager/massage';
  static const String ptManagerReports = '/pt-manager/reports';
  
  // Trainer Routes
  static const String trainerPTSessions = '/trainer/pt-sessions';
  
  // Nutritionist Routes
  static const String nutritionistAppointments = '/nutritionist/appointments';
  static const String nutritionistPendingMembers = '/nutritionist/pending-members';
  static const String nutritionistBCCounselling = '/nutritionist/bc-counselling';
  static const String nutritionistSupplements = '/nutritionist/supplements';
  static const String nutritionistShiftTimings = '/nutritionist/shift-timings';
  static const String nutritionistMemberAssignment = '/nutritionist/member-assignment';
  static const String nutritionistFollowUpTracking = '/nutritionist/follow-up-tracking';
  static const String nutritionistReports = '/nutritionist/reports';
  
  // Cafe Routes
  static const String cafeMenu = '/cafe/menu';
  static const String cafeOrders = '/cafe/orders';
  static const String cafeStaffAttendance = '/cafe/staff-attendance';
  static const String cafeStock = '/cafe/stock';
  static const String cafeAssetChecklist = '/cafe/asset-checklist';
  static const String cafeMonthlyAudit = '/cafe/monthly-audit';
  static const String cafeMemberNutritionPlans = '/cafe/member-nutrition-plans';
  
  // Maintenance Routes
  static const String maintenanceVendors = '/maintenance/vendors';
  static const String maintenanceChecklist = '/maintenance/checklist';
  static const String maintenanceReports = '/maintenance/reports';
  
  // Housekeeping Routes
  static const String housekeepingReports = '/housekeeping/reports';
  
  // Assistant Manager Routes
  static const String assistantManagerMembers = '/assistant-manager/members';
  static const String assistantManagerStaff = '/assistant-manager/staff';
  static const String assistantManagerReports = '/assistant-manager/reports';
  
  // HRM Routes
  static const String hrmDashboard = '/hrm/dashboard';
  static const String hrmOfferLetters = '/hrm/offer-letters';
  static const String hrmAppointmentLetters = '/hrm/appointment-letters';
  static const String hrmPromotions = '/hrm/promotions';
  static const String hrmWarningLetters = '/hrm/warning-letters';
  static const String hrmTerminationLetters = '/hrm/termination-letters';
  static const String hrmSalary = '/hrm/salary';
  
  // Operations Routes
  static const String operationsStaff = '/operations/staff';
  static const String operationsReports = '/operations/reports';
  
  // Common Routes
  static const String vendors = '/vendors';
  static const String merchandise = '/merchandise';
  static const String transportationRoutes = '/transportation/routes';
  
  // Helper to get initial route based on user role
  static String getInitialRoute(UserRole role) {
    switch (role) {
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
      case UserRole.operations:
        return operationsDashboard;
      case UserRole.backOffice:
        return backOfficeDashboard;
      case UserRole.accountant:
        return accountantDashboard;
      case UserRole.maintenance:
        return maintenanceDashboard;
      case UserRole.housekeeping:
        return housekeepingDashboard;
      case UserRole.assistantManager:
        return assistantManagerDashboard;
      case UserRole.member:
      default:
        return memberDashboard;
    }
  }
}
