import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:thexl_gym/core/providers/auth_provider.dart';
import 'package:thexl_gym/core/providers/auth_controller.dart';
import 'package:thexl_gym/core/routing/app_routes.dart';
import 'package:thexl_gym/core/theme/neon_theme.dart';
import 'package:thexl_gym/core/utils/validators.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';

const String DEFAULT_PASSWORD = 'TheXL@Gym2024!Secure';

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
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authProvider = AuthProvider();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _showUserDropdown = false;
  String? _selectedUserEmail;
  List<Map<String, dynamic>> _availableUsers = [];
  bool _loadingUsers = false;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  @override
  void initState() {
    super.initState();
    _initAnimations();
    _checkAutoLogin();
    _fetchUsers();
  }
  
  Future<void> _fetchUsers() async {
    setState(() => _loadingUsers = true);
    try {
      // Fetch users from public API endpoint for login seeding
      final response = await api.ApiService().get('/auth/users-for-login');
      final data = api.ApiService().handleResponse(response);
      
      List<Map<String, dynamic>> usersList = [];
      if (data is List) {
        usersList = List<Map<String, dynamic>>.from(
          (data as List).map((e) => e as Map<String, dynamic>)
        );
      } else if (data is Map && data['data'] != null && data['data'] is List) {
        usersList = List<Map<String, dynamic>>.from(
          (data['data'] as List).map((e) => e as Map<String, dynamic>)
        );
      }
      
      // Map users to the format we need for the dropdown
      // The API already returns the correct format with location_name
      _availableUsers = usersList.map((user) {
        final name = user['name'] ?? 
                     '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}'.trim() ?? 
                     'Unknown User';
        final role = user['role'] ?? 'member';
        final locationName = user['location_name'] ?? 
                            user['location'] ?? 
                            (user['location_id'] != null ? 'Location ${user['location_id']}' : 'All Locations');
        
        return {
          'email': user['email'] ?? '',
          'name': name,
          'role': role.toString(),
          'location': locationName,
        };
      }).where((u) => u['email'] != null && (u['email'] as String).isNotEmpty).toList();
      
      // Auto-select first user if available
      if (_availableUsers.isNotEmpty) {
        final firstUser = _availableUsers.first;
        _emailController.text = firstUser['email']!;
        _passwordController.text = DEFAULT_PASSWORD;
        _selectedUserEmail = firstUser['email']!;
      }
      
      print('✅ Loaded ${_availableUsers.length} users from API');
    } catch (e) {
      print('⚠️ Could not fetch users from API: $e');
      print('   Users can still manually enter their credentials.');
      // Don't show error to user, just silently fail - users can still type credentials manually
    } finally {
      if (mounted) {
        setState(() => _loadingUsers = false);
      }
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
        curve: Curves.easeOut,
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
    try {
      final authController = Get.find<AuthController>();
      final userRole = authController.currentUser?.role;
      
      if (userRole != null) {
        final route = AppRoutes.getInitialRoute(userRole);
        Get.offAllNamed(route);
      }
    } catch (e) {
      // Stay on login page
    }
  }
  
  void _handleUserSelect(String email) {
    final user = _availableUsers.firstWhere(
      (u) => u['email'] == email, 
      orElse: () => _availableUsers.isNotEmpty ? _availableUsers.first : {'email': email, 'name': 'User', 'role': '', 'location': ''}
    );
    setState(() {
      _selectedUserEmail = email;
      _emailController.text = user['email']!;
      _passwordController.text = DEFAULT_PASSWORD;
      _showUserDropdown = false;
    });
    // Show toast notification like web version
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected: ${user['name']}'),
        backgroundColor: NeonTheme.success,
        duration: const Duration(seconds: 1),
      ),
    );
  }
  
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    super.dispose();
  }
  
  Future<void> _login() async {
    final emailError = Validators.email(_emailController.text.trim());
    if (emailError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(emailError),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    final passwordError = Validators.password(_passwordController.text);
    if (passwordError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(passwordError),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);
    
    try {
      // Use AuthController directly for simpler flow
      final authController = Get.find<AuthController>();
      final success = await authController.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
      
      if (success) {
        // User data should already be loaded in AuthController after login
        // But let's verify it's there
        print('🔍 Checking user data after login...');
        print('   Current user: ${authController.currentUser}');
        print('   Is logged in: ${authController.isLoggedIn}');
        print('   User role: ${authController.currentUser?.role?.name}');
        
        // Small delay to ensure state is updated
        await Future.delayed(const Duration(milliseconds: 200));
        
        if (mounted) {
          final userRole = authController.currentUser?.role;
          
          if (authController.currentUser != null && userRole != null) {
            // Check if user needs to change password (first-time login)
            final requiresPasswordChange = authController.currentUser?.requiresPasswordChange ?? false;
            
            if (requiresPasswordChange) {
              print('🔐 First-time login detected. Redirecting to change password page.');
              if (mounted) {
                Get.offAllNamed(AppRoutes.changePasswordFirstLogin);
              }
              return;
            }
            
            final route = AppRoutes.getInitialRoute(userRole);
            print('✅ Login successful! Navigating to: $route for role: ${userRole.name}');
            
            // Show success message
            Get.snackbar(
              'Success',
              'Welcome back, ${authController.currentUser?.name ?? "User"}!',
              snackPosition: SnackPosition.TOP,
              backgroundColor: NeonTheme.success,
              colorText: Colors.white,
              duration: const Duration(seconds: 1),
            );
            
            // Navigate after a brief delay
            await Future.delayed(const Duration(milliseconds: 500));
            if (mounted) {
              Get.offAllNamed(route);
            }
          } else {
            print('❌ User role is null after login!');
            print('   Attempting to reload from storage...');
            
            // Try reloading from storage as fallback
            await authController.loadUserFromStorage();
            await Future.delayed(const Duration(milliseconds: 200));
            
            final retryRole = authController.currentUser?.role;
            if (retryRole != null && mounted) {
              final route = AppRoutes.getInitialRoute(retryRole);
              print('✅ Retry successful! Navigating to: $route');
              Get.offAllNamed(route);
            } else {
              print('❌ Still no role after retry');
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Login successful but could not determine your role. User data: ${authController.currentUser?.toJson()}'),
                    backgroundColor: Colors.orange,
                    duration: const Duration(seconds: 5),
                  ),
                );
              }
            }
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _authProvider.errorMessage?.isNotEmpty == true
                    ? _authProvider.errorMessage!
                    : 'Login failed. Please check your credentials.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Login error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: GestureDetector(
        onTap: () {
          if (_showUserDropdown) {
            setState(() => _showUserDropdown = false);
          }
          FocusScope.of(context).unfocus();
        },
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
                    'assets/images/male-boxer-posing-his-powerful-back.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.black,
                              NeonTheme.bgPrimary,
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
                  // "LOGIN HERE" Text Overlay on right side - Vertical
                  SafeArea(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: EdgeInsets.only(right: 20.w),
                        child: RotatedBox(
                          quarterTurns: -1, // Rotate 90 degrees counter-clockwise
                          child: Text(
                            'LOGIN HERE',
                            style: TextStyle(
                              fontSize: 32.sp,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4.w,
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
            
            // Form Section - Bottom Half with Member Flow Design
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: MediaQuery.of(context).size.height * 0.5,
              child: Container(
                decoration: BoxDecoration(
                  color: NeonTheme.bgPrimary,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
                ),
                child: SafeArea(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Quick User Select Dropdown - Premium Card Style
                          _buildUserDropdown(),
                          SizedBox(height: 20.h),
                          
                          // Email Field - Premium Card Style
                          _buildTextField(
                            controller: _emailController,
                            label: 'Email id',
                            prefixIcon: Icons.email_outlined,
                            hintText: 'Enter your email',
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) => Validators.email(value),
                          ),
                          SizedBox(height: 16.h),
                          
                          // Password Field - Premium Card Style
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
                            validator: (value) => Validators.password(value),
                          ),
                          SizedBox(height: 24.h),
                          
                          // Login Button - Premium Card Style
                          PremiumCard(
                            padding: EdgeInsets.zero,
                            borderRadius: 16,
                            accentColor: NeonTheme.neonBlue,
                            enableGlow: true,
                            onTap: _isLoading ? null : _login,
                            child: Container(
                              padding: EdgeInsets.symmetric(vertical: 16.h),
                              child: _isLoading
                                  ? Center(
                                      child: SizedBox(
                                        width: 24.w,
                                        height: 24.w,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.textPrimary),
                                        ),
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'SIGN IN',
                                          style: NeonTheme.titleLarge.copyWith(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w900,
                                            color: NeonTheme.textPrimary,
                                            letterSpacing: 1,
                                          ),
                                        ),
                                        SizedBox(width: 12.w),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          color: NeonTheme.textPrimary,
                                          size: 22.sp,
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          
                          SizedBox(height: 16.h),
                          
                          // Forgot Password Link - Centered
                          Center(
                            child: TextButton(
                              onPressed: () => Get.toNamed(AppRoutes.forgotPassword),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                              ),
                              child: Text(
                                'Forgot Password?',
                                style: NeonTheme.labelMedium.copyWith(
                                  color: NeonTheme.neonBlue,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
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
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData prefixIcon,
    String? hintText,
    TextInputType? keyboardType,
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
              keyboardType: keyboardType,
              validator: validator,
              style: NeonTheme.bodyMedium.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: NeonTheme.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: NeonTheme.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w400,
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
  
  Widget _buildUserDropdown() {
    // Only show dropdown if we have users loaded
    if (_loadingUsers) {
      return PremiumCard(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
        borderRadius: 16,
        accentColor: NeonTheme.neonBlue,
        enableGlow: false,
        child: Row(
          children: [
            SizedBox(
              width: 20.w,
              height: 20.w,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonBlue),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              'Loading users...',
              style: NeonTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: NeonTheme.textPrimary,
                fontSize: 15.sp,
              ),
            ),
          ],
        ),
      );
    }
    
    if (_availableUsers.isEmpty) {
      // Don't show dropdown if no users available
      return const SizedBox.shrink();
    }
    
    final selectedUser = _selectedUserEmail != null
        ? _availableUsers.firstWhere(
            (u) => u['email'] == _selectedUserEmail, 
            orElse: () => _availableUsers.first
          )
        : null;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Select User',
          style: NeonTheme.labelMedium.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: NeonTheme.textPrimary,
          ),
        ),
        SizedBox(height: 10.h),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            setState(() {
              _showUserDropdown = !_showUserDropdown;
            });
          },
          child: PremiumCard(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
            borderRadius: 16,
            accentColor: _showUserDropdown ? NeonTheme.neonBlue : null,
            enableGlow: _showUserDropdown,
            child: Row(
              children: [
                Icon(Icons.person_rounded, color: NeonTheme.neonBlue, size: 24.sp),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    selectedUser != null
                        ? selectedUser['name']!
                        : 'Select a user to auto-fill credentials',
                    style: NeonTheme.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: NeonTheme.textPrimary,
                      fontSize: 15.sp,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  _showUserDropdown ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: NeonTheme.neonBlue,
                  size: 28.sp,
                ),
              ],
            ),
          ),
        ),
        
        // Dropdown Menu
        if (_showUserDropdown) ...[
          SizedBox(height: 8.h),
          GestureDetector(
            onTap: () {
              // Prevent parent GestureDetector from closing dropdown
              // This allows taps inside dropdown to work
            },
            child: PremiumCard(
            padding: EdgeInsets.all(8.w),
            borderRadius: 16,
            accentColor: NeonTheme.neonBlue,
            enableGlow: false,
            child: Container(
            constraints: BoxConstraints(maxHeight: 300.h),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _availableUsers.length,
              itemBuilder: (context, index) {
                final user = _availableUsers[index];
                final isSelected = user['email'] == _selectedUserEmail;
                
                return InkWell(
                  onTap: () => _handleUserSelect(user['email']!),
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    margin: EdgeInsets.only(bottom: 4.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? NeonTheme.neonBlue.withOpacity(0.2)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                          Text(
                          user['name']!,
                          style: NeonTheme.bodyMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: NeonTheme.textPrimary,
                            fontSize: 15.sp,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          user['email']!,
                          style: NeonTheme.bodySmall.copyWith(
                            color: NeonTheme.textSecondary,
                            fontSize: 12.sp,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonBlue.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Text(
                                user['role']!,
                                style: NeonTheme.labelSmall.copyWith(
                                  color: NeonTheme.neonBlue,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Text(
                                user['location']!,
                                style: NeonTheme.bodySmall.copyWith(
                                  color: NeonTheme.textSecondary,
                                  fontSize: 11.sp,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            ),
            ),
          ),
        ],
      ],
    );
  }
}
