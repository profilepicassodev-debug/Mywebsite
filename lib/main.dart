import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/neon_theme.dart';
import 'core/routing/app_pages.dart';
import 'core/routing/app_routes.dart';
import 'core/providers/app_providers.dart';
import 'core/providers/auth_controller.dart';
import 'core/providers/media_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Clear app restart flag on app start to ensure session is cleared on restart
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('app_restart_flag');
  } catch (e) {
    // Ignore errors
  }
  
  // Initialize GetX controllers
  Get.put(AuthController());
  Get.put(MediaController());
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  
  runApp(const TheXLGymApp());
}

class TheXLGymApp extends StatefulWidget {
  const TheXLGymApp({super.key});

  @override
  State<TheXLGymApp> createState() => _TheXLGymAppState();
}

class _TheXLGymAppState extends State<TheXLGymApp> {
  String _initialRoute = AppRoutes.onboarding;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Always start with onboarding splash screen
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: Image.asset(
              'assets/images/logo.png',
              width: 100,
              height: 100,
              errorBuilder: (context, error, stackTrace) {
                return CircularProgressIndicator(color: NeonTheme.neonBlue);
              },
            ),
          ),
        ),
      );
    }

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiProvider(
          providers: AppProviders.providers,
          child: GetMaterialApp(
            title: 'TheXL Gym',
            debugShowCheckedModeBanner: false,
            themeMode: ThemeMode.dark,
            initialRoute: _initialRoute,
            getPages: AppPages.routes,
            builder: (context, widget) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.0)),
                child: widget!,
              );
            },
          ),
        );
      },
    );
  }
}
