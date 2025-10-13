import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/models/user_role.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/animations/app_animations.dart';
import '../../../../core/widgets/app_logo_enhanced.dart';
import '../../../../core/providers/auth_controller.dart';

class RoleSelectionPage extends StatefulWidget {
  const RoleSelectionPage({super.key});

  @override
  State<RoleSelectionPage> createState() => _RoleSelectionPageState();
}

class _RoleSelectionPageState extends State<RoleSelectionPage> with TickerProviderStateMixin {
  UserRole? _selectedRole;
  int? _hoveredIndex;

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
            colors: [
              AppTheme.pureBlack,
              AppTheme.charcoal,
              AppTheme.softBlack,
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: 20.h),
                        
                        // Header with Animated Logo
                        SlideInAnimation(
                          direction: SlideDirection.down,
                          child: Column(
                            children: [
                              // Animated Logo
                              AppLogoEnhanced(
                                size: 80.w,
                                animate: true,
                              ),
                              
                              SizedBox(height: 20.h),
                              
                              // Title with Shimmer
                              ShaderMask(
                                shaderCallback: (bounds) {
                                  return const LinearGradient(
                                    colors: [
                                      AppTheme.primaryBlue,
                                      AppTheme.accentBlue,
                                      AppTheme.primaryBlue,
                                    ],
                                  ).createShader(bounds);
                                },
                                child: Text(
                                  'Welcome to TheXL',
                                  style: TextStyle(
                                    fontSize: 28.sp,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                              
                              SizedBox(height: 10.h),
                              
                              // Subtitle
                              Text(
                                'Select your role to continue',
                                style: AppTheme.bodyLarge.copyWith(
                                  color: AppTheme.pureWhite.withValues(alpha: 0.7),
                                  fontSize: 14.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        SizedBox(height: 32.h),
                        
                        // Role Cards Grid with Staggered Animation
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12.w,
                            mainAxisSpacing: 14.h,
                            childAspectRatio: 0.78, // Carefully calculated: width/height ratio
                          ),
                          itemCount: UserRole.values.length,
                          itemBuilder: (context, index) {
                            final role = UserRole.values[index];
                            return _buildAnimatedRoleCard(role, index);
                          },
                        ),
                        
                        SizedBox(height: 24.h),
                        
                        // Continue Button (appears when role selected)
                        if (_selectedRole != null)
                          ScaleInAnimation(
                            child: SizedBox(
                              width: double.infinity,
                              child: AnimatedButton(
                                onPressed: () => _navigateToLogin(_selectedRole!),
                                color: AppTheme.primaryBlue,
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Continue as ${_selectedRole!.displayName}',
                                      style: AppTheme.titleMedium.copyWith(
                                        color: AppTheme.pureWhite,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      color: AppTheme.pureWhite,
                                      size: 20.sp,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        
                        SizedBox(height: 20.h),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedRoleCard(UserRole role, int index) {
    final isSelected = _selectedRole == role;
    final isHovered = _hoveredIndex == index;
    
    // Staggered delay
    final delay = Duration(milliseconds: 100 * index);
    
    return SlideInAnimation(
      direction: index % 2 == 0 ? SlideDirection.left : SlideDirection.right,
      duration: const Duration(milliseconds: 600),
      delay: delay,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hoveredIndex = index),
        onExit: (_) => setState(() => _hoveredIndex = null),
        child: GestureDetector(
          onTap: () => setState(() => _selectedRole = role),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            transform: Matrix4.identity()
              ..rotateZ((isSelected ? 0.02 : 0) * (index % 2 == 0 ? -1 : 1))
              ..scale(isSelected ? 1.03 : (isHovered ? 1.01 : 1.0)),
            child: Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? AppTheme.primaryGradient
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.pureWhite.withValues(alpha: 0.1),
                          AppTheme.pureWhite.withValues(alpha: 0.05),
                        ],
                      ),
                borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.primaryBlue
                      : AppTheme.pureWhite.withValues(alpha: isHovered ? 0.3 : 0.1),
                  width: isSelected ? 2.5 : 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? AppTheme.primaryBlue.withValues(alpha: 0.4)
                        : Colors.black.withValues(alpha: 0.2),
                    blurRadius: isSelected ? 20 : 10,
                    offset: Offset(0, isSelected ? 8 : 4),
                    spreadRadius: isSelected ? 1 : 0,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Animated Icon
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.pureWhite.withValues(alpha: 0.2)
                          : AppTheme.primaryBlue.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getRoleIcon(role),
                      size: 28.sp,
                      color: isSelected ? AppTheme.pureWhite : AppTheme.primaryBlue,
                    ),
                  ),
                  
                  SizedBox(height: 10.h),
                  
                  // Role Name
                  Text(
                    role.displayName,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.titleMedium.copyWith(
                      color: isSelected ? AppTheme.pureWhite : AppTheme.pureWhite.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w700,
                      fontSize: 15.sp,
                    ),
                  ),
                  
                  SizedBox(height: 5.h),
                  
                  // Description
                  Text(
                    role.description,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.bodySmall.copyWith(
                      color: isSelected ? AppTheme.pureWhite.withValues(alpha: 0.8) : AppTheme.pureWhite.withValues(alpha: 0.6),
                      fontSize: 10.sp,
                      height: 1.3.h,
                    ),
                  ),
                  
                  // Selection Indicator
                  if (isSelected) ...[
                    SizedBox(height: 8.h),
                    BounceInAnimation(
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                        decoration: BoxDecoration(
                          color: AppTheme.pureWhite,
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_rounded,
                              size: 14.sp,
                              color: AppTheme.primaryBlue,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              'Selected',
                              style: AppTheme.labelSmall.copyWith(
                                color: AppTheme.primaryBlue,
                                fontWeight: FontWeight.w700,
                                fontSize: 10.sp,
                              ),
                            ),
                          ],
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
    );
  }

  IconData _getRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Icons.admin_panel_settings_rounded;
      case UserRole.trainer:
        return Icons.fitness_center_rounded;
      case UserRole.nutritionist:
        return Icons.restaurant_menu_rounded;
      case UserRole.member:
        return Icons.person_rounded;
      case UserRole.caffe:
        return Icons.local_cafe_rounded;
      case UserRole.frontDesk:
        return Icons.desk_rounded;
    }
  }

  void _navigateToLogin(UserRole role) {
    // Navigate directly to role-specific dashboard
    String route;
    switch (role) {
      case UserRole.admin:
        route = '/admin-dashboard';
        break;
      case UserRole.trainer:
        route = '/trainer-dashboard';
        break;
      case UserRole.nutritionist:
        route = '/nutritionist-dashboard';
        break;
      case UserRole.member:
        route = '/member-dashboard';
        break;
      case UserRole.caffe:
        route = '/cafe-dashboard';
        break;
      case UserRole.frontDesk:
        route = '/front-desk-dashboard';
        break;
    }
    
    // Update auth controller with selected role first
    final authController = Get.find<AuthController>();
    authController.login('user@thexlgym.com', 'password', role);
    
    // Navigate to role-specific dashboard
    Get.offAllNamed(route);
  }
}
