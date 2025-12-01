import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thexl_gym/core/constants/app_constants.dart';
import 'package:thexl_gym/core/providers/auth_provider.dart';
import 'package:thexl_gym/core/theme/app_theme.dart';
import 'package:thexl_gym/core/widgets/glass_widgets.dart';
import 'package:thexl_gym/core/utils/validators.dart';

class LoginPage extends StatefulWidget {
  final bool showBackButton;
  
  const LoginPage({
    Key? key,
    this.showBackButton = false,
  }) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authProvider = AuthProvider();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _keepMeLoggedIn = true;
  
  // Animation controllers
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  @override
  void initState() {
    super.initState();
    _initAnimations();
    _checkAutoLogin();
    
    // Pre-fill with test credentials in debug mode
    if (kDebugMode) {
      _emailController.text = 'admin@thexlgym.com';
      _passwordController.text = 'TheXL@Gym2024!';
    }
  }
  
  void _initAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
      ),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 0.8, curve: Curves.easeOutQuart),
      ),
    );
    
    _animationController.forward();
  }
  
  Future<void> _checkAutoLogin() async {
    final success = await _authProvider.tryAutoLogin();
    if (success && mounted) {
      _navigateToDashboard();
    }
  }
  
  void _navigateToDashboard() {
    // TODO: Implement navigation based on user role
    Get.offAllNamed('/dashboard');
  }
  
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }
  
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Dismiss keyboard
    FocusScope.of(context).unfocus();
    
    setState(() => _isLoading = true);
    
    try {
      final result = await _authProvider.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      
      if (result['success'] == true) {
        _navigateToDashboard();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                (_authProvider.errorMessage?.isNotEmpty ?? false)
                    ? _authProvider.errorMessage!
                    : 'Login failed. Please try again.',
              ),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message ?? 'An error occurred'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('An unexpected error occurred. Please try again later.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  
  void _navigateToForgotPassword() {
    // TODO: Implement forgot password navigation
  }
  
  void _navigateToSignUp() {
    // TODO: Implement sign up navigation
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(24.0.w),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo and Title
                  SizedBox(height: 40.h),
                  Icon(
                    Icons.fitness_center,
                    size: 80.w,
                    color: AppTheme.primaryBlue,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'The XL Gym',
                    textAlign: TextAlign.center,
                    style: AppTheme.headlineMedium.copyWith(
                      fontSize: 32.sp,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Welcome back! Please login to continue',
                    textAlign: TextAlign.center,
                    style: AppTheme.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      color: AppTheme.darkGray,
                    ),
                  ),
                  SizedBox(height: 40.h),
                  
                  // Email Field
                  GlassTextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    label: 'Email',
                    prefixIcon: Icons.email_outlined,
                  ),
                  SizedBox(height: 16.h),
                  
                  // Password Field
                  GlassTextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    label: 'Password',
                    prefixIcon: Icons.lock_outline,
                    suffixIcon: _obscurePassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                    onSuffixIconTap: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  SizedBox(height: 24.h),
                  
                  // Login Button
                  GlassButton(
                    label: _isLoading ? 'Logging in...' : 'Login',
                    onPressed: _isLoading ? null : _login,
                    isLoading: _isLoading,
                    icon: _isLoading ? null : Icons.login,
                  ),
                  SizedBox(height: 16.h),
                  
                  // Forgot Password
                  GlassButton.secondary(
                    label: 'Forgot Password?',
                    onPressed: _navigateToForgotPassword,
                  ),
                  
                  // Version Info
                  SizedBox(height: 40.h),
                  Text(
                    'v1.0.0',
                    textAlign: TextAlign.center,
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.mediumGray,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
