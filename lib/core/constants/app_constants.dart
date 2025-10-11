class AppConstants {
  // App Information
  static const String appName = 'TheXL Gym';
  static const String appVersion = '1.0.0';
  
  // API Constants
  static const String baseUrl = 'https://api.thexlgym.com';
  static const String apiVersion = '/v1';
  
  // Storage Keys
  static const String userTokenKey = 'user_token';
  static const String userDataKey = 'user_data';
  static const String userRoleKey = 'user_role';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration longAnimation = Duration(milliseconds: 800);
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Validation
  static const int minPasswordLength = 8;
  static const int maxPasswordLength = 50;
  static const int minNameLength = 2;
  static const int maxNameLength = 50;
  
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
