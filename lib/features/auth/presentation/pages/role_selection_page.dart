import 'package:flutter/material.dart';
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
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  
                  // Header with Animated Logo
                  SlideInAnimation(
                    direction: SlideDirection.down,
                    child: Column(
                      children: [
                        // Animated Logo
                        const AppLogoEnhanced(
                          size: 100,
                          animate: true,
                        ),
                        
                        const SizedBox(height: 24),
                        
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
                          child: const Text(
                            'Welcome to TheXL',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // Subtitle
                        Text(
                          'Select your role to continue',
                          style: AppTheme.bodyLarge.copyWith(
                            color: AppTheme.pureWhite.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Role Cards Grid with Staggered Animation
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 1.15, // Increased to 1.15 to fix 32px overflow
                    ),
                    itemCount: UserRole.values.length,
                    itemBuilder: (context, index) {
                      final role = UserRole.values[index];
                      return _buildAnimatedRoleCard(role, index);
                    },
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Continue Button (appears when role selected)
                  if (_selectedRole != null)
                    ScaleInAnimation(
                      child: SizedBox(
                        width: double.infinity,
                        child: AnimatedButton(
                          onPressed: () => _navigateToLogin(_selectedRole!),
                          color: AppTheme.primaryBlue,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Continue as ${_selectedRole!.displayName}',
                                style: AppTheme.titleMedium.copyWith(
                                  color: AppTheme.pureWhite,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                color: AppTheme.pureWhite,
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
              ..scale(isSelected ? 1.05 : (isHovered ? 1.02 : 1.0)),
            child: Container(
              padding: const EdgeInsets.all(14), // Reduced from 20 to 14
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
                  width: isSelected ? 3 : 2,
                ),
                boxShadow: [
                    BoxShadow(
                      color: isSelected
                          ? AppTheme.primaryBlue.withValues(alpha: 0.5)
                          : Colors.black.withValues(alpha: 0.3),
                    blurRadius: isSelected ? 30 : 15,
                    offset: Offset(0, isSelected ? 10 : 5),
                    spreadRadius: isSelected ? 2 : 0,
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animated Icon
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    padding: const EdgeInsets.all(12), // Reduced from 16 to 12
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.pureWhite.withValues(alpha: 0.2)
                          : AppTheme.primaryBlue.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getRoleIcon(role),
                      size: 32, // Reduced from 40 to 32
                      color: isSelected ? AppTheme.pureWhite : AppTheme.primaryBlue,
                    ),
                  ),
                  
                  const SizedBox(height: 12), // Reduced from 16 to 12
                  
                  // Role Name
                  Text(
                    role.displayName,
                    textAlign: TextAlign.center,
                    style: AppTheme.titleMedium.copyWith(
                      color: isSelected ? AppTheme.pureWhite : AppTheme.pureWhite.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w700,
                      fontSize: 16, // Reduced size
                    ),
                  ),
                  
                  const SizedBox(height: 6), // Reduced from 8 to 6
                  
                  // Description
                  Text(
                    role.description,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.bodySmall.copyWith(
                      color: isSelected ? AppTheme.pureWhite.withValues(alpha: 0.8) : AppTheme.pureWhite.withValues(alpha: 0.6),
                      fontSize: 11, // Reduced from 12 to 11
                      height: 1.2, // Tighter line height
                    ),
                  ),
                  
                  // Selection Indicator
                  if (isSelected) ...[
                    const SizedBox(height: 8), // Reduced from 12 to 8
                    BounceInAnimation(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), // Reduced padding
                        decoration: BoxDecoration(
                          color: AppTheme.pureWhite,
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 16,
                              color: AppTheme.primaryBlue,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Selected',
                              style: AppTheme.labelSmall.copyWith(
                                color: AppTheme.primaryBlue,
                                fontWeight: FontWeight.w700,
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
