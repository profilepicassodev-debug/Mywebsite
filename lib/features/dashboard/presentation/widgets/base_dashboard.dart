import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:thexl_gym/core/models/user_role.dart';
import 'package:thexl_gym/core/providers/auth_controller.dart';
import 'package:thexl_gym/core/theme/app_theme.dart';
import 'package:thexl_gym/core/widgets/glass_widgets.dart';
import 'package:thexl_gym/core/routing/app_routes.dart';

class BaseDashboard extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final int currentIndex;
  final List<BottomNavigationBarItem> bottomNavItems;
  final Function(int)? onNavItemTapped;

  const BaseDashboard({
    Key? key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.currentIndex = 0,
    required this.bottomNavItems,
    this.onNavItemTapped,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: [
          ...?actions,
          // User profile menu
          PopupMenuButton<String>(
            icon: CircleAvatar(
              backgroundColor: AppColors.primary.withOpacity(0.2),
              child: Text(
                authController.currentUser?.name[0].toUpperCase() ?? 'U',
                style: const TextStyle(color: AppColors.primary),
              ),
            ),
            onSelected: (value) {
              if (value == 'profile') {
                Get.toNamed(AppRoutes.profile);
              } else if (value == 'settings') {
                Get.toNamed(AppRoutes.settings);
              } else if (value == 'logout') {
                authController.logout();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: const [
                    Icon(Icons.person_outline, size: 20),
                    SizedBox(width: 8),
                    Text('Profile'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: const [
                    Icon(Icons.settings_outlined, size: 20),
                    SizedBox(width: 8),
                    Text('Settings'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: const [
                    Icon(Icons.logout, size: 20, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Logout', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavItems.isNotEmpty
          ? BottomNavigationBar(
              currentIndex: currentIndex,
              onTap: onNavItemTapped,
              items: bottomNavItems,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: Colors.grey,
              showSelectedLabels: true,
              showUnselectedLabels: true,
            )
          : null,
    );
  }
}
