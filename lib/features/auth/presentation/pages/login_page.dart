import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/models/user_role.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/routing/app_router.dart';

class LoginPage extends StatefulWidget {
  final UserRole? selectedRole;
  
  const LoginPage({super.key, this.selectedRole});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = false;
  
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
    
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    // No validation - just use whatever is entered (or random if empty)
    final authController = Get.find<AuthController>();
    
    final email = _emailController.text.trim().isEmpty ? 'user@thexlgym.com' : _emailController.text.trim();
    final password = _passwordController.text.isEmpty ? 'password' : _passwordController.text;
    
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: const EdgeInsets.all(32.w),
          decoration: BoxDecoration(
            color: AppTheme.pureWhite,
            borderRadius: BorderRadius.circular(AppTheme.radiusXL),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AppTheme.primaryBlue),
              const SizedBox(height: 20.h),
              Text('Signing in...', style: AppTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
    
    final success = await authController.login(
      email,
      password,
      widget.selectedRole ?? UserRole.member,
    );
    
    if (mounted) Navigator.pop(context);
    
    if (success) {
      // Navigate based on role
      final route = AppRouter.getInitialRoute(widget.selectedRole ?? UserRole.member);
      Get.offAllNamed(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.offWhite, AppTheme.pureWhite],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back button
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: Container(
                        padding: const EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: AppTheme.pureWhite,
                          borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: const Icon(Icons.arrow_back_ios_new, size: 20.sp),
                      ),
                    ),
                    
                    const SizedBox(height: 32.h),
                    
                    // Header
                    Text(
                      'Welcome Back',
                      style: AppTheme.displaySmall.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8.h),
                    Text(
                      'Sign in to continue your fitness journey',
                      style: AppTheme.bodyLarge.copyWith(
                        color: AppTheme.darkGray,
                      ),
                    ),
                    
                    const SizedBox(height: 48.h),
                    
                    // Login Form
                    Container(
                      padding: const EdgeInsets.all(28.w),
                      decoration: BoxDecoration(
                        color: AppTheme.pureWhite,
                        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                        boxShadow: AppTheme.elevatedShadow,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Email field (no validation)
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: 'Email Address (optional)',
                                hintText: 'Just press login...',
                                prefixIcon: Container(
                                  margin: const EdgeInsets.all(12.w),
                                  padding: const EdgeInsets.all(8.w),
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.primaryGradient,
                                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                                  ),
                                  child: const Icon(Icons.email_outlined, size: 20.sp, color: AppTheme.pureWhite),
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 20.h),
                            
                            // Password field (no validation)
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'Password (optional)',
                                hintText: 'Just press login...',
                                prefixIcon: Container(
                                  margin: const EdgeInsets.all(12.w),
                                  padding: const EdgeInsets.all(8.w),
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.primaryGradient,
                                    borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                                  ),
                                  child: const Icon(Icons.lock_outline, size: 20.sp, color: AppTheme.pureWhite),
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                    color: AppTheme.darkGray,
                                  ),
                                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                ),
                              ),
                            ),
                            
                            const SizedBox(height: 16.h),
                            
                            // Remember me & Forgot password
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 24.w,
                                      height: 24.h,
                                      child: Checkbox(
                                        value: _rememberMe,
                                        onChanged: (value) => setState(() => _rememberMe = value ?? false),
                                        activeColor: AppTheme.primaryBlue,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(AppTheme.radiusXS),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8.w),
                                    Text('Remember me', style: AppTheme.bodySmall),
                                  ],
                                ),
                                TextButton(
                                  onPressed: () {},
                                  child: Text(
                                    'Forgot Password?',
                                    style: AppTheme.bodySmall.copyWith(
                                      color: AppTheme.primaryBlue,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 28.h),
                            
                            // Login button
                            SizedBox(
                              height: 56.h,
                              child: ElevatedButton(
                                onPressed: _handleLogin,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryBlue,
                                  foregroundColor: AppTheme.pureWhite,
                                  elevation: 0,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('Sign In', style: AppTheme.titleMedium.copyWith(color: AppTheme.pureWhite)),
                                    const SizedBox(width: 8.w),
                                    const Icon(Icons.arrow_forward_rounded, size: 20.sp),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20.h),
                    
                    // Dev mode info
                    Container(
                      padding: const EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: AppTheme.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                        border: Border.all(
                          color: AppTheme.success.withValues(alpha: 0.3),
                          width: 1.w,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 20.sp),
                          const SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              'Dev Mode: Just click Sign In to enter!',
                              style: AppTheme.bodySmall.copyWith(
                                color: AppTheme.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 28.h),
                    
                    // Sign up prompt
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account? ",
                            style: AppTheme.bodyMedium.copyWith(color: AppTheme.darkGray),
                          ),
                          TextButton(
                            onPressed: () => Get.toNamed('/register'),
                            child: Text(
                              'Sign Up',
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.primaryBlue,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

}
