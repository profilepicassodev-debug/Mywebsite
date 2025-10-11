import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'auth_provider.dart';
import 'user_provider.dart';
import 'theme_provider.dart';
import 'booking_provider.dart';
import 'diet_provider.dart';
import 'attendance_provider.dart';
import 'enquiry_provider.dart';
import 'follow_up_provider.dart';
import 'checklist_provider.dart';
import 'referral_provider.dart';
import 'membership_freeze_provider.dart';
import 'notification_provider.dart';

class AppProviders {
  static List<SingleChildWidget> providers = [
    // Core Providers
    ChangeNotifierProvider(create: (_) => AuthProvider()),
    ChangeNotifierProvider(create: (_) => UserProvider()),
    ChangeNotifierProvider(create: (_) => ThemeProvider()),
    
    // Feature Providers
    ChangeNotifierProvider(create: (_) => BookingProvider()),
    ChangeNotifierProvider(create: (_) => DietProvider()),
    ChangeNotifierProvider(create: (_) => AttendanceProvider()),
    
    // New Feature Providers
    ChangeNotifierProvider(create: (_) => EnquiryProvider()),
    ChangeNotifierProvider(create: (_) => FollowUpProvider()),
    ChangeNotifierProvider(create: (_) => ChecklistProvider()),
    ChangeNotifierProvider(create: (_) => ReferralProvider()),
    ChangeNotifierProvider(create: (_) => MembershipFreezeProvider()),
    ChangeNotifierProvider(create: (_) => NotificationProvider()),
  ];
}
