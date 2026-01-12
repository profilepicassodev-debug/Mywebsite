import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/routing/app_routes.dart';
import 'cafe_dashboard_home_page.dart';
import '../../../cafe/presentation/pages/orders_page.dart';
import '../../../cafe/presentation/pages/menu_page.dart';
import '../../../cafe/presentation/pages/stock_page.dart';
import '../../../cafe/presentation/pages/cafe_settings_page.dart';

class CafeDashboardPage extends StatefulWidget {
  const CafeDashboardPage({super.key});

  @override
  State<CafeDashboardPage> createState() => _CafeDashboardPageState();
}

class _CafeDashboardPageState extends State<CafeDashboardPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          CafeDashboardHomePage(),
          OrdersPage(),
          MenuPage(),
          CafeStockPage(),
          CafeSettingsPage(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05), width: 1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.dashboard_rounded, 'Dashboard', 0),
                _buildNavItem(Icons.receipt_long_rounded, 'Orders', 1),
                _buildNavItem(Icons.restaurant_menu_rounded, 'Menu', 2),
                _buildNavItem(Icons.inventory_rounded, 'Stock', 3),
                _buildNavItem(Icons.settings_rounded, 'Settings', 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _currentIndex = index);
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: isSelected ? NeonTheme.neonPurple.withOpacity(0.2) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                  border: isSelected 
                      ? Border.all(color: NeonTheme.neonPurple.withOpacity(0.5), width: 1)
                      : null,
                ),
                child: Icon(
                  icon,
                  color: isSelected ? NeonTheme.neonPurple : NeonTheme.textTertiary,
                  size: 22.sp,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                label,
                style: NeonTheme.labelSmall.copyWith(
                  fontSize: 10.sp,
                  color: isSelected ? NeonTheme.neonPurple : NeonTheme.textTertiary,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
