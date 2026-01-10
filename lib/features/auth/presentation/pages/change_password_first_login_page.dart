import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/providers/auth_controller.dart';

class ChangePasswordFirstLoginPage extends StatefulWidget {
  const ChangePasswordFirstLoginPage({super.key});

  @override
  State<ChangePasswordFirstLoginPage> createState() => _ChangePasswordFirstLoginPageState();
}

class _ChangePasswordFirstLoginPageState extends State<ChangePasswordFirstLoginPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  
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
      final authController = Get.find<AuthController>();
      final currentUser = authController.currentUser;
      
      if (currentUser == null || currentUser.email == null) {
        throw Exception('User session not found. Please log in again.');
      }
      
      final response = await ApiService().post(
        '/auth/change-password',
        body: {
          'current_password': 'xlgym123', // Default password for first-time login
          'new_password': _passwordController.text,
          'new_password_confirmation': _confirmPasswordController.text,
        },
      );
      
      final responseData = ApiService().handleResponse(response);
      
      if (response.statusCode == 200 || response.statusCode == 201 || responseData['success'] == true || responseData['ok'] == true) {
        if (mounted) {
          Get.snackbar(
            'Success',
            'Password has been updated successfully',
            snackPosition: SnackPosition.TOP,
            backgroundColor: NeonTheme.success,
            colorText: Colors.white,
          );
          
          // Reload user data to clear the requires_password_change flag
          await authController.loadUserFromStorage();
          
          await Future.delayed(const Duration(milliseconds: 500));
          if (mounted) {
            final userRole = authController.currentUser?.role;
            if (userRole != null) {
              final route = AppRoutes.getInitialRoute(userRole);
              Get.offAllNamed(route);
            } else {
              Get.offAllNamed(AppRoutes.login);
            }
          }
        }
      } else {
        throw Exception(responseData['message'] ?? 'Failed to update password');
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
      backgroundColor: const Color(0xFF1A1A2E),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image - Top Half
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MediaQuery.of(context).size.height * 0.5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/young-beautiful-sportive-girl-posing-dark-wall.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF000000),
                              const Color(0xFF1A1A2E),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  // Dark overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.3),
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                  // Logo on top left
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Image.asset(
                          'assets/videos/TheXlGymlogo.png',
                          width: 60.w,
                          height: 60.w,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.fitness_center,
                              color: Colors.white.withOpacity(0.9),
                              size: 40.sp,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  // "CREATE PASSWORD" Text Overlay on right side - Vertical
                  SafeArea(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: EdgeInsets.only(right: 20.w),
                        child: RotatedBox(
                          quarterTurns: -1,
                          child: Text(
                            'CREATE PASSWORD',
                            style: TextStyle(
                              fontSize: 28.sp,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3.w,
                              foreground: Paint()
                                ..shader = LinearGradient(
                                  colors: [
                                    Colors.white.withOpacity(0.9),
                                    NeonTheme.neonBlue.withOpacity(0.9),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ).createShader(
                                  const Rect.fromLTWH(0, 0, 200, 70),
                                ),
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.5),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Form Section - Bottom Half
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: MediaQuery.of(context).size.height * 0.5,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
                ),
                child: SafeArea(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'This is your first login. Please create a secure password.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15.sp,
                                color: Colors.white.withOpacity(0.8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 24.h),
                            
                            // New Password Field
                            _buildTextField(
                              controller: _passwordController,
                              label: 'Enter Your Password',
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
                            SizedBox(height: 16.h),
                            
                            // Confirm Password Field
                            _buildTextField(
                              controller: _confirmPasswordController,
                              label: 'Confirm Your Password',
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
                            SizedBox(height: 32.h),
                            
                            // Update Button Row
                            Row(
                              children: [
                                Expanded(
                                  child: TextButton(
                                    onPressed: null, // Disabled for first-time login
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.symmetric(vertical: 16.h),
                                    ),
                                    child: Text(
                                      'Cancel',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.3),
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 16.w),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _isLoading ? null : _submit,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: NeonTheme.neonBlue,
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(vertical: 16.h),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12.r),
                                      ),
                                    ),
                                    child: _isLoading
                                        ? SizedBox(
                                            width: 20.w,
                                            height: 20.w,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                            ),
                                          )
                                        : Text(
                                            'Proceed',
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              fontWeight: FontWeight.w700,
                                            ),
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
                ),
              ),
            ),
          ],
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
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: Colors.white.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Semantics(
            identifier: label.toLowerCase().replaceAll(' ', '_'),
            label: label,
            child: TextFormField(
              controller: controller,
              obscureText: obscureText,
              validator: validator,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withOpacity(0.5),
                ),
                prefixIcon: Padding(
                  padding: EdgeInsets.only(left: 16.w, right: 12.w),
                  child: Icon(prefixIcon, color: NeonTheme.neonBlue, size: 22.sp),
                ),
                suffixIcon: suffixIcon != null && onSuffixIconTap != null
                    ? IconButton(
                        icon: Icon(suffixIcon, color: Colors.white.withOpacity(0.6), size: 22.sp),
                        onPressed: onSuffixIconTap,
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
