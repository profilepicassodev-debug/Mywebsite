import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/models/user_role.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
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
    return GlassScaffold(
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
                    padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: 40.h),
                        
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
                              
                              // Title with subtle glow only on letters
                              Text(
                                'Welcome to TheXL',
                                style: TextStyle(
                                  fontSize: 32.sp,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  letterSpacing: 2,
                                  shadows: [
                                    Shadow(
                                      color: Colors.blue.withValues(alpha: 0.6),
                                      blurRadius: 8,
                                      offset: const Offset(0, 0),
                                    ),
                                  ],
                                ),
                              ),
                              
                              SizedBox(height: 10.h),
                              
                              // Subtitle - clean without glow
                              Text(
                                'Select your role to continue',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.white.withValues(alpha: 0.8),
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        SizedBox(height: 40.h),
                        
                        // Role Cards Grid with improved spacing
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12.w,
                              mainAxisSpacing: 16.h,
                              childAspectRatio: 0.9,
                            ),
                            itemCount: UserRole.values.length,
                            itemBuilder: (context, index) {
                              final role = UserRole.values[index];
                              return _buildAnimatedRoleCard(role, index);
                            },
                          ),
                        ),
                        
                        SizedBox(height: 32.h),
                        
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
                        
                        SizedBox(height: 32.h),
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
              ..scaleByDouble(isSelected ? 1.03 : (isHovered ? 1.01 : 1.0), isSelected ? 1.03 : (isHovered ? 1.01 : 1.0), 1.0, 1.0),
            child: Container(
              padding: EdgeInsets.all(8.w),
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
                  // Icon without round background
                  Icon(
                    _getRoleIcon(role),
                    size: 32.sp,
                    color: isSelected ? AppTheme.pureWhite : AppTheme.primaryBlue,
                  ),
                  
                  SizedBox(height: 6.h),
                  
                  // Role Name
                  Text(
                    role.displayName,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected ? AppTheme.pureWhite : AppTheme.pureWhite.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w700,
                      fontSize: 15.sp,
                      letterSpacing: 0.5,
                    ),
                  ),
                  
                  SizedBox(height: 4.h),
                  
                  // Description
                  Text(
                    role.description,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected ? AppTheme.pureWhite.withValues(alpha: 0.8) : AppTheme.pureWhite.withValues(alpha: 0.6),
                      fontSize: 10.sp,
                      height: 1.2,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  
                  // Selection Indicator - clean without glow
                  if (isSelected) ...[
                    SizedBox(height: 10.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: AppTheme.pureWhite,
                        borderRadius: BorderRadius.circular(20.r),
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
                            style: TextStyle(
                              color: AppTheme.primaryBlue,
                              fontWeight: FontWeight.w700,
                              fontSize: 10.sp,
                            ),
                          ),
                        ],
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
      case UserRole.ptManager:
        return Icons.manage_accounts_rounded;
      case UserRole.floorSupervisor:
        return Icons.supervisor_account_rounded;
      case UserRole.operations:
        return Icons.business_center_rounded;
      case UserRole.backOffice:
        return Icons.work_outline_rounded;
      case UserRole.accountant:
        return Icons.account_balance_rounded;
      case UserRole.maintenance:
        return Icons.build_rounded;
      case UserRole.housekeeping:
        return Icons.cleaning_services_rounded;
      case UserRole.assistantManager:
        return Icons.assistant_rounded;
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
      case UserRole.ptManager:
        route = '/pt-manager-dashboard';
        break;
      case UserRole.floorSupervisor:
        route = '/floor-supervisor-dashboard';
        break;
      case UserRole.operations:
        route = '/operations-dashboard';
        break;
      case UserRole.backOffice:
        route = '/back-office-dashboard';
        break;
      case UserRole.accountant:
        route = '/accountant-dashboard';
        break;
      case UserRole.maintenance:
        route = '/maintenance-dashboard';
        break;
      case UserRole.housekeeping:
        route = '/housekeeping-dashboard';
        break;
      case UserRole.assistantManager:
        route = '/assistant-manager-dashboard';
        break;
    }
    
    // Update auth controller with selected role first
    final authController = Get.find<AuthController>();
    authController.loginWithRole('user@thexlgym.com', 'password', role);
    
    // Navigate to role-specific dashboard
    Get.offAllNamed(route);
  }
}
