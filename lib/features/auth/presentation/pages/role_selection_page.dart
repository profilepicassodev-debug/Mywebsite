import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/models/user_role.dart';
import '../../../../core/theme/app_theme.dart';

class RoleSelectionPage extends StatefulWidget {
  const RoleSelectionPage({super.key});

  @override
  State<RoleSelectionPage> createState() => _RoleSelectionPageState();
}

class _RoleSelectionPageState extends State<RoleSelectionPage> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _staggerController;
  late Animation<double> _fadeAnimation;
  
  final List<_RoleCardAnimation> _cardAnimations = [];

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _staggerController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
    
    // Create staggered animations for each role card
    for (int i = 0; i < UserRole.values.length; i++) {
      final begin = i * 0.1;
      final end = begin + 0.3;
      
      _cardAnimations.add(_RoleCardAnimation(
        slide: Tween<Offset>(
          begin: const Offset(0, 0.5),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _staggerController,
            curve: Interval(begin, end, curve: Curves.easeOutCubic),
          ),
        ),
        fade: Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _staggerController,
            curve: Interval(begin, end, curve: Curves.easeOut),
          ),
        ),
      ));
    }
    
    _fadeController.forward();
    _staggerController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _staggerController.dispose();
    super.dispose();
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
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      // Logo
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppTheme.pureWhite,
                          shape: BoxShape.circle,
                          boxShadow: AppTheme.glowShadow,
                        ),
                        padding: const EdgeInsets.all(12),
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.fitness_center_rounded,
                              size: 40,
                              color: AppTheme.primaryBlue,
                            );
                          },
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      
                      Text(
                        'Welcome to TheXL',
                        style: AppTheme.headlineLarge.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      
                      const SizedBox(height: 8),
                      
                      Text(
                        'Select your role to continue',
                        style: AppTheme.bodyLarge.copyWith(
                          color: AppTheme.darkGray,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Role cards grid
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 24),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.95,
                          ),
                          itemCount: UserRole.values.length,
                          itemBuilder: (context, index) {
                            final role = UserRole.values[index];
                            return SlideTransition(
                              position: _cardAnimations[index].slide,
                              child: FadeTransition(
                                opacity: _cardAnimations[index].fade,
                                child: _buildRoleCard(role),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard(UserRole role) {
    return InkWell(
      onTap: () => Get.toNamed('/login', arguments: role),
      borderRadius: BorderRadius.circular(AppTheme.radiusXL),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.pureWhite,
          borderRadius: BorderRadius.circular(AppTheme.radiusXL),
          boxShadow: AppTheme.elevatedShadow,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon with gradient background
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: _getRoleGradient(role),
                borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                boxShadow: [
                  BoxShadow(
                    color: _getRoleColor(role).withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                _getRoleIcon(role),
                size: 36,
                color: AppTheme.pureWhite,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Role name
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                role.displayName,
                style: AppTheme.titleMedium.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Role description
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                _getRoleShortDesc(role),
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.darkGray,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Icons.admin_panel_settings_rounded;
      case UserRole.member:
        return Icons.person_rounded;
      case UserRole.trainer:
        return Icons.fitness_center_rounded;
      case UserRole.nutritionist:
        return Icons.restaurant_menu_rounded;
      case UserRole.caffe:
        return Icons.local_cafe_rounded;
      case UserRole.frontDesk:
        return Icons.desk_rounded;
    }
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return const Color(0xFFFF3B30);
      case UserRole.member:
        return AppTheme.primaryBlue;
      case UserRole.trainer:
        return const Color(0xFF00C853);
      case UserRole.nutritionist:
        return const Color(0xFFFFA726);
      case UserRole.caffe:
        return const Color(0xFF8E24AA);
      case UserRole.frontDesk:
        return const Color(0xFF00BCD4);
    }
  }

  LinearGradient _getRoleGradient(UserRole role) {
    final color = _getRoleColor(role);
    return LinearGradient(
      colors: [
        color,
        color.withOpacity(0.7),
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  String _getRoleShortDesc(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Manage everything';
      case UserRole.member:
        return 'Track your fitness';
      case UserRole.trainer:
        return 'Train members';
      case UserRole.nutritionist:
        return 'Diet planning';
      case UserRole.caffe:
        return 'Manage cafe';
      case UserRole.frontDesk:
        return 'Reception desk';
    }
  }
}

class _RoleCardAnimation {
  final Animation<Offset> slide;
  final Animation<double> fade;

  _RoleCardAnimation({required this.slide, required this.fade});
}
