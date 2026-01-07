import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/widgets/premium_card.dart';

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
          child: Stack(
            children: [
              // Logo on top left
              SafeArea(
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Image.asset(
                      'assets/videos/TheXlGymlogo.png',
                      width: 80.w,
                      height: 80.w,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.fitness_center,
                          color: NeonTheme.neonBlue,
                          size: 48.sp,
                        );
                      },
                    ),
                  ),
                ),
              ),
              
              // Back button
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: EdgeInsets.all(16.w),
                    child: IconButton(
                      onPressed: () => Get.back(),
                      icon: Icon(
                        Icons.arrow_back,
                        color: NeonTheme.textSecondary,
                        size: 24.sp,
                      ),
                    ),
                  ),
                ),
              ),
              
              // Main content
              SafeArea(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 40.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: 100.h), // Space for top logo
                        
                        // Content wrapped in PremiumCard
                        PremiumCard(
                          padding: EdgeInsets.all(32.w),
                          borderRadius: 32,
                          accentColor: _passwordReset ? NeonTheme.neonGreen : NeonTheme.neonBlue,
                          enableGlow: true,
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Icon
                                Icon(
                                  _passwordReset ? Icons.check_circle_outline : Icons.lock_outline,
                                  size: 80.sp,
                                  color: _passwordReset ? NeonTheme.neonGreen : NeonTheme.neonBlue,
                                ),
                                SizedBox(height: 24.h),
                                
                                Text(
                                  _passwordReset
                                      ? 'Your password has been reset successfully. Redirecting to login...'
                                      : 'Create a new secure password for ${widget.email}',
                                  textAlign: TextAlign.center,
                                  style: NeonTheme.bodyLarge.copyWith(
                                    fontSize: 15.sp,
                                    color: NeonTheme.textSecondary,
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
                                  
                                  // Reset Button with PremiumCard
                                  PremiumCard(
                                    padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 18.h),
                                    borderRadius: 20,
                                    accentColor: NeonTheme.neonBlue,
                                    enableGlow: true,
                                    onTap: _isLoading ? null : _submit,
                                    child: _isLoading
                                        ? Center(
                                            child: SizedBox(
                                              width: 24.w,
                                              height: 24.w,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.textPrimary),
                                              ),
                                            ),
                                          )
                                        : Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                'RESET PASSWORD',
                                                style: NeonTheme.titleLarge.copyWith(
                                                  fontSize: 18.sp,
                                                  fontWeight: FontWeight.w900,
                                                  color: NeonTheme.textPrimary,
                                                ),
                                              ),
                                              SizedBox(width: 12.w),
                                              Icon(
                                                Icons.lock_reset_rounded,
                                                color: NeonTheme.textPrimary,
                                                size: 24.sp,
                                              ),
                                            ],
                                          ),
                                  ),
                                ],
                                
                                if (_passwordReset) ...[
                                  PremiumCard(
                                    padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 18.h),
                                    borderRadius: 20,
                                    accentColor: NeonTheme.neonGreen,
                                    enableGlow: true,
                                    onTap: () => Get.offAllNamed(AppRoutes.login),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'GO TO LOGIN',
                                          style: NeonTheme.titleLarge.copyWith(
                                            fontSize: 18.sp,
                                            fontWeight: FontWeight.w900,
                                            color: NeonTheme.textPrimary,
                                          ),
                                        ),
                                        SizedBox(width: 12.w),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          color: NeonTheme.textPrimary,
                                          size: 24.sp,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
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
          style: NeonTheme.labelMedium.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: NeonTheme.textPrimary,
          ),
        ),
        SizedBox(height: 10.h),
        PremiumCard(
          padding: EdgeInsets.zero,
          borderRadius: 16,
          accentColor: NeonTheme.neonBlue,
          enableGlow: false,
          child: Semantics(
            identifier: label.toLowerCase().replaceAll(' ', '_'),
            label: label,
            child: TextFormField(
              controller: controller,
              obscureText: obscureText,
              validator: validator,
              style: NeonTheme.bodyMedium.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: NeonTheme.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: NeonTheme.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: NeonTheme.textSecondary,
                ),
                prefixIcon: Padding(
                  padding: EdgeInsets.only(left: 16.w, right: 12.w),
                  child: Icon(prefixIcon, color: NeonTheme.neonBlue, size: 24.sp),
                ),
                suffixIcon: suffixIcon != null && onSuffixIconTap != null
                    ? IconButton(
                        icon: Icon(suffixIcon, color: NeonTheme.textSecondary, size: 24.sp),
                        onPressed: onSuffixIconTap,
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
