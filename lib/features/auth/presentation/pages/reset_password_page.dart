import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/routing/app_routes.dart';

class ResetPasswordPage extends StatefulWidget {
  final String token;
  final String email;

  const ResetPasswordPage({
    super.key,
    required this.token,
    required this.email,
  });

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _passwordReset = false;
  
  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    
    _animController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    
    _animController.forward();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final response = await ApiService().post(
        '/auth/reset-password',
        body: {
          'token': widget.token,
          'password': _passwordController.text,
          'password_confirmation': _confirmPasswordController.text,
          'email': widget.email,
        },
      );
      
      final responseData = ApiService().handleResponse(response);
      
      if (response.statusCode == 200 || response.statusCode == 201 || responseData['success'] == true || responseData['ok'] == true) {
        setState(() {
          _passwordReset = true;
        });
        
        if (mounted) {
          Get.snackbar(
            'Success',
            'Password has been reset successfully',
            snackPosition: SnackPosition.TOP,
            backgroundColor: NeonTheme.success,
            colorText: Colors.white,
          );
          
          await Future.delayed(const Duration(seconds: 2));
          if (mounted) {
            Get.offAllNamed(AppRoutes.login);
          }
        }
      } else {
        throw Exception(responseData['message'] ?? 'Failed to reset password');
      }
    } catch (e) {
      if (mounted) {
        Get.snackbar(
          'Error',
          e.toString().replaceAll('Exception: ', ''),
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.error,
          colorText: Colors.white,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF000000),
                const Color(0xFF0D0D0D),
                const Color(0xFF1A1A2E),
                const Color(0xFF000000),
              ],
              stops: const [0.0, 0.3, 0.7, 1.0],
            ),
          ),
          child: SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: 20.h),
                      
                      // Back button
                      Align(
                        alignment: Alignment.topLeft,
                        child: IconButton(
                          icon: Icon(Icons.arrow_back, color: Colors.white, size: 28.sp),
                          onPressed: () => Get.back(),
                        ),
                      ),
                      
                      SizedBox(height: 40.h),
                      
                      // Logo
                      Center(
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 100.w,
                          height: 100.w,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.fitness_center,
                              size: 80.w,
                              color: NeonTheme.neonBlue,
                            );
                          },
                        ),
                      ),
                      
                      SizedBox(height: 40.h),
                      
                      // Icon
                      Icon(
                        _passwordReset ? Icons.check_circle_outline : Icons.lock_outline,
                        size: 80.sp,
                        color: _passwordReset ? NeonTheme.success : NeonTheme.neonBlue,
                      ),
                      SizedBox(height: 24.h),
                      
                      // Title
                      Text(
                        _passwordReset ? 'Password Reset Successful' : 'Create New Password',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28.sp,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Text(
                        _passwordReset
                            ? 'Your password has been reset successfully. Redirecting to login...'
                            : 'Create a new secure password for ${widget.email}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: Colors.white.withOpacity(0.6),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 40.h),
                      
                      if (!_passwordReset) ...[
                        // New Password Field
                        _buildTextField(
                          controller: _passwordController,
                          label: 'New Password',
                          prefixIcon: Icons.lock_outline,
                          hintText: '••••••••',
                          obscureText: _obscurePassword,
                          suffixIcon: _obscurePassword ? Icons.visibility_off : Icons.visibility,
                          onSuffixIconTap: () {
                            setState(() => _obscurePassword = !_obscurePassword);
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter a password';
                            }
                            final passwordError = Validators.password(value);
                            return passwordError;
                          },
                        ),
                        SizedBox(height: 20.h),
                        
                        // Confirm Password Field
                        _buildTextField(
                          controller: _confirmPasswordController,
                          label: 'Confirm New Password',
                          prefixIcon: Icons.lock_outline,
                          hintText: '••••••••',
                          obscureText: _obscureConfirmPassword,
                          suffixIcon: _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                          onSuffixIconTap: () {
                            setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please confirm your password';
                            }
                            if (value != _passwordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 40.h),
                        
                        // Reset Button
                        Container(
                          height: 56.h,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [NeonTheme.neonBlue, NeonTheme.neonBlue.withOpacity(0.7)],
                            ),
                            borderRadius: BorderRadius.circular(16.r),
                            boxShadow: [
                              BoxShadow(
                                color: NeonTheme.neonBlue.withOpacity(0.4),
                                blurRadius: 20,
                                offset: Offset(0, 10.h),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: _isLoading ? null : _submit,
                              borderRadius: BorderRadius.circular(16.r),
                              child: Center(
                                child: _isLoading
                                    ? SizedBox(
                                        width: 24.w,
                                        height: 24.w,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Reset Password',
                                            style: TextStyle(
                                              fontSize: 18.sp,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                          SizedBox(width: 12.w),
                                          Icon(
                                            Icons.lock_reset_rounded,
                                            color: Colors.white,
                                            size: 24.sp,
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ],
                      
                      if (_passwordReset) ...[
                        Container(
                          height: 56.h,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [NeonTheme.neonBlue, NeonTheme.neonBlue.withOpacity(0.7)],
                            ),
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => Get.offAllNamed(AppRoutes.login),
                              borderRadius: BorderRadius.circular(16.r),
                              child: Center(
                                child: Text(
                                  'Go to Login',
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData prefixIcon,
    String? hintText,
    bool obscureText = false,
    IconData? suffixIcon,
    VoidCallback? onSuffixIconTap,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        SizedBox(height: 10.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: Colors.white.withOpacity(0.15),
              width: 1.5,
            ),
          ),
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            validator: validator,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: TextStyle(
                color: Colors.white.withOpacity(0.4),
                fontSize: 16.sp,
              ),
              prefixIcon: Padding(
                padding: EdgeInsets.only(left: 16.w, right: 12.w),
                child: Icon(prefixIcon, color: NeonTheme.neonBlue, size: 24.sp),
              ),
              suffixIcon: suffixIcon != null && onSuffixIconTap != null
                  ? IconButton(
                      icon: Icon(suffixIcon, color: Colors.white.withOpacity(0.7), size: 24.sp),
                      onPressed: onSuffixIconTap,
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
            ),
          ),
        ),
      ],
    );
  }
}
