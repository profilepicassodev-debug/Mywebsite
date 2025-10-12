# TheXL Gym - Fitness Center Management App

<div align="center">
  <img src="assets/images/thexl_gym_logo.png" alt="TheXL Gym Logo" width="200" height="200">
  
  **Fitness is Life** 🏋️‍♂️
  
  [![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue.svg)](https://flutter.dev/)
  [![Dart](https://img.shields.io/badge/Dart-3.0+-blue.svg)](https://dart.dev/)
  [![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
</div>

## 📱 Overview

TheXL Gym is a comprehensive fitness center management application built with Flutter. It provides a complete solution for gym operations, member management, and fitness tracking with modern UI/UX and robust features.

## ✨ Features

### 🎯 **Multi-Role System**
- **Admin**: Full access to all features and business analytics
- **Trainer**: Member workouts, progress tracking, and scheduling
- **Nutritionist**: Diet plan management and member nutrition data
- **Member**: Personal dashboard, progress tracking, and bookings
- **Café Staff**: Meal management and member diet tracking

### 🎬 **Rich Media Experience**
- Video-based splash screen with animations
- Video playback in media gallery
- Interactive collage cards with video support
- Professional animations and transitions

### 📊 **Business Intelligence**
- Comprehensive admin reports (Membership, Enquiry, Accounts)
- Interactive charts and analytics
- Revenue tracking and membership growth
- Export functionality for reports

### 🔗 **Third-Party Integrations**
- **WhatsApp Integration**: Automated messages and notifications
- **SPIVI Machine**: Deep linking for cycling sessions
- **Local Notifications**: Scheduled reminders and alerts
- **Video Player**: Media playback support

### 🏋️‍♂️ **Fitness Features**
- Individual landing pages for Gym, Nutri Café, Massage Space
- Workout tracking and progress monitoring
- Diet plan management with follow-ups
- Membership freezing and referral system
- Attendance tracking and follow-up automation

### 🎨 **Modern UI/UX**
- Global quality design standards
- Consistent TheXL Gym branding
- Responsive design with ScreenUtil
- Smooth animations and micro-interactions
- Professional color schemes and typography

## 🏗️ **Architecture**

### **Tech Stack**
- **Framework**: Flutter 3.0+
- **Language**: Dart 3.0+
- **State Management**: GetX + Provider
- **UI Components**: Material Design 3
- **Charts**: FL Chart
- **Animations**: Flutter Animate
- **Storage**: Shared Preferences
- **Notifications**: Flutter Local Notifications

### **Project Structure**
```
lib/
├── core/
│   ├── constants/          # App constants
│   ├── models/            # Data models
│   ├── providers/         # State management
│   ├── routing/           # Navigation
│   ├── services/          # Business logic
│   ├── theme/             # App theming
│   └── widgets/           # Reusable widgets
├── features/
│   ├── auth/              # Authentication
│   ├── dashboard/         # Dashboard pages
│   ├── members/           # Member management
│   ├── diet/              # Diet planning
│   ├── booking/           # Session booking
│   ├── progress/          # Progress tracking
│   ├── settings/          # App settings
│   └── ...               # Other features
└── main.dart             # App entry point
```

## 🚀 **Getting Started**

### **Prerequisites**
- Flutter SDK 3.0 or higher
- Dart SDK 3.0 or higher
- Android Studio / VS Code
- Git

### **Installation**

1. **Clone the repository**
   ```bash
   git clone https://github.com/FluxxPG/TheXL-Gym.git
   cd TheXL-Gym
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### **Build for Production**

**Android APK**
```bash
flutter build apk --release
```

**Android App Bundle**
```bash
flutter build appbundle --release
```

**iOS**
```bash
flutter build ios --release
```

## 📱 **Screenshots**

<div align="center">
  <img src="assets/screenshots/splash.png" alt="Splash Screen" width="200">
  <img src="assets/screenshots/dashboard.png" alt="Dashboard" width="200">
  <img src="assets/screenshots/member_dashboard.png" alt="Member Dashboard" width="200">
  <img src="assets/screenshots/reports.png" alt="Reports" width="200">
</div>

## 🔧 **Configuration**

### **Environment Setup**
1. Update `android/app/build.gradle.kts` with your app configuration
2. Configure `ios/Runner/Info.plist` for iOS settings
3. Add your app icons to `assets/images/`

### **API Configuration**
- Update API endpoints in `lib/core/constants/api_constants.dart`
- Configure authentication tokens
- Set up push notification certificates

### **Third-Party Services**
- **WhatsApp**: Configure WhatsApp Business API
- **SPIVI**: Update SPIVI app package names
- **Notifications**: Configure Firebase for push notifications

## 🧪 **Testing**

Run tests with:
```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/

# Coverage report
flutter test --coverage
```

## 📦 **Dependencies**

### **Core Dependencies**
- `flutter`: SDK
- `get`: State management
- `provider`: Additional state management
- `flutter_screenutil`: Responsive design

### **UI & Animations**
- `flutter_animate`: Animations
- `lottie`: Lottie animations
- `shimmer`: Loading effects
- `google_fonts`: Typography

### **Services**
- `flutter_local_notifications`: Local notifications
- `url_launcher`: External app launching
- `shared_preferences`: Local storage
- `video_player`: Video playback

### **Charts & Data**
- `fl_chart`: Data visualization
- `csv`: CSV export functionality

## 🎯 **Key Features Implementation**

### **Role-Based Access Control**
```dart
enum UserRole {
  admin, trainer, nutritionist, member, caffe
}

extension UserRoleExtension on UserRole {
  bool hasPermission(String permission) {
    // Permission logic based on role
  }
}
```

### **WhatsApp Integration**
```dart
await WhatsAppService.sendWelcomeMessage(
  memberName: 'John Doe',
  phoneNumber: '+919876543210',
  membershipType: 'Premium',
);
```

### **SPIVI Integration**
```dart
await SPIVIService.launchCyclingSession(
  memberId: 'member_123',
  memberName: 'Jane Smith',
  workoutPlan: 'Endurance Training',
);
```

### **Notification System**
```dart
await NotificationService.scheduleDietFollowUpReminder(
  memberName: 'Mike Johnson',
);
```

## 📊 **Business Reports**

The app includes comprehensive business reporting:

- **Membership Reports**: New signups, renewals, cancellations
- **Enquiry Reports**: Lead sources, conversion rates
- **Accounts Reports**: Revenue breakdown, payment methods
- **Analytics**: Interactive charts and trends

## 🔐 **Security**

- Role-based access control
- Secure authentication
- Data encryption for sensitive information
- API key management
- Secure storage for user data

## 🚀 **Deployment**

### **Codemagic CI/CD**
The app is configured for automatic deployment via Codemagic:

1. **Android Build**: Automated APK/AAB generation
2. **iOS Build**: Automated IPA generation
3. **Testing**: Automated test execution
4. **Distribution**: Automatic app store uploads

### **Build Configuration**
- Optimized Gradle settings
- Memory allocation tuning
- Core library desugaring
- ProGuard/R8 optimization

## 📈 **Performance**

- **Optimized Build**: Reduced APK size and build time
- **Memory Management**: Efficient state management
- **Caching**: Smart data caching strategies
- **Lazy Loading**: On-demand resource loading
- **Image Optimization**: Compressed assets

## 🤝 **Contributing**

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 **License**

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👥 **Team**

- **Development**: TheXL Gym Development Team
- **Design**: UI/UX Design Team
- **Testing**: Quality Assurance Team

## 📞 **Support**

For support and inquiries:
- **Email**: support@thexlgym.com
- **Website**: [www.thexlgym.com](https://www.thexlgym.com)
- **Documentation**: [docs.thexlgym.com](https://docs.thexlgym.com)

## 🎉 **Acknowledgments**

- Flutter team for the amazing framework
- All contributors and testers
- TheXL Gym management for the vision
- Fitness community for inspiration

---

<div align="center">
  <strong>Built with ❤️ for the fitness community</strong>
  
  **TheXL Gym - Where Fitness Meets Technology** 🏋️‍♂️💪
</div>