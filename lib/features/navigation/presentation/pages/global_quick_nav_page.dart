import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/models/user_role.dart';

class GlobalQuickNavPage extends StatefulWidget {
  const GlobalQuickNavPage({super.key});

  @override
  State<GlobalQuickNavPage> createState() => _GlobalQuickNavPageState();
}

class _GlobalQuickNavPageState extends State<GlobalQuickNavPage> {
  final AuthController _authController = Get.find<AuthController>();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final Map<String, List<Map<String, dynamic>>> _allRoutes = {
    'Admin': [
      {'name': 'Dashboard', 'route': '/admin-dashboard', 'icon': Icons.dashboard},
      {'name': 'Staff Management', 'route': '/admin-staff-management', 'icon': Icons.people},
      {'name': 'Payment Management', 'route': '/admin-payment-management', 'icon': Icons.payment},
      {'name': 'Audit Trail', 'route': '/admin-audit-trail', 'icon': Icons.history},
      {'name': 'Reports Suite', 'route': '/reports-suite', 'icon': Icons.assessment},
      {'name': 'System Config', 'route': '/system-config', 'icon': Icons.settings},
    ],
    'Front Desk': [
      {'name': 'Dashboard', 'route': '/front-desk-dashboard', 'icon': Icons.dashboard},
      {'name': 'New Registration', 'route': '/front-desk-registration', 'icon': Icons.person_add},
      {'name': 'Member Directory', 'route': '/front-desk-member-directory', 'icon': Icons.contacts},
      {'name': 'Payment Collection', 'route': '/front-desk-payment-collection', 'icon': Icons.attach_money},
      {'name': 'Booking Desks', 'route': '/front-desk-booking-desks', 'icon': Icons.book_online},
      {'name': 'Enquiry Management', 'route': '/enquiry-management', 'icon': Icons.question_answer},
      {'name': 'Attendance Follow-up', 'route': '/attendance-follow-up', 'icon': Icons.phone},
    ],
    'Trainer': [
      {'name': 'Dashboard', 'route': '/trainer-dashboard', 'icon': Icons.dashboard},
      {'name': 'Assigned Members', 'route': '/trainer-assigned-members', 'icon': Icons.people},
      {'name': 'Training Plan Builder', 'route': '/trainer-training-plan-builder', 'icon': Icons.fitness_center},
      {'name': 'Slot Allocation', 'route': '/trainer-slot-allocation', 'icon': Icons.calendar_today},
      {'name': 'Member Medical View', 'route': '/trainer-member-medical-view', 'icon': Icons.medical_services},
    ],
    'Nutritionist': [
      {'name': 'Dashboard', 'route': '/nutritionist-dashboard', 'icon': Icons.dashboard},
      {'name': 'Assigned Members', 'route': '/nutritionist-assigned-members', 'icon': Icons.people},
      {'name': 'Diet Plan Creator', 'route': '/nutritionist-diet-plan-creator', 'icon': Icons.restaurant_menu},
      {'name': 'Assign/Update Plan', 'route': '/nutritionist-diet-plan-assign-update', 'icon': Icons.assignment},
    ],
    'Member': [
      {'name': 'Dashboard', 'route': '/member-dashboard', 'icon': Icons.dashboard},
      {'name': 'Training Plan', 'route': '/training-plan', 'icon': Icons.fitness_center},
      {'name': 'Diet Plan', 'route': '/diet-plan', 'icon': Icons.restaurant_menu},
      {'name': 'My Bookings', 'route': '/my-bookings', 'icon': Icons.book},
      {'name': 'QR Check-in', 'route': '/qr-checkin', 'icon': Icons.qr_code},
      {'name': 'Billing & Invoices', 'route': '/billing-invoices', 'icon': Icons.receipt},
      {'name': 'Help Center', 'route': '/help-center', 'icon': Icons.help},
      {'name': 'Settings', 'route': '/settings', 'icon': Icons.settings},
    ],
    'Cafe': [
      {'name': 'Dashboard', 'route': '/cafe-dashboard', 'icon': Icons.dashboard},
      {'name': 'Diet Queue', 'route': '/cafe-diet-queue', 'icon': Icons.list},
      {'name': 'Meal Served Update', 'route': '/cafe-meal-served', 'icon': Icons.check_circle},
      {'name': 'Reports', 'route': '/cafe-reports', 'icon': Icons.assessment},
    ],
    'Integrations': [
      {'name': 'WhatsApp Templates', 'route': '/whatsapp-templates', 'icon': FontAwesomeIcons.whatsapp},
      {'name': 'Thumb Machine Sync', 'route': '/thumb-sync-status', 'icon': Icons.fingerprint},
      {'name': 'Notification Debug', 'route': '/notification-deeplink-debug', 'icon': Icons.notifications},
    ],
    'Utilities': [
      {'name': 'Global Member Search', 'route': '/global-member-search', 'icon': Icons.search},
      {'name': 'Export Utilities', 'route': '/export-utilities', 'icon': Icons.file_download},
    ],
  };

  List<Map<String, dynamic>> get _filteredRoutes {
    if (_searchQuery.isEmpty) {
      return _allRoutes.values.expand((list) => list).toList();
    }
    
    final query = _searchQuery.toLowerCase();
    return _allRoutes.values
        .expand((list) => list)
        .where((route) => route['name'].toString().toLowerCase().contains(query))
        .toList();
  }

  List<Map<String, dynamic>> get _recentRoutes {
    // Mock recent routes - in production, this would come from local storage
    return [
      {'name': 'Member Dashboard', 'route': '/member-dashboard', 'icon': Icons.dashboard, 'time': '2 mins ago'},
      {'name': 'Diet Plan', 'route': '/diet-plan', 'icon': Icons.restaurant_menu, 'time': '15 mins ago'},
      {'name': 'QR Check-in', 'route': '/qr-checkin', 'icon': Icons.qr_code, 'time': '1 hour ago'},
    ];
  }

  List<Map<String, dynamic>> get _quickActions {
    final role = _authController.currentUser?.role ?? UserRole.member;
    switch (role) {
      case UserRole.admin:
        return [
          {'name': 'Add Member', 'route': '/front-desk-registration', 'icon': Icons.person_add, 'color': Colors.blue},
          {'name': 'View Reports', 'route': '/reports-suite', 'icon': Icons.assessment, 'color': Colors.green},
          {'name': 'Staff', 'route': '/admin-staff-management', 'icon': Icons.people, 'color': Colors.orange},
          {'name': 'Payments', 'route': '/admin-payment-management', 'icon': Icons.payment, 'color': Colors.purple},
        ];
      case UserRole.frontDesk:
        return [
          {'name': 'Register', 'route': '/front-desk-registration', 'icon': Icons.person_add, 'color': Colors.blue},
          {'name': 'Payment', 'route': '/front-desk-payment-collection', 'icon': Icons.attach_money, 'color': Colors.green},
          {'name': 'Booking', 'route': '/front-desk-booking-desks', 'icon': Icons.book_online, 'color': Colors.orange},
          {'name': 'Enquiry', 'route': '/enquiry-management', 'icon': Icons.question_answer, 'color': Colors.purple},
        ];
      case UserRole.member:
        return [
          {'name': 'Check-in', 'route': '/qr-checkin', 'icon': Icons.qr_code, 'color': Colors.blue},
          {'name': 'Book', 'route': '/my-bookings', 'icon': Icons.book, 'color': Colors.green},
          {'name': 'Diet', 'route': '/diet-plan', 'icon': Icons.restaurant_menu, 'color': Colors.orange},
          {'name': 'Training', 'route': '/training-plan', 'icon': Icons.fitness_center, 'color': Colors.red},
        ];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Quick Navigation',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppTheme.cardBackground,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search pages, features, members...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
              autofocus: true,
            ),
          ),

          // Content
          Expanded(
            child: _searchQuery.isNotEmpty
                ? _buildSearchResults()
                : _buildQuickNavHome(),
          ),
          // Bottom padding to prevent cutoff
          SizedBox(height: 80.h),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    final results = _filteredRoutes;

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64.sp, color: Colors.grey.shade300),
            SizedBox(height: 16.h),
            Text(
              'No results found for "$_searchQuery"',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final route = results[index];
        return Card(
          margin: EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
              child: Icon(route['icon'] as IconData, color: AppTheme.primary, size: 20.sp),
            ),
            title: Text(route['name']),
            subtitle: Text(route['route'], style: TextStyle(fontSize: 12.sp)),
            trailing: Icon(Icons.arrow_forward_ios, size: 16.sp),
            onTap: () => _navigateTo(route['route']),
          ),
        );
      },
    );
  }

  Widget _buildQuickNavHome() {
    return ListView(
      padding: EdgeInsets.all(16.w),
      children: [
        // Quick Actions
        if (_quickActions.isNotEmpty) ...[
          Text('Quick Actions', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12.h),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12.h,
            crossAxisSpacing: 12.w,
            childAspectRatio: 1.1,
            children: _quickActions.map((action) {
              return InkWell(
                onTap: () => _navigateTo(action['route']),
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  decoration: BoxDecoration(
                    color: (action['color'] as Color).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(action['icon'] as IconData, color: action['color'] as Color, size: 28.sp),
                      SizedBox(height: 6.h),
                      Text(
                        action['name'],
                        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w500),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 24.h),
        ],

        // Recent
        Text('Recently Visited', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12.h),
        ..._recentRoutes.map((route) {
          return Card(
            margin: EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(route['icon'] as IconData, color: AppTheme.primary),
              title: Text(route['name']),
              subtitle: Text(route['time'], style: TextStyle(fontSize: 12.sp)),
              trailing: Icon(Icons.arrow_forward_ios, size: 16.sp),
              onTap: () => _navigateTo(route['route']),
            ),
          );
        }),

        SizedBox(height: 24.h),

        // All Routes by Category
        Text('Browse All', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12.h),
        ..._allRoutes.entries.map((entry) {
          return Card(
            margin: EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              leading: const Icon(Icons.folder, color: AppTheme.primary),
              title: Text(entry.key, style: TextStyle(fontWeight: FontWeight.w600)),
              children: entry.value.map((route) {
                return ListTile(
                  dense: true,
                  leading: Icon(route['icon'] as IconData, size: 20.sp, color: Colors.grey.shade600),
                  title: Text(route['name']),
                  trailing: Icon(Icons.arrow_forward_ios, size: 14.sp),
                  onTap: () => _navigateTo(route['route']),
                );
              }).toList(),
            ),
          );
        }),
      ],
    );
  }

  void _navigateTo(String route) {
    Get.back(); // Close quick nav
    Get.toNamed(route);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
