class AppConstants {
  // App Information
  static const String appName = 'TheXL Gym';
  static const String appVersion = '1.0.0';
  
  // API Constants
  // For Android Emulator use: http://10.0.2.2:8080
  // For iOS Simulator use: http://localhost:8080
  // For Physical Device use your computer's IP: http://YOUR_IP:8080
  // For Production use: https://backend-ten-phi-91.vercel.app
  static const String baseUrl = 'https://backend-ten-phi-91.vercel.app'; // Production URL
  // static const String baseUrl = 'http://10.0.2.2:8080'; // Android Emulator
  // static const String baseUrl = 'http://localhost:8080'; // iOS Simulator / Web
  static const String apiVersion = ''; // No version prefix for now
  static String get apiUrl => '$baseUrl$apiVersion';
  
  // API Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String refreshTokenEndpoint = '/auth/refresh';
  static const String forgotPasswordEndpoint = '/auth/forgot-password';
  static const String resetPasswordEndpoint = '/auth/reset-password';
  static const String verifyEmailEndpoint = '/auth/verify-email';
  static const String logoutEndpoint = '/auth/logout';
  
  // MPIN Endpoints
  static const String mpinSetupEndpoint = '/auth/mpin/setup';
  static const String mpinVerifyEndpoint = '/auth/mpin/verify';
  static const String mpinChangeEndpoint = '/auth/mpin/change';
  static const String mpinStatusEndpoint = '/auth/mpin/status';
  
  // User Endpoints
  static const String userProfileEndpoint = '/users/me';
  static const String updateProfileEndpoint = '/users/update-profile';
  static const String changePasswordEndpoint = '/users/change-password';
  
  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String userRoleKey = 'user_role';
  static const String tokenExpiryKey = 'token_expiry';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';
  static const String fcmTokenKey = 'fcm_token';
  static const String onboardingCompletedKey = 'onboarding_completed';
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 15);
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 50;
  static const int minNameLength = 2;
  static const int maxNameLength = 50;
  static const int maxBioLength = 500;
  
  // Session
  static const Duration sessionDuration = Duration(hours: 24);
  static const Duration refreshTokenThreshold = Duration(minutes: 5);
  
  // Date Formats
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  
  // Image Constants
  static const double defaultImageHeight = 200.0;
  static const double defaultImageWidth = 200.0;
  static const int imageQuality = 85;
  
  // Notification
  static const String notificationChannelId = 'thexl_gym_notifications';
  static const String notificationChannelName = 'TheXL Gym Notifications';
  static const String notificationChannelDescription = 'Notifications from TheXL Gym app';
}

class UserRoles {
  static const String member = 'member';
  static const String trainer = 'trainer';
  static const String nutritionist = 'nutritionist';
  static const String frontDesk = 'front_desk';
  static const String admin = 'admin';
  static const String cafe = 'cafe';
  
  static const List<String> allRoles = [
    member,
    trainer,
    nutritionist,
    frontDesk,
    admin,
    cafe,
  ];
}

class BookingTypes {
  static const String massage = 'massage';
  static const String swimming = 'swimming';
  static const String training = 'training';
  static const String nutrition = 'nutrition';
  
  static const List<String> allTypes = [
    massage,
    swimming,
    training,
    nutrition,
  ];
}

class MembershipTypes {
  static const String basic = 'basic';
  static const String premium = 'premium';
  static const String vip = 'vip';
  
  static const List<String> allTypes = [
    basic,
    premium,
    vip,
  ];
}

class PaymentStatus {
  static const String pending = 'pending';
  static const String completed = 'completed';
  static const String failed = 'failed';
  static const String refunded = 'refunded';
  
  static const List<String> allStatuses = [
    pending,
    completed,
    failed,
    refunded,
  ];
}

class AttendanceStatus {
  static const String present = 'present';
  static const String absent = 'absent';
  static const String late = 'late';
  static const String excused = 'excused';
  
  static const List<String> allStatuses = [
    present,
    absent,
    late,
    excused,
  ];
}
