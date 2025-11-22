import 'package:get/get.dart';
import 'package:thexl_gym/features/auth/presentation/pages/login_page.dart';
import 'package:thexl_gym/features/auth/presentation/pages/register_page.dart';
import 'package:thexl_gym/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:thexl_gym/features/auth/presentation/pages/mpin_setup_page.dart';
import 'package:thexl_gym/features/auth/presentation/pages/mpin_login_page.dart';
import 'package:thexl_gym/core/middleware/auth_middleware.dart';
import 'package:thexl_gym/core/routing/app_routes.dart';
import 'package:thexl_gym/core/models/user_role.dart';

// Dashboard Pages
import 'package:thexl_gym/features/dashboard/presentation/pages/admin_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/member_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/trainer_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/nutritionist_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/pt_manager_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/floor_supervisor_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/operations_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/back_office_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/accountant_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/maintenance_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/housekeeping_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/assistant_manager_dashboard_page.dart';

// Common Pages
import 'package:thexl_gym/features/profile/presentation/pages/profile_page.dart';
import 'package:thexl_gym/features/settings/presentation/pages/settings_page.dart';

// Admin Pages
import 'package:thexl_gym/features/admin/presentation/pages/users_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/members_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/staff_management_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/payments_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/reports_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/audit_trail_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/settings_page.dart';

// Accountant Pages
import 'package:thexl_gym/features/accountant/presentation/pages/pt_sessions_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/staff_attendance_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/appointment_letters_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/leaves_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/gym_checklist_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/gym_stock_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/cash_handover_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/monthly_sales_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/reports_page.dart';

// Front Desk Pages
import 'package:thexl_gym/features/front_desk/presentation/pages/enquiries_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/call_assignment_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/monthly_service_call_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/follow_up_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/registrations_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/payments_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/classes_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/reports_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/counsellor_page.dart';

// Back Office Pages
import 'package:thexl_gym/features/back_office/presentation/pages/reports_page.dart';

// Floor Supervisor Pages
import 'package:thexl_gym/features/floor_supervisor/presentation/pages/leave_approvals_page.dart';
import 'package:thexl_gym/features/floor_supervisor/presentation/pages/trainers_page.dart';
import 'package:thexl_gym/features/floor_supervisor/presentation/pages/reports_page.dart';

// PT Manager Pages
import 'package:thexl_gym/features/pt_manager/presentation/pages/sessions_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/targets_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/pt_trial_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/massage_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/reports_page.dart';

// Trainer Pages
import 'package:thexl_gym/features/trainer/presentation/pages/pt_sessions_page.dart';

// Nutritionist Pages
import 'package:thexl_gym/features/nutritionist/presentation/pages/appointments_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/pending_members_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/bc_counselling_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/supplements_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/shift_timings_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/member_assignment_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/follow_up_tracking_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/reports_page.dart';

// Cafe Pages
import 'package:thexl_gym/features/cafe/presentation/pages/menu_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/orders_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/staff_attendance_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/stock_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/asset_checklist_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/monthly_audit_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/member_nutrition_plans_page.dart';

// Maintenance Pages
import 'package:thexl_gym/features/maintenance/presentation/pages/vendors_page.dart';
import 'package:thexl_gym/features/maintenance/presentation/pages/checklist_page.dart';
import 'package:thexl_gym/features/maintenance/presentation/pages/reports_page.dart';

// Housekeeping Pages
import 'package:thexl_gym/features/housekeeping/presentation/pages/reports_page.dart';

// Assistant Manager Pages
import 'package:thexl_gym/features/assistant_manager/presentation/pages/members_page.dart';
import 'package:thexl_gym/features/assistant_manager/presentation/pages/staff_page.dart';
import 'package:thexl_gym/features/assistant_manager/presentation/pages/reports_page.dart';

// HRM Pages
import 'package:thexl_gym/features/hrm/presentation/pages/dashboard_page.dart';
import 'package:thexl_gym/features/hrm/presentation/pages/offer_letters_page.dart';
import 'package:thexl_gym/features/hrm/presentation/pages/appointment_letters_page.dart';
import 'package:thexl_gym/features/hrm/presentation/pages/promotions_page.dart';
import 'package:thexl_gym/features/hrm/presentation/pages/warning_letters_page.dart';
import 'package:thexl_gym/features/hrm/presentation/pages/termination_letters_page.dart';
import 'package:thexl_gym/features/hrm/presentation/pages/salary_page.dart';

// Operations Pages
import 'package:thexl_gym/features/operations/presentation/pages/staff_page.dart';
import 'package:thexl_gym/features/operations/presentation/pages/reports_page.dart';

// Common Feature Pages
import 'package:thexl_gym/features/common/presentation/pages/vendors_page.dart';
import 'package:thexl_gym/features/common/presentation/pages/merchandise_page.dart';
import 'package:thexl_gym/features/common/presentation/pages/transportation_routes_page.dart';

class AppPages {
  static final List<GetPage> routes = [
    // Auth Routes
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordPage(),
    ),
    GetPage(
      name: '/mpin-setup',
      page: () => const MPINSetupPage(),
    ),
    GetPage(
      name: '/mpin-login',
      page: () => const MPINLoginPage(),
    ),
    
    // Dashboard Routes
    GetPage(
      name: AppRoutes.adminDashboard,
      page: () => const AdminDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.admin)],
    ),
    GetPage(
      name: AppRoutes.memberDashboard,
      page: () => const MemberDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.trainerDashboard,
      page: () => const TrainerDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.trainer)],
    ),
    GetPage(
      name: AppRoutes.nutritionistDashboard,
      page: () => const NutritionistDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.ptManagerDashboard,
      page: () => const PTManagerDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.ptManager)],
    ),
    GetPage(
      name: AppRoutes.floorSupervisorDashboard,
      page: () => const FloorSupervisorDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.floorSupervisor)],
    ),
    GetPage(
      name: AppRoutes.operationsDashboard,
      page: () => const OperationsDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.operations)],
    ),
    GetPage(
      name: AppRoutes.backOfficeDashboard,
      page: () => const BackOfficeDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.backOffice)],
    ),
    GetPage(
      name: AppRoutes.accountantDashboard,
      page: () => const AccountantDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.maintenanceDashboard,
      page: () => const MaintenanceDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.maintenance)],
    ),
    GetPage(
      name: AppRoutes.housekeepingDashboard,
      page: () => const HousekeepingDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.housekeeping)],
    ),
    GetPage(
      name: AppRoutes.assistantManagerDashboard,
      page: () => const AssistantManagerDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.assistantManager)],
    ),
    
    // Common Routes
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfilePage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsPage(),
      middlewares: [AuthMiddleware()],
    ),
    
    // Admin Routes
    GetPage(
      name: AppRoutes.adminUsers,
      page: () => const UsersPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.admin)],
    ),
    GetPage(
      name: AppRoutes.adminMembers,
      page: () => const AdminMembersPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.admin)],
    ),
    GetPage(
      name: '/admin/staff',
      page: () => const StaffManagementPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.admin)],
    ),
    GetPage(
      name: AppRoutes.adminPayments,
      page: () => const AdminPaymentsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.admin)],
    ),
    GetPage(
      name: AppRoutes.adminReports,
      page: () => const AdminReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.admin)],
    ),
    GetPage(
      name: AppRoutes.adminAuditTrail,
      page: () => const AuditTrailPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.admin)],
    ),
    GetPage(
      name: AppRoutes.adminSettings,
      page: () => const AdminSettingsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.admin)],
    ),
    
    // Accountant Routes
    GetPage(
      name: AppRoutes.accountantPTSessions,
      page: () => const PTSessionsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantStaffAttendance,
      page: () => const AccountantStaffAttendancePage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantAppointmentLetters,
      page: () => const AccountantAppointmentLettersPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantLeaves,
      page: () => const LeavesPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantGymChecklist,
      page: () => const GymChecklistPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantGymStock,
      page: () => const GymStockPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantCashHandover,
      page: () => const CashHandoverPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantMonthlySales,
      page: () => const MonthlySalesPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantReports,
      page: () => const AccountantReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    
    // Front Desk Routes
    GetPage(
      name: AppRoutes.frontDeskEnquiries,
      page: () => const EnquiriesPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskCallAssignment,
      page: () => const CallAssignmentPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskMonthlyServiceCall,
      page: () => const MonthlyServiceCallPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskFollowUp,
      page: () => const FollowUpPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskRegistrations,
      page: () => const RegistrationsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskPayments,
      page: () => const FrontDeskPaymentsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskClasses,
      page: () => const FrontDeskClassesPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskReports,
      page: () => const FrontDeskReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskCounsellor,
      page: () => const CounsellorPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    
    // Back Office Routes
    GetPage(
      name: AppRoutes.backOfficeReports,
      page: () => const BackOfficeReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.backOffice)],
    ),
    
    // Floor Supervisor Routes
    GetPage(
      name: AppRoutes.floorSupervisorLeaveApprovals,
      page: () => const LeaveApprovalsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.floorSupervisor)],
    ),
    GetPage(
      name: AppRoutes.floorSupervisorTrainers,
      page: () => const TrainersPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.floorSupervisor)],
    ),
    GetPage(
      name: AppRoutes.floorSupervisorReports,
      page: () => const FloorSupervisorReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.floorSupervisor)],
    ),
    
    // PT Manager Routes
    GetPage(
      name: AppRoutes.ptManagerSessions,
      page: () => const PTSessionsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.ptManager)],
    ),
    GetPage(
      name: AppRoutes.ptManagerTargets,
      page: () => const PTTargetsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.ptManager)],
    ),
    GetPage(
      name: AppRoutes.ptManagerTrial,
      page: () => const PTTrialPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.ptManager)],
    ),
    GetPage(
      name: AppRoutes.ptManagerMassage,
      page: () => const MassagePage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.ptManager)],
    ),
    GetPage(
      name: AppRoutes.ptManagerReports,
      page: () => const PTManagerReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.ptManager)],
    ),
    
    // Trainer Routes
    GetPage(
      name: AppRoutes.trainerPTSessions,
      page: () => const TrainerPTSessionsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.trainer)],
    ),
    
    // Nutritionist Routes
    GetPage(
      name: AppRoutes.nutritionistAppointments,
      page: () => const NutritionistAppointmentsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistPendingMembers,
      page: () => const PendingMembersPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistBCCounselling,
      page: () => const BCCounsellingPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistSupplements,
      page: () => const SupplementsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistShiftTimings,
      page: () => const ShiftTimingsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistMemberAssignment,
      page: () => const MemberAssignmentPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistFollowUpTracking,
      page: () => const FollowUpTrackingPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistReports,
      page: () => const NutritionistReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    
    // Cafe Routes
    GetPage(
      name: AppRoutes.cafeMenu,
      page: () => const MenuPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.cafe)],
    ),
    GetPage(
      name: AppRoutes.cafeOrders,
      page: () => const OrdersPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.cafe)],
    ),
    GetPage(
      name: AppRoutes.cafeStaffAttendance,
      page: () => const CafeStaffAttendancePage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.cafe)],
    ),
    GetPage(
      name: AppRoutes.cafeStock,
      page: () => const CafeStockPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.cafe)],
    ),
    GetPage(
      name: AppRoutes.cafeAssetChecklist,
      page: () => const AssetChecklistPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.cafe)],
    ),
    GetPage(
      name: AppRoutes.cafeMonthlyAudit,
      page: () => const MonthlyAuditPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.cafe)],
    ),
    GetPage(
      name: AppRoutes.cafeMemberNutritionPlans,
      page: () => const MemberNutritionPlansPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.cafe)],
    ),
    
    // Maintenance Routes
    GetPage(
      name: AppRoutes.maintenanceVendors,
      page: () => const VendorsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.maintenance)],
    ),
    GetPage(
      name: AppRoutes.maintenanceChecklist,
      page: () => const MaintenanceChecklistPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.maintenance)],
    ),
    GetPage(
      name: AppRoutes.maintenanceReports,
      page: () => const MaintenanceReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.maintenance)],
    ),
    
    // Housekeeping Routes
    GetPage(
      name: AppRoutes.housekeepingReports,
      page: () => const HousekeepingReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.housekeeping)],
    ),
    
    // Assistant Manager Routes
    GetPage(
      name: AppRoutes.assistantManagerMembers,
      page: () => const AssistantManagerMembersPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.assistantManager)],
    ),
    GetPage(
      name: AppRoutes.assistantManagerStaff,
      page: () => const AssistantManagerStaffPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.assistantManager)],
    ),
    GetPage(
      name: AppRoutes.assistantManagerReports,
      page: () => const AssistantManagerReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.assistantManager)],
    ),
    
    // HRM Routes
    GetPage(
      name: AppRoutes.hrmDashboard,
      page: () => const HRMDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.hrm)],
    ),
    GetPage(
      name: AppRoutes.hrmOfferLetters,
      page: () => const OfferLettersPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.hrm)],
    ),
    GetPage(
      name: AppRoutes.hrmAppointmentLetters,
      page: () => const AppointmentLettersPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.hrm)],
    ),
    GetPage(
      name: AppRoutes.hrmPromotions,
      page: () => const PromotionsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.hrm)],
    ),
    GetPage(
      name: AppRoutes.hrmWarningLetters,
      page: () => const WarningLettersPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.hrm)],
    ),
    GetPage(
      name: AppRoutes.hrmTerminationLetters,
      page: () => const TerminationLettersPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.hrm)],
    ),
    GetPage(
      name: AppRoutes.hrmSalary,
      page: () => const SalaryPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.hrm)],
    ),
    
    // Operations Routes
    GetPage(
      name: AppRoutes.operationsStaff,
      page: () => const OperationsStaffPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.operations)],
    ),
    GetPage(
      name: AppRoutes.operationsReports,
      page: () => const OperationsReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.operations)],
    ),
    
    // Common Feature Routes
    GetPage(
      name: AppRoutes.vendors,
      page: () => const VendorsPage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.merchandise,
      page: () => const MerchandisePage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.transportationRoutes,
      page: () => const TransportationRoutesPage(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
