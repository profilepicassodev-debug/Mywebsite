import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:thexl_gym/core/constants/app_constants.dart';
import 'package:thexl_gym/core/providers/auth_provider.dart';
import 'package:thexl_gym/core/theme/app_theme.dart';
import 'package:thexl_gym/core/theme/colors.dart';
import 'package:thexl_gym/core/utils/validators.dart';
import 'package:thexl_gym/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:thexl_gym/features/auth/presentation/widgets/social_auth_buttons.dart';
import 'package:thexl_gym/features/auth/presentation/widgets/auth_header.dart';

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
      final success = await _authProvider.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      
      if (success) {
        _navigateToDashboard();
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _authProvider.errorMessage.isNotEmpty
                    ? _authProvider.errorMessage
                    : 'Login failed. Please try again.',
              ),
              backgroundColor: Theme.of(context).errorColor,
            ),
          );
        }
      }
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message ?? 'An error occurred'),
            backgroundColor: Theme.of(context).errorColor,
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
    return Scaffold(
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
                    color: AppColors.primary,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'The XL Gym',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 32.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Welcome back! Please login to continue',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 40.h),
                  
                  // Email Field
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your email';
                      }
                      if (!GetUtils.isEmail(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 16.h),
                  
                  // Password Field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter your password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 24.h),
                  
                  // Login Button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      backgroundColor: AppColors.primary,
                      disabledBackgroundColor: Colors.grey[400],
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Login',
                            style: GoogleFonts.poppins(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                  SizedBox(height: 16.h),
                  
                  // Forgot Password
                  TextButton(
                    onPressed: () {
                      // TODO: Implement forgot password
                    },
                    child: Text(
                      'Forgot Password?',
                      style: GoogleFonts.poppins(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  
                  // Version Info
                  SizedBox(height: 40.h),
                  Text(
                    'v1.0.0',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: Colors.grey[500],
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
    final safeContext = context; // capture context before async gap
    
    final email = _emailController.text.trim().isEmpty ? 'user@thexlgym.com' : _emailController.text.trim();
    final password = _passwordController.text.isEmpty ? 'password' : _passwordController.text;
    
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: EdgeInsets.all(32.w),
          decoration: BoxDecoration(
            color: AppTheme.pureWhite,
            borderRadius: BorderRadius.circular(AppTheme.radiusXL),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AppTheme.primaryBlue),
              SizedBox(height: 20.h),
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
    
    Navigator.of(safeContext, rootNavigator: true).pop();
    
    if (success) {
      // Navigate based on role
      final route = AppRouter.getInitialRoute(widget.selectedRole ?? UserRole.member);
      Get.offAllNamed(route);
    }
  }

  // Handle login with email and password
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final success = await _authProvider.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      
      if (success && mounted) {
        _navigateToDashboard();
      } else if (mounted) {
        // Show error message if login fails
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_authProvider.errorMessage),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('An error occurred. Please try again.'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  
  // Handle social login
  Future<void> _handleSocialLogin(String provider) async {
    setState(() => _isLoading = true);
    
    try {
      bool success = false;
      
      switch (provider) {
        case 'google':
          success = await _authProvider.signInWithGoogle();
          break;
        case 'facebook':
          success = await _authProvider.signInWithFacebook();
          break;
        case 'apple':
          success = await _authProvider.signInWithApple();
          break;
      }
      
      if (success && mounted) {
        _navigateToDashboard();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to sign in with $provider: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
  
  // Navigate to forgot password screen
  void _navigateToForgotPassword() {
    // TODO: Implement forgot password navigation
    Get.toNamed('/forgot-password');
  }
  
  // Navigate to sign up screen
  void _navigateToSignUp() {
    // TODO: Implement sign up navigation
    Get.toNamed('/register');
  }
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header with logo and welcome text
                AuthHeader(
                  title: 'Welcome Back!',
                  subtitle: 'Sign in to continue to TheXL Gym',
                  showBackButton: widget.showBackButton,
                ),
                
                const SizedBox(height: 32.0),
                
                // Email field
                AuthTextField(
                  controller: _emailController,
                  label: 'Email Address',
                  hint: 'Enter your email',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: Validators.email,
                  prefixIcon: Icon(Icons.email_outlined, color: theme.hintColor),
                ),
                
                const SizedBox(height: 16.0),
                
                // Password field
                AuthTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Enter your password',
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  validator: (value) => Validators.requiredField(value, 'Password'),
                  prefixIcon: Icon(Icons.lock_outline, color: theme.hintColor),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      color: theme.hintColor,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  onFieldSubmitted: (_) => _login(),
                ),
                
                // Remember me and forgot password row
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Remember me checkbox
                      Row(
                        children: [
                          Checkbox(
                            value: _keepMeLoggedIn,
                            onChanged: (value) => setState(() => _keepMeLoggedIn = value ?? false),
                            activeColor: AppTheme.primaryBlue,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          const Text('Remember me', style: TextStyle(fontSize: 14)),
                        ],
                      ),
                      
                      // Forgot password button
                      TextButton(
                        onPressed: _navigateToForgotPassword,
                        child: const Text(
                          'Forgot Password?',
                          style: TextStyle(
                            color: AppTheme.primaryBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24.0),
                
                // Sign in button
                ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryBlue,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Sign In',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
                
                const SizedBox(height: 24.0),
                
                // Or continue with divider
                const OrDivider(),
                
                const SizedBox(height: 24.0),
                
                // Social auth buttons
                SocialAuthButtons(
                  onGooglePressed: () => _handleSocialLogin('google'),
                  onApplePressed: () => _handleSocialLogin('apple'),
                  onFacebookPressed: () => _handleSocialLogin('facebook'),
                  buttonHeight: 48.0,
                  borderRadius: 12.0,
                  spacing: 16.0,
                ),
                
                const SizedBox(height: 24.0),
                
                // Sign up prompt
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account? ",
                      style: TextStyle(color: AppTheme.darkGray),
                    ),
                    GestureDetector(
                      onTap: _navigateToSignUp,
                      child: const Text(
                        'Sign Up',
                        style: TextStyle(
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Auth header widget
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showBackButton;
  
  const AuthHeader({
    Key? key,
    required this.title,
    required this.subtitle,
    this.showBackButton = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showBackButton) ...[
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, size: 20),
            onPressed: () => Navigator.of(context).pop(),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
          const SizedBox(height: 16.0),
        ],
        
        // App logo
        Center(
          child: Image.asset(
            'assets/images/logo.png', // Make sure to add your logo asset
            height: 80,
            width: 80,
            fit: BoxFit.contain,
          ),
        ),
        
        const SizedBox(height: 24.0),
        
        // Title
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppTheme.softBlack,
          ),
        ),
        
        const SizedBox(height: 8.0),
        
        // Subtitle
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 16,
            color: AppTheme.mediumGray,
          ),
        ),
      ],
    );
  }
}
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
        elevation: 0,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'Welcome Back',
                        style: textTheme.headline4?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onBackground,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Sign in to continue to TheXL Gym',
                        style: textTheme.subtitle1?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 40.h),

              // Email field
              FadeTransition(
                opacity: _fadeAnimation,
                child: AuthTextField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'Enter your email',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: Validators.email,
                ),
              ),

              SizedBox(height: 16.h),

              // Password field
              FadeTransition(
                opacity: _fadeAnimation,
                child: AuthTextField(
                  controller: _passwordController,
                  label: 'Password',
                  hint: 'Enter your password',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  validator: Validators.password,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
              ),

              // Remember me and forgot password
              FadeTransition(
                opacity: _fadeAnimation,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Remember me
                      Row(
                        children: [
                          Checkbox(
                            value: _keepMeLoggedIn,
                            onChanged: (value) {
                              setState(() {
                                _keepMeLoggedIn = value ?? false;
                              });
                            },
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          Text(
                            'Remember me',
                            style: textTheme.bodyText2,
                          ),
                        ],
                      ),
    );
  }

}
