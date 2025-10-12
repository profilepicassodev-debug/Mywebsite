import 'package:get/get.dart';
import '../models/user_role.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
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
import '../../features/referral/presentation/pages/referral_management_page.dart';
import '../../features/referral/presentation/pages/referral_form_page.dart';
import '../../features/referral/presentation/pages/referral_details_page.dart';
import '../../features/membership_freeze/presentation/pages/membership_freeze_page.dart';
import '../../features/membership_freeze/presentation/pages/membership_freeze_form_page.dart';
import '../../features/membership_freeze/presentation/pages/membership_freeze_details_page.dart';

class AppRouter {
  // Get initial route based on user role
  static String getInitialRoute(UserRole role) {
    switch (role) {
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
    }
  }

  // Check if user has permission to access a route
  static bool canAccessRoute(String routeName, UserRole role) {
    switch (routeName) {
      // Admin only routes
      case '/admin-dashboard':
      case '/members':
      case '/enquiry-management':
      case '/referral-management':
      case '/membership-freeze':
        return role == UserRole.admin;
      
      // Trainer routes
      case '/trainer-dashboard':
      case '/attendance':
      case '/attendance-follow-up':
        return role == UserRole.trainer || role == UserRole.admin;
      
      // Nutritionist routes
      case '/nutritionist-dashboard':
      case '/diet':
        return role == UserRole.nutritionist || role == UserRole.admin;
      
      // Member routes
      case '/member-dashboard':
      case '/profile':
      case '/booking':
      case '/progress':
        return role == UserRole.member || role == UserRole.admin;
      
      // Café routes
      case '/cafe-dashboard':
        return role == UserRole.caffe || role == UserRole.admin;
      
      // Common routes
      case '/settings':
      case '/notification-center':
        return true; // All roles can access
      
      default:
        return true; // Allow access to other routes
    }
  }

  static final List<GetPage> routes = [
    // Splash
    GetPage(
      name: '/',
      page: () => const SplashPage(),
      transition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 500),
    ),
    
    // Authentication
    GetPage(
      name: '/login',
      page: () => const LoginPage(selectedRole: UserRole.member),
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
  ];
}
