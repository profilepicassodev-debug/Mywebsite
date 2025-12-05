import 'package:get/get.dart';
import '../models/user_role.dart';
import '../../features/splash/presentation/pages/simple_video_splash.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/role_selection_page.dart';
import '../../features/dashboard/presentation/pages/member_dashboard_page.dart';
import '../../features/dashboard/presentation/pages/trainer_dashboard_page.dart';
import '../../features/dashboard/presentation/pages/nutritionist_dashboard_page.dart';
import '../../features/dashboard/presentation/pages/admin_dashboard_page.dart';
import '../../features/dashboard/presentation/pages/front_desk_dashboard_page.dart';
import '../../features/dashboard/presentation/pages/cafe_dashboard_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/booking/presentation/pages/booking_page.dart';
import '../../features/booking/presentation/pages/booking_details_page.dart';
import '../../features/booking/presentation/pages/personal_trainer_booking_page.dart';
import '../../features/booking/presentation/pages/swimming_booking_page.dart';
import '../../features/booking/presentation/pages/massage_booking_page.dart';
import '../../features/booking/presentation/pages/nutrition_booking_page.dart';
import '../../features/diet/presentation/pages/diet_page.dart';
import '../../features/diet/presentation/pages/diet_details_page.dart';
import '../../features/attendance/presentation/pages/attendance_page.dart';
import '../../features/members/presentation/pages/members_page.dart';
import '../../features/members/presentation/pages/member_details_page.dart';
import '../../features/progress/presentation/pages/progress_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/enquiry/presentation/pages/enquiry_management_page.dart';
import '../../features/enquiry/presentation/pages/enquiry_form_page.dart';
import '../../features/enquiry/presentation/pages/enquiry_details_page.dart';
import '../../features/attendance/presentation/pages/attendance_follow_up_page.dart';
import '../../features/attendance/presentation/pages/follow_up_form_page.dart';
import '../../features/attendance/presentation/pages/follow_up_history_page.dart';
import '../../features/checklist/presentation/pages/premium_checklist_page.dart';
import '../../features/checklist/presentation/pages/checklist_details_page.dart';
import '../../features/notifications/presentation/pages/notification_center_page.dart';
import '../../features/notifications/presentation/pages/notification_deeplink_debug_page.dart';
import '../../features/referral/presentation/pages/referral_management_page.dart';
import '../../features/referral/presentation/pages/referral_form_page.dart';
import '../../features/referral/presentation/pages/referral_details_page.dart';
import '../../features/membership_freeze/presentation/pages/membership_freeze_page.dart';
import '../../features/membership_freeze/presentation/pages/membership_freeze_form_page.dart';
import '../../features/membership_freeze/presentation/pages/membership_freeze_details_page.dart';
import '../../features/admin/presentation/pages/staff_management_page.dart';
import '../../features/admin/presentation/pages/payment_management_page.dart';
import '../../features/admin/presentation/pages/audit_trail_page.dart';
import '../../features/search/presentation/pages/global_member_search_page.dart';
import '../../features/system/presentation/pages/system_config_page.dart';
import '../../features/front_desk/presentation/pages/registration_page.dart';
import '../../features/front_desk/presentation/pages/member_directory_page.dart';
import '../../features/front_desk/presentation/pages/payment_collection_page.dart';
import '../../features/front_desk/presentation/pages/booking_desks_page.dart';
import '../../features/front_desk/presentation/pages/official_enquiry_form_page.dart';
import '../../features/front_desk/presentation/pages/enquiries_page.dart' as fd_enq;
import '../../features/trainer/presentation/pages/assigned_members_page.dart';
import '../../features/trainer/presentation/pages/training_plan_builder_page.dart';
import '../../features/trainer/presentation/pages/slot_allocation_page.dart';
import '../../features/trainer/presentation/pages/member_medical_view_page.dart';
import '../../features/nutritionist/presentation/pages/assigned_members_page.dart' as nutr;
import '../../features/nutritionist/presentation/pages/diet_plan_creator_page.dart';
import '../../features/nutritionist/presentation/pages/diet_plan_assign_update_page.dart';
import '../../features/member/presentation/pages/training_plan_view_page.dart';
import '../../features/member/presentation/pages/my_bookings_page.dart';
import '../../features/member/presentation/pages/qr_checkin_page.dart';
import '../../features/member/presentation/pages/billing_invoices_page.dart';
import '../../features/member/presentation/pages/help_center_page.dart';
import '../../features/cafe/presentation/pages/cafe_diet_queue_page.dart';
import '../../features/cafe/presentation/pages/cafe_meal_served_page.dart';
import '../../features/cafe/presentation/pages/cafe_reports_page.dart';
import '../../features/reports/presentation/pages/reports_suite_page.dart';
import '../../features/integrations/presentation/pages/whatsapp_templates_page.dart';
import '../../features/integrations/presentation/pages/thumb_sync_status_page.dart';
import '../../features/navigation/presentation/pages/global_quick_nav_page.dart';
import '../../features/export/presentation/pages/export_utilities_page.dart';
import '../../features/events/presentation/pages/event_list_page.dart';
import '../../features/bc_machine/presentation/pages/bc_result_sheets_page.dart';
import '../../features/legal/presentation/pages/privacy_policy_page.dart';
import '../../features/legal/presentation/pages/terms_conditions_page.dart';
import '../../features/about/presentation/pages/about_gym_page.dart';
import '../../features/nutritionist/presentation/pages/parameters_fitness_page.dart';
import '../../features/nutritionist/presentation/pages/nutritional_assessment_page.dart';
import '../../features/nutritionist/presentation/pages/nutritionist_observations_page.dart';
import '../../features/dashboard/presentation/pages/hrm_dashboard_page.dart';
import '../../features/crossfit_studio/presentation/pages/crossfit_dashboard_page.dart';
import '../../features/crossfit_studio/presentation/pages/crossfit_classes_page.dart';
import '../../features/hrm/presentation/pages/staff_onboarding_page.dart' as hrm;
import '../../features/hrm/presentation/pages/offer_letters_page.dart' as hrm_offer;
import '../../features/hrm/presentation/pages/appointment_letters_page.dart' as hrm_appt;
import '../../features/hrm/presentation/pages/salary_page.dart' as hrm_salary;
import '../../features/hrm/presentation/pages/promotions_page.dart' as hrm_promo;
import '../../features/hrm/presentation/pages/warning_letters_page.dart' as hrm_warn;
import '../../features/hrm/presentation/pages/termination_letters_page.dart' as hrm_term;
import '../../features/hrm/presentation/pages/notice_to_staff_page.dart' as hrm_notice;

class AppRouter {
  // Get initial route based on user role
  static String getInitialRoute(UserRole role) {
    switch (role) {
      case UserRole.superadmin:
        return '/admin-dashboard'; // Superadmin uses admin dashboard with full access
      case UserRole.admin:
        return '/admin-dashboard';
      case UserRole.trainer:
        return '/trainer-dashboard';
      case UserRole.nutritionist:
        return '/nutritionist-dashboard';
      case UserRole.member:
        return '/member-dashboard';
      case UserRole.caffe:
        return '/cafe-dashboard';
      case UserRole.frontDesk:
        return '/front-desk-dashboard';
      case UserRole.ptManager:
        return '/pt-manager-dashboard';
      case UserRole.floorSupervisor:
        return '/floor-supervisor-dashboard';
      case UserRole.operations:
        return '/operations-dashboard';
      case UserRole.backOffice:
        return '/back-office-dashboard';
      case UserRole.accountant:
        return '/accountant-dashboard';
      case UserRole.maintenance:
        return '/maintenance-dashboard';
      case UserRole.housekeeping:
        return '/housekeeping-dashboard';
      case UserRole.assistantManager:
        return '/assistant-manager-dashboard';
      case UserRole.hrm:
        return '/hrm-dashboard';
    }
  }

  // Check if user has permission to access a route
  static bool canAccessRoute(String routeName, UserRole role) {
    // Superadmin has access to ALL routes
    if (role == UserRole.superadmin) {
      return true;
    }
    
    // Public routes accessible without authentication
    final publicRoutes = ['/', '/video-splash', '/login', '/register', '/role-selection'];
    if (publicRoutes.contains(routeName)) {
      return true;
    }
    
    // Admin-only routes
    final adminOnlyRoutes = [
      '/admin-dashboard',
      '/members',
      '/enquiry-management',
      '/referral-management',
      '/membership-freeze',
      '/admin-staff-management',
      '/admin-payment-management',
      '/admin-audit-trail',
      '/reports-suite',
      '/system-config',
    ];
    if (adminOnlyRoutes.contains(routeName)) {
      return role == UserRole.admin;
    }
    
    // HRM routes
    final hrmRoutes = [
      '/hrm-dashboard',
      '/hrm-offer-letters',
      '/hrm-appointment-letters',
      '/hrm-salary',
      '/hrm-promotions',
      '/hrm-warning-letters',
      '/hrm-termination-letters',
      '/hrm-staff-onboarding',
      '/hrm-notices',
    ];
    if (hrmRoutes.contains(routeName)) {
      return role == UserRole.hrm || role == UserRole.admin;
    }
    
    // Front Desk routes
    final frontDeskRoutes = [
      '/front-desk-dashboard',
      '/front-desk-registration',
      '/front-desk-member-directory',
      '/front-desk-payment-collection',
      '/front-desk-booking-desks',
    ];
    if (frontDeskRoutes.contains(routeName)) {
      return role == UserRole.frontDesk || role == UserRole.admin;
    }
    
    // Trainer routes
    final trainerRoutes = [
      '/trainer-dashboard',
      '/attendance',
      '/attendance-follow-up',
      '/trainer-assigned-members',
      '/trainer-training-plan-builder',
      '/trainer-slot-allocation',
      '/trainer-member-medical-view',
    ];
    if (trainerRoutes.contains(routeName)) {
      return role == UserRole.trainer || role == UserRole.admin;
    }
    
    // Nutritionist routes
    final nutritionistRoutes = [
      '/nutritionist-dashboard',
      '/diet',
      '/nutritionist-assigned-members',
      '/nutritionist-diet-plan-creator',
      '/nutritionist-diet-plan-assign-update',
    ];
    if (nutritionistRoutes.contains(routeName)) {
      return role == UserRole.nutritionist || role == UserRole.admin;
    }
    
    // Member routes
    final memberRoutes = [
      '/member-dashboard',
      '/profile',
      '/booking',
      '/progress',
      '/training-plan',
      '/diet-plan',
      '/my-bookings',
      '/qr-checkin',
      '/billing-invoices',
      '/help-center',
    ];
    if (memberRoutes.contains(routeName)) {
      return role == UserRole.member || role == UserRole.admin;
    }
    
    // Café routes
    final cafeRoutes = [
      '/cafe-dashboard',
      '/cafe-diet-queue',
      '/cafe-meal-served',
      '/cafe-reports',
    ];
    if (cafeRoutes.contains(routeName)) {
      return role == UserRole.caffe || role == UserRole.admin;
    }
    
    // Integration routes (admin or staff only)
    final integrationRoutes = [
      '/whatsapp-templates',
      '/thumb-sync-status',
      '/export-utilities',
      '/global-member-search',
    ];
    if (integrationRoutes.contains(routeName)) {
      return role != UserRole.member;
    }
    
    // Common routes accessible to all authenticated users
    final commonRoutes = [
      '/settings',
      '/notification-center',
      '/notification-deeplink-debug',
      '/global-quick-nav',
    ];
    if (commonRoutes.contains(routeName)) {
      return true;
    }
    
    // Default: deny access for security
    return false;
  }

  static final List<GetPage> routes = [
    // Splash
    GetPage(
      name: '/',
      page: () => const SimpleVideoSplash(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
    ),
    GetPage(
      name: '/video-splash',
      page: () => const SimpleVideoSplash(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
    ),
    
    // Authentication
    GetPage(
      name: '/login',
      page: () => const LoginPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/register',
      page: () => const RegisterPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/role-selection',
      page: () => const RoleSelectionPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // Dashboards
    GetPage(
      name: '/member-dashboard',
      page: () => const MemberDashboardPage(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/trainer-dashboard',
      page: () => const TrainerDashboardPage(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/nutritionist-dashboard',
      page: () => const NutritionistDashboardPage(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/admin-dashboard',
      page: () => const AdminDashboardPage(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/front-desk-dashboard',
      page: () => const FrontDeskDashboardPage(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/cafe-dashboard',
      page: () => const CafeDashboardPage(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // Profile
    GetPage(
      name: '/profile',
      page: () => const ProfilePage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // Booking
    GetPage(
      name: '/booking',
      page: () => const BookingPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/booking-details',
      page: () => const BookingDetailsPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // Diet
    GetPage(
      name: '/diet',
      page: () => const DietPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/diet-details',
      page: () => const DietDetailsPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // Attendance
    GetPage(
      name: '/attendance',
      page: () => const AttendancePage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // Members
    GetPage(
      name: '/members',
      page: () => const MembersPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/member-details',
      page: () => const MemberDetailsPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // Progress
    GetPage(
      name: '/progress',
      page: () => const ProgressPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // Settings
    GetPage(
      name: '/settings',
      page: () => const SettingsPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // Enquiry Management
    GetPage(
      name: '/enquiry-management',
      page: () => const EnquiryManagementPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/enquiry-form',
      page: () => const EnquiryFormPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
       GetPage(
         name: '/enquiry-details',
         page: () => const EnquiryDetailsPage(),
         transition: Transition.rightToLeft,
         transitionDuration: const Duration(milliseconds: 300),
       ),
    
    // Attendance & Follow-up
    GetPage(
      name: '/attendance-follow-up',
      page: () => const AttendanceFollowUpPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/follow-up-form',
      page: () => const FollowUpFormPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
       GetPage(
         name: '/follow-up-history',
         page: () => const FollowUpHistoryPage(),
         transition: Transition.rightToLeft,
         transitionDuration: const Duration(milliseconds: 300),
       ),
    
    // Premium Checklist
    GetPage(
      name: '/premium-checklist',
      page: () => const PremiumChecklistPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
       GetPage(
         name: '/checklist-details',
         page: () => const ChecklistDetailsPage(),
         transition: Transition.rightToLeft,
         transitionDuration: const Duration(milliseconds: 300),
       ),
    
    // Notification Center
    GetPage(
      name: '/notification-center',
      page: () => const NotificationCenterPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/event-list',
      page: () => const EventListPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/bc-result-sheets',
      page: () => const BCResultSheetsPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/privacy-policy',
      page: () => const PrivacyPolicyPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/terms-conditions',
      page: () => const TermsConditionsPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/about-gym',
      page: () => const AboutGymPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/parameters-fitness',
      page: () => const ParametersFitnessPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/nutritional-assessment',
      page: () => const NutritionalAssessmentPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/nutritionist-observations',
      page: () => const NutritionistObservationsPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/notification-deeplink-debug',
      page: () => const NotificationDeeplinkDebugPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    
    // Referral Management
    GetPage(
      name: '/referral-management',
      page: () => const ReferralManagementPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/referral-form',
      page: () => const ReferralFormPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
       GetPage(
         name: '/referral-details',
         page: () => const ReferralDetailsPage(),
         transition: Transition.rightToLeft,
         transitionDuration: const Duration(milliseconds: 300),
       ),
    
    // Membership Freeze
    GetPage(
      name: '/membership-freeze',
      page: () => const MembershipFreezePage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
    GetPage(
      name: '/membership-freeze-form',
      page: () => const MembershipFreezeFormPage(),
      transition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 300),
    ),
       GetPage(
         name: '/membership-freeze-details',
         page: () => const MembershipFreezeDetailsPage(),
         transition: Transition.rightToLeft,
         transitionDuration: const Duration(milliseconds: 300),
       ),

    // Admin Extensions
    // Admin Extensions
    GetPage(name: '/admin-staff-management', page: () => const StaffManagementPage()),
    GetPage(name: '/staff-management', page: () => const StaffManagementPage()), // Alias
    GetPage(name: '/admin-payment-management', page: () => const PaymentManagementPage()),
    GetPage(name: '/payment-management', page: () => const PaymentManagementPage()), // Alias
    GetPage(name: '/admin-audit-trail', page: () => const AuditTrailPage()),
    GetPage(name: '/audit-trail', page: () => const AuditTrailPage()), // Alias
    GetPage(name: '/admin-reports', page: () => const ReportsSuitePage()),
    GetPage(name: '/reports-suite', page: () => const ReportsSuitePage()), // Alias
    GetPage(name: '/system-config', page: () => const SystemConfigPage()),
    GetPage(name: '/global-member-search', page: () => const GlobalMemberSearchPage()),

    // Front Desk Extensions
    GetPage(name: '/front-desk-registration', page: () => const RegistrationPage()),
    GetPage(name: '/fd-registration', page: () => const RegistrationPage()), // Alias
    GetPage(name: '/front-desk-member-directory', page: () => const MemberDirectoryPage()),
    GetPage(name: '/fd-member-directory', page: () => const MemberDirectoryPage()), // Alias
    GetPage(name: '/front-desk-payment-collection', page: () => const PaymentCollectionPage()),
    GetPage(name: '/fd-payment-collection', page: () => const PaymentCollectionPage()), // Alias
    GetPage(name: '/front-desk-booking-desks', page: () => const BookingDesksPage()),
    GetPage(name: '/fd-booking-desks', page: () => const BookingDesksPage()), // Alias
    GetPage(name: '/front-desk-official-enquiry', page: () => const OfficialEnquiryFormPage()),
    GetPage(name: '/front-desk-enquiries', page: () => const fd_enq.EnquiriesPage()),
    GetPage(name: '/fd-enquiries', page: () => const fd_enq.EnquiriesPage()), // Alias

    // Trainer Extensions
    GetPage(name: '/trainer-assigned-members', page: () => const TrainerAssignedMembersPage()),
    GetPage(name: '/trainer-assigned', page: () => const TrainerAssignedMembersPage()), // Alias
    GetPage(name: '/trainer-training-plan-builder', page: () => const TrainingPlanBuilderPage()),
    GetPage(name: '/training-plan-builder', page: () => const TrainingPlanBuilderPage()), // Alias
    GetPage(name: '/trainer-slot-allocation', page: () => const TrainerSlotAllocationPage()),
    GetPage(name: '/trainer-member-medical-view', page: () => const MemberMedicalViewPage()),
    GetPage(name: '/member-medical-view', page: () => const MemberMedicalViewPage()), // Alias

    // Nutritionist Extensions
    GetPage(name: '/nutritionist-assigned-members', page: () => const nutr.NutritionistAssignedMembersPage()),
    GetPage(name: '/nutritionist-assigned', page: () => const nutr.NutritionistAssignedMembersPage()), // Alias
    GetPage(name: '/nutritionist-diet-plan-creator', page: () => const DietPlanCreatorPage()),
    GetPage(name: '/diet-plan-creator', page: () => const DietPlanCreatorPage()), // Alias
    GetPage(name: '/nutritionist-diet-plan-assign-update', page: () => const DietPlanAssignUpdatePage()),
    GetPage(name: '/diet-plan-assign-update', page: () => const DietPlanAssignUpdatePage()), // Alias

    // Member Extensions
    GetPage(name: '/my-bookings', page: () => const MyBookingsPage()),
    GetPage(name: '/member-qr-checkin', page: () => const QrCheckinPage()),
    GetPage(name: '/qr-checkin', page: () => const QrCheckinPage()), // Alias
    GetPage(name: '/billing-invoices', page: () => const BillingInvoicesPage()),
    
    // Booking Extensions
    GetPage(name: '/booking-personal-trainer', page: () => const PersonalTrainerBookingPage()),
    GetPage(name: '/booking-swimming', page: () => const SwimmingBookingPage()),
    GetPage(name: '/booking-massage', page: () => const MassageBookingPage()),
    GetPage(name: '/booking-nutrition', page: () => const NutritionBookingPage()),
    GetPage(name: '/help-center', page: () => const HelpCenterPage()),
    GetPage(name: '/training-plan-view', page: () => const TrainingPlanViewPage()),

    // Cafe Extensions
    GetPage(name: '/cafe-diet-queue', page: () => const CafeDietQueuePage()),
    GetPage(name: '/cafe-meal-served', page: () => const CafeMealServedPage()),
    GetPage(name: '/cafe-reports', page: () => const CafeReportsPage()),

    // Integrations & Utilities
    GetPage(name: '/whatsapp-templates', page: () => const WhatsAppTemplatesPage()),
    GetPage(name: '/thumb-sync-status', page: () => const ThumbSyncStatusPage()),
    GetPage(name: '/global-quick-nav', page: () => const GlobalQuickNavPage()),
    GetPage(name: '/export-utilities', page: () => const ExportUtilitiesPage()),
    
    // HRM Extensions
    GetPage(name: '/hrm-dashboard', page: () => const HRMDashboardPage()),
    GetPage(name: '/hrm-staff-onboarding', page: () => const hrm.StaffOnboardingPage()),
    GetPage(name: '/hrm-offer-letters', page: () => const hrm_offer.OfferLettersPage()),
    GetPage(name: '/hrm-appointment-letters', page: () => const hrm_appt.AppointmentLettersPage()),
    GetPage(name: '/hrm-salary', page: () => const hrm_salary.SalaryPage()),
    GetPage(name: '/hrm-promotions', page: () => const hrm_promo.PromotionsPage()),
    GetPage(name: '/hrm-warning-letters', page: () => const hrm_warn.WarningLettersPage()),
    GetPage(name: '/hrm-termination-letters', page: () => const hrm_term.TerminationLettersPage()),
    GetPage(name: '/hrm-notices', page: () => const hrm_notice.NoticeToStaffPage()),
    
    // CrossFit & Spinning Studio Extensions
    GetPage(name: '/crossfit-dashboard', page: () => const CrossfitDashboardPage()),
    GetPage(name: '/crossfit-classes', page: () => const CrossfitClassesPage()),
    GetPage(name: '/crossfit-schedule-class', page: () => const CrossfitClassesPage()), // TODO: Create dedicated page
    GetPage(name: '/crossfit-instructors', page: () => const CrossfitClassesPage()), // TODO: Create dedicated page
    GetPage(name: '/crossfit-bookings', page: () => const CrossfitClassesPage()), // TODO: Create dedicated page
    GetPage(name: '/crossfit-equipment', page: () => const CrossfitClassesPage()), // TODO: Create dedicated page
    GetPage(name: '/crossfit-checklists', page: () => const CrossfitClassesPage()), // TODO: Create dedicated page
    GetPage(name: '/crossfit-reports', page: () => const CrossfitClassesPage()), // TODO: Create dedicated page
    GetPage(name: '/crossfit-maintenance', page: () => const CrossfitClassesPage()), // TODO: Create dedicated page
  ];
}
