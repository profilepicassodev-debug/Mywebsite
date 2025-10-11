# TheXL Gym - Modern Fitness Center Management App

A modern, animated, and feature-rich Flutter application for fitness center management with role-based access control.

## 🏋️ Features

### 🎯 Core Features
- **Role-based Authentication** - Member, Trainer, Nutritionist, Front Desk, Admin, Café
- **Modern UI/UX** - Beautiful animations and smooth transitions
- **Real-time Dashboard** - Role-specific dashboards with live data
- **Booking System** - Massage, Swimming, Training, Nutrition sessions
- **Diet Management** - Comprehensive diet plan creation and tracking
- **Attendance Tracking** - Check-in/out system with analytics
- **Progress Monitoring** - Weight tracking, body measurements, goals
- **Member Management** - Complete member lifecycle management

### 🎨 Design Features
- **Modern Material Design 3** - Clean and intuitive interface
- **Smooth Animations** - Powered by flutter_animate
- **Responsive Design** - Works on all screen sizes
- **Dark/Light Theme** - User preference support
- **Gradient Backgrounds** - Beautiful visual elements
- **Custom Icons** - FontAwesome integration

### 📱 User Roles & Capabilities

#### 👤 Member
- View personalized dashboard
- Book sessions (training, massage, swimming)
- Track diet plans and progress
- Check attendance and workout history
- View progress reports and goals

#### 🏋️ Trainer
- Manage assigned clients
- Create workout plans
- Schedule training sessions
- Track client progress
- View client medical details

#### 🥗 Nutritionist
- Create and manage diet plans
- Track client nutrition progress
- Schedule consultations
- Manage meal databases
- Monitor dietary compliance

#### 🖥️ Front Desk
- Register new members
- Process payments
- Manage bookings
- Handle memberships
- Generate reports

#### 👑 Admin
- Full system access
- Manage all users and roles
- View comprehensive reports
- System configuration
- User access control

#### ☕ Café Staff
- Manage meal orders
- Update menu items
- Track nutrition compliance
- Process café payments

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio / VS Code
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd thexl_gym_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### 📁 Project Structure

```
lib/
├── core/
│   ├── constants/          # App constants and enums
│   ├── models/            # Data models
│   ├── providers/         # State management
│   ├── routing/           # Navigation and routing
│   ├── theme/             # App themes and styling
│   └── utils/             # Utility functions
├── features/
│   ├── auth/              # Authentication features
│   ├── dashboard/         # Role-specific dashboards
│   ├── booking/           # Booking management
│   ├── diet/              # Diet plan management
│   ├── attendance/        # Attendance tracking
│   ├── members/           # Member management
│   ├── progress/          # Progress tracking
│   ├── profile/           # User profile
│   └── settings/          # App settings
└── main.dart              # App entry point
```

## 🛠️ Tech Stack

- **Framework**: Flutter 3.0+
- **State Management**: Provider + GetX
- **Navigation**: GetX Navigation
- **Animations**: flutter_animate
- **Charts**: fl_chart
- **Icons**: FontAwesome Flutter
- **Fonts**: Google Fonts (Poppins)
- **UI Components**: Material Design 3

## 📦 Dependencies

### Core Dependencies
- `flutter` - Flutter SDK
- `provider` - State management
- `get` - Navigation and state management
- `flutter_screenutil` - Responsive design
- `google_fonts` - Custom fonts

### UI & Animations
- `flutter_animate` - Smooth animations
- `lottie` - Lottie animations
- `shimmer` - Loading animations
- `flutter_staggered_animations` - Staggered animations
- `animated_text_kit` - Text animations

### Charts & Visualization
- `fl_chart` - Beautiful charts

### Icons & Images
- `font_awesome_flutter` - FontAwesome icons
- `flutter_svg` - SVG support
- `cached_network_image` - Image caching

### Forms & Validation
- `flutter_form_builder` - Form building
- `form_builder_validators` - Form validation

### Utilities
- `shared_preferences` - Local storage
- `uuid` - Unique ID generation
- `intl` - Internationalization

## 🎨 Design System

### Colors
- **Primary**: `#6C5CE7` (Purple)
- **Secondary**: `#00D4AA` (Teal)
- **Accent**: `#FF6B6B` (Coral)
- **Success**: `#27AE60` (Green)
- **Warning**: `#F39C12` (Orange)
- **Error**: `#E74C3C` (Red)
- **Info**: `#3498DB` (Blue)

### Typography
- **Font Family**: Poppins
- **Weights**: Regular, Medium, SemiBold, Bold
- **Sizes**: Responsive using ScreenUtil

### Spacing
- **Base Unit**: 8px
- **Responsive**: Using ScreenUtil for different screen sizes

## 🔧 Configuration

### Environment Setup
1. Update `lib/core/constants/app_constants.dart` with your API endpoints
2. Configure Firebase (if using backend services)
3. Update app icons and splash screen
4. Configure push notifications

### Customization
- **Branding**: Update colors in `app_theme.dart`
- **Features**: Enable/disable features in `app_constants.dart`
- **Roles**: Modify user roles in `app_constants.dart`

## 📱 Screenshots

### Authentication
- Modern login/register screens
- Role selection interface
- Animated splash screen

### Dashboards
- Role-specific dashboards
- Real-time statistics
- Quick action cards

### Features
- Booking management
- Diet plan tracking
- Progress monitoring
- Attendance system

## 🚀 Deployment

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

For support and questions:
- Email: support@thexlgym.com
- Website: www.thexlgym.com

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Material Design team for design guidelines
- FontAwesome for beautiful icons
- All contributors and testers

---

**TheXL Gym** - Transform Your Body, Transform Your Life! 💪
