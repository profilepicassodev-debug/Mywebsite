import 'package:get/get.dart';
import 'package:thexl_gym/features/auth/presentation/pages/onboarding_page.dart';
import 'package:thexl_gym/features/auth/presentation/pages/login_page.dart';
import 'package:thexl_gym/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:thexl_gym/features/auth/presentation/pages/reset_password_page.dart';
import 'package:thexl_gym/features/auth/presentation/pages/change_password_first_login_page.dart';
import 'package:thexl_gym/core/middleware/auth_middleware.dart';
import 'package:thexl_gym/core/routing/app_routes.dart';
import 'package:thexl_gym/core/models/user_role.dart';

// Dashboard Pages
import 'package:thexl_gym/features/dashboard/presentation/pages/admin_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/superadmin_main_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/member_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/trainer_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/nutritionist_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/pt_manager_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/floor_supervisor_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/back_office_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/accountant_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/front_desk_dashboard_page.dart';
import 'package:thexl_gym/features/dashboard/presentation/pages/cafe_dashboard_page.dart';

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
import 'package:thexl_gym/features/admin/presentation/pages/locations_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/membership_plans_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/equipment_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/admin_enquiries_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/announcements_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/general_settings_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/email_settings_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/integrations_settings_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/analytics_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/classes_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/classes_schedule_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/reports_attendance_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/reports_financial_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/reports_membership_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/membership_freeze_page.dart';
import 'package:thexl_gym/features/admin/presentation/pages/nutrition_plans_page.dart';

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
import 'package:thexl_gym/features/accountant/presentation/pages/sales_tracking_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/department_sales_report_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/gym_expenses_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/pt_slot_sheet_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/merchandising_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/salary_sheet_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/monthly_sales_sheet_page.dart';
import 'package:thexl_gym/features/accountant/presentation/pages/annual_sales_page.dart';

// Front Desk Pages
import 'package:thexl_gym/features/front_desk/presentation/pages/enquiries_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/call_assignment_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/monthly_service_call_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/follow_up_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/registrations_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/registration_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/payments_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/classes_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/reports_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/counsellor_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/attendance_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/bookings_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/official_enquiry_form_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/service_calls_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/birthday_wishes_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/buddy_referrals_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/buddy_referral_extension_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/membership_expiry_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/membership_accessories_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/new_member_checklist_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/workout_card_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/bc_nutrition_appointment_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/phone_enquiry_process_page.dart';
import 'package:thexl_gym/features/front_desk/presentation/pages/thank_you_message_page.dart';

// Back Office Pages
import 'package:thexl_gym/features/back_office/presentation/pages/reports_page.dart';
import 'package:thexl_gym/features/back_office/presentation/pages/absent_followup_page.dart';
import 'package:thexl_gym/features/back_office/presentation/pages/birthday_wishes_page.dart';

// Floor Supervisor Pages (Mobile-only)
import 'package:thexl_gym/features/floor_supervisor/presentation/pages/trainers_duty_assign_page.dart';
import 'package:thexl_gym/features/floor_supervisor/presentation/pages/targets_page.dart';
import 'package:thexl_gym/features/floor_supervisor/presentation/pages/card_plans_page.dart';

// PT Manager Pages
import 'package:thexl_gym/features/pt_manager/presentation/pages/profile_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/sessions_page.dart' as PTManagerSessions;
import 'package:thexl_gym/features/pt_manager/presentation/pages/targets_page.dart' as PTManagerTargets;
import 'package:thexl_gym/features/pt_manager/presentation/pages/sessions_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/targets_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/pt_trial_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/massage_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/reports_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/leave_approvals_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/massage_appointment_sheet_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/massage_checklist_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/massage_material_requisition_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/massage_stock_page.dart';
import 'package:thexl_gym/features/pt_manager/presentation/pages/therapist_profiles_page.dart';

// Trainer Pages
import 'package:thexl_gym/features/trainer/presentation/pages/pt_sessions_page.dart';
import 'package:thexl_gym/features/trainer/presentation/pages/assigned_members_page.dart';
import 'package:thexl_gym/features/trainer/presentation/pages/training_plan_builder_page.dart';
import 'package:thexl_gym/features/trainer/presentation/pages/slot_allocation_page.dart';
import 'package:thexl_gym/features/trainer/presentation/pages/member_medical_view_page.dart';

// Nutritionist Pages
import 'package:thexl_gym/features/nutritionist/presentation/pages/appointments_page.dart' as NutritionistAppointments;
import 'package:thexl_gym/features/nutritionist/presentation/pages/pending_members_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/bc_counselling_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/supplements_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/shift_timings_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/member_assignment_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/follow_up_tracking_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/reports_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/bc_reports_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/bc_checklist_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/birthday_wishes_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/follow_up_calls_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/manager_approval_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/non_member_bc_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/paid_nutrition_plan_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/plan_notifications_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/result_sheet_page.dart';
import 'package:thexl_gym/features/nutritionist/presentation/pages/supplement_order_form_page.dart';

// Cafe Pages
import 'package:thexl_gym/features/cafe/presentation/pages/menu_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/orders_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/staff_attendance_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/stock_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/cafe_settings_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/asset_checklist_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/member_nutrition_plans_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/birthday_wishes_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/follow_ups_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/cafe_reports_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/cafe_diet_queue_page.dart';
import 'package:thexl_gym/features/cafe/presentation/pages/cafe_meal_served_page.dart';

// Maintenance Pages - REMOVED (not in web)
// Housekeeping Pages - REMOVED (not in web)
// Assistant Manager Pages - REMOVED (not in web)

// HRM Pages
import 'package:thexl_gym/features/hrm/presentation/pages/dashboard_page.dart';
import 'package:thexl_gym/features/hrm/presentation/pages/offer_letters_page.dart';
import 'package:thexl_gym/features/hrm/presentation/pages/appointment_letters_page.dart';
import 'package:thexl_gym/features/hrm/presentation/pages/promotions_page.dart';
import 'package:thexl_gym/features/hrm/presentation/pages/warning_letters_page.dart';
import 'package:thexl_gym/features/hrm/presentation/pages/termination_letters_page.dart';
import 'package:thexl_gym/features/hrm/presentation/pages/salary_page.dart';
import 'package:thexl_gym/features/hrm/presentation/pages/staff_onboarding_page.dart';
import 'package:thexl_gym/features/hrm/presentation/pages/notice_to_staff_page.dart';


// Common Feature Pages - REMOVED (not used in mobile app, only in web)

// Member Pages (Mobile-Only)
import 'package:thexl_gym/features/member/presentation/pages/my_attendance_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/my_workouts_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/my_membership_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/my_diet_plans_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/my_bookings_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/billing_invoices_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/training_plan_view_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/help_center_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/my_inbody_reports_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/workout_card_detail_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/booking_detail_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/payment_detail_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/member_store_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/member_cafe_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/cafe_product_detail_page.dart';
import 'package:thexl_gym/features/member/presentation/pages/spivi_detail_page.dart';
import 'package:thexl_gym/features/profile/presentation/pages/edit_profile_page.dart';

// Members Pages
import 'package:thexl_gym/features/members/presentation/pages/member_details_page.dart';

class AppPages {
  static final List<GetPage> routes = [
    // Auth Routes
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingPage(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordPage(),
    ),
    GetPage(
      name: '/reset-password',
      page: () {
        final token = Get.parameters['token'] ?? Get.parameters['code'] ?? '';
        final email = Get.parameters['email'] ?? '';
        return ResetPasswordPage(token: token, email: email);
      },
    ),
    GetPage(
      name: AppRoutes.changePasswordFirstLogin,
      page: () => const ChangePasswordFirstLoginPage(),
    ),
    
    // Dashboard Routes
    GetPage(
      name: AppRoutes.adminDashboard,
      page: () => const AdminDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.admin)],
    ),
    GetPage(
      name: AppRoutes.superadminDashboard,
      page: () => const SuperAdminMainPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.superadmin)],
    ),
    GetPage(
      name: AppRoutes.memberDashboard,
      page: () => const MemberDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberAttendance,
      page: () => const MyAttendancePage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberWorkouts,
      page: () => const MyWorkoutsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberMembership,
      page: () => const MyMembershipPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberDietPlans,
      page: () => const MyDietPlansPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberBookings,
      page: () => const MyBookingsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberBilling,
      page: () => const BillingInvoicesPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberTrainingPlan,
      page: () => const TrainingPlanViewPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberHelpCenter,
      page: () => const HelpCenterPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberInBodyReports,
      page: () => const MyInBodyReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberWorkoutCardDetail,
      page: () => const WorkoutCardDetailPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberBookingDetail,
      page: () => const BookingDetailPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberPaymentDetail,
      page: () => const PaymentDetailPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberStore,
      page: () => const MemberStorePage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberCafe,
      page: () => const MemberCafePage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberCafeProductDetail,
      page: () {
        final product = Get.arguments as Map<String, dynamic>? ?? {};
        return CafeProductDetailPage(product: product);
      },
      middlewares: [AuthMiddleware(allowedRole: UserRole.member)],
    ),
    GetPage(
      name: AppRoutes.memberSpiviDetail,
      page: () => const SpiviDetailPage(),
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
      name: AppRoutes.frontDeskDashboard,
      page: () => const FrontDeskDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.cafeDashboard,
      page: () => const CafeDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.caffe)],
    ),
    
    // Common Routes
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfilePage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.editProfile,
      page: () => const EditProfilePage(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: '/member-details/:id',
      page: () {
        final memberId = Get.parameters['id'] ?? '';
        return MemberDetailsPage(memberId: memberId);
      },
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
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminMembers,
      page: () => const AdminMembersPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminStaff,
      page: () => const StaffManagementPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.admin)],
    ),
    GetPage(
      name: AppRoutes.adminPayments,
      page: () => const AdminPaymentsPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminReports,
      page: () => const AdminReportsPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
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
    GetPage(
      name: AppRoutes.adminLocations,
      page: () => const LocationsPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminMembershipPlans,
      page: () => const MembershipPlansPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminEquipment,
      page: () => const EquipmentPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminEnquiries,
      page: () => const AdminEnquiriesPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin, UserRole.frontDesk])],
    ),
    GetPage(
      name: AppRoutes.adminAnnouncements,
      page: () => const AnnouncementsPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminSettingsGeneral,
      page: () => const GeneralSettingsPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminSettingsEmail,
      page: () => const EmailSettingsPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminSettingsIntegrations,
      page: () => const IntegrationsSettingsPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminAnalytics,
      page: () => const AnalyticsPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminClasses,
      page: () => const AdminClassesPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminClassesSchedule,
      page: () => const ClassesSchedulePage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminReportsAttendance,
      page: () => const AdminReportsAttendancePage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminReportsFinancial,
      page: () => const AdminReportsFinancialPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminReportsMembership,
      page: () => const AdminReportsMembershipPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.adminMembershipFreeze,
      page: () => const MembershipFreezePage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin, UserRole.frontDesk])],
    ),
    GetPage(
      name: AppRoutes.adminNutritionPlans,
      page: () => const NutritionPlansPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.admin, UserRole.superadmin])],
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
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.accountant, UserRole.admin, UserRole.superadmin])],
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
    GetPage(
      name: AppRoutes.accountantSalesTracking,
      page: () => const AccountantSalesTrackingPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantDepartmentSalesReport,
      page: () => const AccountantDepartmentSalesReportPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantGymExpenses,
      page: () => const GymExpensesPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantPTSlotSheet,
      page: () => const PTSlotSheetPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantMerchandising,
      page: () => const MerchandisingPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantSalarySheet,
      page: () => const SalarySheetPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantMonthlySalesSheet,
      page: () => const MonthlySalesSheetPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    GetPage(
      name: AppRoutes.accountantAnnualSales,
      page: () => const AnnualSalesPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.accountant)],
    ),
    
    // Front Desk Routes
    GetPage(
      name: AppRoutes.frontDeskEnquiries,
      page: () => const EnquiriesPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskServiceCalls,
      page: () => const ServiceCallsPage(),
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
      name: AppRoutes.frontDeskRegistrationNew,
      page: () => const RegistrationPage(),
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
    GetPage(
      name: AppRoutes.frontDeskAttendance,
      page: () => const FrontDeskAttendancePage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskBookings,
      page: () => const FrontDeskBookingsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskOfficialEnquiry,
      page: () => const OfficialEnquiryFormPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskBirthdayWishes,
      page: () => const BirthdayWishesPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskBuddyReferrals,
      page: () => const BuddyReferralsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskBuddyReferralExtension,
      page: () => const BuddyReferralExtensionPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskMembershipExpiry,
      page: () => const MembershipExpiryPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskMembershipAccessories,
      page: () => const MembershipAccessoriesPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskNewMemberChecklist,
      page: () => const NewMemberChecklistPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskWorkoutCard,
      page: () => const WorkoutCardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskBCNutritionAppointment,
      page: () => const BCNutritionAppointmentPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskPhoneEnquiryProcess,
      page: () => const PhoneEnquiryProcessPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    GetPage(
      name: AppRoutes.frontDeskThankYouMessage,
      page: () => const ThankYouMessagePage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.frontDesk)],
    ),
    
    // Back Office Routes
    GetPage(
      name: AppRoutes.backOfficeReports,
      page: () => const BackOfficeReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.backOffice)],
    ),
    GetPage(
      name: AppRoutes.backOfficeAbsentFollowup,
      page: () => const AbsentFollowUpPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.backOffice)],
    ),
    GetPage(
      name: AppRoutes.backOfficeBirthdayWishes,
      page: () => const BackOfficeBirthdayWishesPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.backOffice)],
    ),
    
    // Floor Supervisor Routes (Mobile-only)
    GetPage(
      name: AppRoutes.floorSupervisorDashboard,
      page: () => const FloorSupervisorDashboardPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.floorSupervisor)],
    ),
    GetPage(
      name: AppRoutes.floorSupervisorTrainersDuty,
      page: () => const TrainersDutyAssignPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.floorSupervisor)],
    ),
    GetPage(
      name: AppRoutes.floorSupervisorTargets,
      page: () => const FloorSupervisorTargetsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.floorSupervisor)],
    ),
    GetPage(
      name: AppRoutes.floorSupervisorCardPlans,
      page: () => const CardPlansPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.floorSupervisor)],
    ),
    
    // PT Manager Routes
    GetPage(
      name: AppRoutes.ptManagerProfile,
      page: () => const PTManagerProfilePage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.ptManager)],
    ),
    GetPage(
      name: AppRoutes.ptManagerSessions,
      page: () => const PTManagerSessions.PTManagerSessionsPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.ptManager, UserRole.admin, UserRole.superadmin])],
    ),
    GetPage(
      name: AppRoutes.ptManagerTargets,
      page: () => const PTManagerTargets.PTManagerTargetsPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.ptManager, UserRole.admin, UserRole.superadmin])],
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
    GetPage(
      name: AppRoutes.ptManagerLeaveApprovals,
      page: () => const PTManagerLeaveApprovalsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.ptManager)],
    ),
    GetPage(
      name: AppRoutes.ptManagerMassageAppointmentSheet,
      page: () => const MassageAppointmentSheetPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.ptManager)],
    ),
    GetPage(
      name: AppRoutes.ptManagerMassageChecklist,
      page: () => const MassageChecklistPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.ptManager)],
    ),
    GetPage(
      name: AppRoutes.ptManagerMassageMaterialRequisition,
      page: () => const MassageMaterialRequisitionPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.ptManager)],
    ),
    GetPage(
      name: AppRoutes.ptManagerMassageStock,
      page: () => const MassageStockPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.ptManager)],
    ),
    GetPage(
      name: AppRoutes.ptManagerTherapistProfiles,
      page: () => const TherapistProfilesPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.ptManager)],
    ),
    
    // Trainer Routes
    GetPage(
      name: AppRoutes.trainerPTSessions,
      page: () => const TrainerPTSessionsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.trainer)],
    ),
    GetPage(
      name: AppRoutes.trainerAssignedMembers,
      page: () => const TrainerAssignedMembersPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.trainer)],
    ),
    GetPage(
      name: AppRoutes.trainerTrainingPlanBuilder,
      page: () => const TrainingPlanBuilderPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.trainer)],
    ),
    GetPage(
      name: AppRoutes.trainerSlotAllocation,
      page: () => const TrainerSlotAllocationPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.trainer)],
    ),
    GetPage(
      name: AppRoutes.trainerMemberMedicalView,
      page: () => const MemberMedicalViewPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.trainer)],
    ),
    
    // Nutritionist Routes
    GetPage(
      name: AppRoutes.nutritionistAppointments,
      page: () => const NutritionistAppointments.NutritionistAppointmentsPage(),
      middlewares: [AuthMiddleware(allowedRoles: [UserRole.nutritionist, UserRole.admin, UserRole.superadmin])],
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
    GetPage(
      name: AppRoutes.nutritionistBCReports,
      page: () => const BCReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistBCChecklist,
      page: () => const BCChecklistPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistBirthdayWishes,
      page: () => const BirthdayWishesPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistFollowUpCalls,
      page: () => const FollowUpCallsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistManagerApproval,
      page: () => const ManagerApprovalPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistNonMemberBC,
      page: () => const NonMemberBCPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistPaidNutritionPlan,
      page: () => const PaidNutritionPlanPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistPlanNotifications,
      page: () => const PlanNotificationsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistResultSheet,
      page: () => const ResultSheetPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    GetPage(
      name: AppRoutes.nutritionistSupplementOrders,
      page: () => const SupplementOrderFormPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.nutritionist)],
    ),
    
    // Cafe Routes
    GetPage(
      name: AppRoutes.cafeMenu,
      page: () => const MenuPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.caffe)],
    ),
    GetPage(
      name: AppRoutes.cafeOrders,
      page: () => const OrdersPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.caffe)],
    ),
    GetPage(
      name: AppRoutes.cafeStaffAttendance,
      page: () => const CafeStaffAttendancePage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.caffe)],
    ),
    GetPage(
      name: AppRoutes.cafeStock,
      page: () => const CafeStockPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.caffe)],
    ),
    GetPage(
      name: AppRoutes.cafeSettings,
      page: () => const CafeSettingsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.caffe)],
    ),
    GetPage(
      name: AppRoutes.cafeAssetChecklist,
      page: () => const AssetChecklistPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.caffe)],
    ),
    GetPage(
      name: AppRoutes.cafeMemberNutritionPlans,
      page: () => const MemberNutritionPlansPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.caffe)],
    ),
    GetPage(
      name: AppRoutes.cafeBirthdayWishes,
      page: () => const CafeBirthdayWishesPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.caffe)],
    ),
    GetPage(
      name: AppRoutes.cafeFollowUps,
      page: () => const CafeFollowUpsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.caffe)],
    ),
    GetPage(
      name: AppRoutes.cafeReports,
      page: () => const CafeReportsPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.caffe)],
    ),
    GetPage(
      name: AppRoutes.cafeDietQueue,
      page: () => const CafeDietQueuePage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.caffe)],
    ),
    GetPage(
      name: AppRoutes.cafeMealServed,
      page: () => const CafeMealServedPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.caffe)],
    ),
    
    // Maintenance Routes - REMOVED (not in web)
    // Housekeeping Routes - REMOVED (not in web)
    // Assistant Manager Routes - REMOVED (not in web)
    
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
    GetPage(
      name: AppRoutes.hrmStaffOnboarding,
      page: () => const StaffOnboardingPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.hrm)],
    ),
    GetPage(
      name: AppRoutes.hrmNotices,
      page: () => const NoticeToStaffPage(),
      middlewares: [AuthMiddleware(allowedRole: UserRole.hrm)],
    ),
    
    
    // Common Feature Routes - REMOVED (not used in mobile app)
  ];
}
