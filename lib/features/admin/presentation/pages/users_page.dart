import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'dart:convert';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _filteredUsers = [];
  bool _loading = true;
  String _searchQuery = '';
  String _roleFilter = 'all';

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() => _loading = true);
    try {
      // Use the API service to fetch users
      final response = await api.staffApi.getAll(); // Users are part of staff
      final data = response;
      List<Map<String, dynamic>> usersList = [];
      if (data is List) {
        usersList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
      } else if (data is Map) {
        final mapData = data as Map;
        final dynamicData = mapData['data'];
        if (dynamicData != null && dynamicData is List) {
          usersList = List<Map<String, dynamic>>.from((dynamicData as List).map((e) => e as Map<String, dynamic>));
        }
      }
        setState(() {
          _users = usersList;
        _applyFilters();
      });
    } catch (e) {
      print('❌ Error fetching users: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch users. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _users = [];
          _filteredUsers = [];
        });
      }
    } finally {
      if (mounted) {
      setState(() => _loading = false);
    }
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredUsers = _users.where((user) {
        // Search filter
        if (_searchQuery.isNotEmpty) {
          final name = (user['name'] ?? user['first_name'] ?? '').toString().toLowerCase();
          final email = (user['email'] ?? '').toString().toLowerCase();
          final role = (user['role'] ?? '').toString().toLowerCase();
          final searchLower = _searchQuery.toLowerCase();
          if (!name.contains(searchLower) && !email.contains(searchLower) && !role.contains(searchLower)) {
            return false;
          }
        }

        // Role filter
        if (_roleFilter != 'all') {
          final role = (user['role'] ?? '').toString().toLowerCase();
          if (role != _roleFilter) {
            return false;
          }
        }

        return true;
      }).toList();
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _applyFilters();
  }

  void _onRoleFilterChanged(String? value) {
    setState(() {
      _roleFilter = value ?? 'all';
    });
    _applyFilters();
  }

  Future<void> _deleteUser(String userId, String userName) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete $userName? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await api.staffApi.delete(userId);
        Get.snackbar('Success', 'User deleted successfully');
        _fetchUsers();
      } catch (e) {
        print('❌ Error deleting user: $e');
        if (mounted) {
          Get.snackbar(
            'Warning',
            'Failed to delete user. Please try again.',
            snackPosition: SnackPosition.TOP,
            backgroundColor: NeonTheme.warning.withOpacity(0.9),
            colorText: Colors.white,
            duration: const Duration(seconds: 3),
          );
        }
      }
    }
  }

  void _viewUserDetails(Map<String, dynamic> user) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'USER DETAILS',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 20.sp,
                      color: Colors.white,
                      letterSpacing: 2.0,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: NeonTheme.textSecondary),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              SizedBox(height: NeonTheme.spacing2XL),
              _buildDetailRow('Name', user['name'] ?? user['first_name'] ?? 'N/A'),
              _buildDetailRow('Email', user['email'] ?? 'N/A'),
              _buildDetailRow('Role', (user['role'] ?? 'N/A').toString().toUpperCase(), NeonTheme.neonGreen),
              _buildDetailRow('Status', (user['status'] ?? user['active'] ?? 'active').toString().toUpperCase()),
              if (user['phone'] != null)
                _buildDetailRow('Phone', user['phone']),
              if (user['created_at'] != null)
                _buildDetailRow('Created At', user['created_at']),
              SizedBox(height: NeonTheme.spacing2XL),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                        _showUserDialog(user: user);
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonBlue,
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Center(
                          child: Text(
                            'EDIT',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                        _deleteUser(user['id'] ?? user['_id'], user['name'] ?? 'this user');
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonRed,
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Center(
                          child: Text(
                            'DELETE',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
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
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Widget _buildDetailRow(String label, String value, [Color? valueColor]) {
    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingLG),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130.w,
            child: Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w800,
                color: NeonTheme.textSecondary,
                letterSpacing: 1.0,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: valueColor ?? Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUserDialog(),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.person_add_rounded, color: Colors.black),
        label: Text(
          'New User',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchUsers,
          color: NeonTheme.neonGreen,
          backgroundColor: NeonTheme.bgCard,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Aesthetic Header - Full Width (Member Design System Style)
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonBlue.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.person_rounded,
                          color: NeonTheme.neonBlue,
                          size: 28.sp,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'USERS & STAFF',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Manage all users and staff',
                              style: NeonTheme.bodySmall.copyWith(
                                fontSize: 12.sp,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Search and Filter Section
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                  child: Column(
                    children: [
                      // Search bar
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: NeonTheme.bgCardLight),
                        ),
                        child: TextField(
                          onChanged: _onSearchChanged,
                          style: NeonTheme.bodyMedium,
                          decoration: InputDecoration(
                            hintText: 'Search users...',
                            hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                            prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 22.sp),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      // Filter pills
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildRoleFilterPill('All', 'all'),
                            SizedBox(width: 12.w),
                            _buildRoleFilterPill('Admin', 'admin'),
                            SizedBox(width: 12.w),
                            _buildRoleFilterPill('Trainer', 'trainer'),
                            SizedBox(width: 12.w),
                            _buildRoleFilterPill('Front Desk', 'front_desk'),
                            SizedBox(width: 12.w),
                            _buildRoleFilterPill('Nutritionist', 'nutritionist'),
                          ],
                        ),
                      ),
                      SizedBox(height: 12.h),
                      // Count badge
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${_filteredUsers.length} ${_filteredUsers.length == 1 ? 'user' : 'users'}',
                          style: NeonTheme.bodyMedium.copyWith(
                            color: NeonTheme.neonGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Users List
              _loading
                  ? SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                          strokeWidth: 3,
                        ),
                      ),
                    )
                  : _filteredUsers.isEmpty
                      ? SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.person_outline_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                SizedBox(height: 20.h),
                                Text(
                                  'No users found',
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w700,
                                    color: NeonTheme.textSecondary,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  'Pull down to refresh',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: NeonTheme.textTertiary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return Padding(
                                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                child: _buildUserCard(_filteredUsers[index]),
                              );
                            },
                            childCount: _filteredUsers.length,
                          ),
                        ),
              // Bottom padding for FAB
              SliverToBoxAdapter(child: SizedBox(height: 80.h)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleFilterPill(String label, String value) {
    final isActive = _roleFilter == value;
    return GestureDetector(
      onTap: () => _onRoleFilterChanged(value),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: isActive ? NeonTheme.neonGreen : NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(100.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: isActive ? Colors.black : NeonTheme.textSecondary,
          ),
        ),
            ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    final name = user['name'] ??
        (user['first_name'] != null
            ? '${user['first_name']} ${user['last_name'] ?? ''}'.trim()
            : 'Unknown');
    final role = (user['role'] ?? 'N/A').toString().toUpperCase();
    final status = (user['status'] ?? user['active'] ?? 'active').toString().toLowerCase();
    final isActive = status == 'active' || status == 'true';

    Color roleColor;
    switch (role.toLowerCase()) {
      case 'admin':
      case 'superadmin':
        roleColor = NeonTheme.neonPurple;
        break;
      case 'trainer':
        roleColor = NeonTheme.neonOrange;
        break;
      case 'nutritionist':
        roleColor = NeonTheme.neonPink;
        break;
      case 'front_desk':
        roleColor = NeonTheme.neonBlue;
        break;
      default:
        roleColor = NeonTheme.neonGreen;
    }

    return PremiumListCard(
      title: name,
      subtitle: (user['email'] ?? '').toString().isNotEmpty
          ? user['email']
          : role,
      trailing: isActive ? 'ACTIVE' : 'INACTIVE',
      leadingIcon: Icons.person_rounded,
      accentColor: roleColor,
      onTap: () => _viewUserDetails(user),
      padding: EdgeInsets.all(NeonTheme.spacing2XL),
    );
  }

  void _showUserOptions(Map<String, dynamic> user) {
    Get.bottomSheet(
          Container(
        padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.visibility_rounded, color: NeonTheme.neonBlue),
              title: Text('View Details', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              onTap: () {
                Get.back();
                _viewUserDetails(user);
              },
            ),
            ListTile(
              leading: Icon(Icons.edit_rounded, color: NeonTheme.neonGreen),
              title: Text('Edit User', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              onTap: () {
                Get.back();
                _showUserDialog(user: user);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_rounded, color: NeonTheme.neonRed),
              title: Text('Delete User', style: TextStyle(color: NeonTheme.neonRed, fontWeight: FontWeight.w600)),
              onTap: () {
                Get.back();
                _deleteUser(user['id'] ?? user['_id'], user['name'] ?? 'this user');
              },
            ),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }

  void _showUserDialog({Map<String, dynamic>? user}) {
    final nameController = TextEditingController(text: user?['name'] ?? '');
    final emailController = TextEditingController(text: user?['email'] ?? '');
    final phoneController = TextEditingController(text: user?['phone'] ?? '');
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    
    String selectedRole = user?['role'] ?? 'admin';
    bool isActive = user?['is_active'] ?? user?['status'] == 'active' || user?['active'] == true || user == null;
    bool isSaving = false;
    bool showPassword = false;
    bool showConfirmPassword = false;

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) => Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: NeonTheme.bgCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
              children: [
                    Expanded(
                      child: Text(
                        user == null ? 'CREATE USER' : 'EDIT USER',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 20.sp,
                          color: Colors.white,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: NeonTheme.textSecondary),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
                SizedBox(height: NeonTheme.spacing2XL),
                
                // Name
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: nameController,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Name *',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.person_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.95),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                
                // Email
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    enabled: user == null, // Disable email editing for existing users
                    style: TextStyle(color: user == null ? Colors.black : Colors.black54, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Email *',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.email_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.95),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                
                // Phone
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Phone',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.phone_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.95),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                
                // Password (only for new users)
                if (user == null) ...[
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: TextField(
                      controller: passwordController,
                      obscureText: !showPassword,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                      decoration: InputDecoration(
                        labelText: 'Password *',
                        labelStyle: TextStyle(color: Colors.black54),
                        prefixIcon: Icon(Icons.lock_rounded, color: Colors.black54),
                        suffixIcon: IconButton(
                          icon: Icon(showPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.black54),
                          onPressed: () => setState(() => showPassword = !showPassword),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.95),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: TextField(
                      controller: confirmPasswordController,
                      obscureText: !showConfirmPassword,
                      style: TextStyle(color: Colors.black, fontSize: 15.sp),
                      decoration: InputDecoration(
                        labelText: 'Confirm Password *',
                        labelStyle: TextStyle(color: Colors.black54),
                        prefixIcon: Icon(Icons.lock_outline_rounded, color: Colors.black54),
                        suffixIcon: IconButton(
                          icon: Icon(showConfirmPassword ? Icons.visibility_off_rounded : Icons.visibility_rounded, color: Colors.black54),
                          onPressed: () => setState(() => showConfirmPassword = !showConfirmPassword),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.95),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),
                ],
                
                // Role
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: selectedRole,
                    decoration: InputDecoration(
                      labelText: 'Role *',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.badge_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    dropdownColor: Colors.white,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    items: ['admin', 'superadmin', 'accountant', 'front_desk', 'back_office', 'pt_manager', 'trainer', 'nutritionist', 'cafe'].map((role) {
                      return DropdownMenuItem(
                        value: role,
                        child: Text(role[0].toUpperCase() + role.substring(1).replaceAll('_', ' ')),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => selectedRole = value ?? 'admin'),
                  ),
                ),
                SizedBox(height: 16.h),
                
                // Active Status
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCardLight,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: isActive,
                        onChanged: (val) => setState(() => isActive = val ?? true),
                        activeColor: NeonTheme.neonGreen,
                      ),
                      Text('Active User', style: TextStyle(fontSize: 14.sp, color: Colors.white)),
              ],
            ),
          ),
                SizedBox(height: NeonTheme.spacing2XL),
                
                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isSaving ? null : () => Get.back(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.bgCardLight,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                        ),
                        child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isSaving ? null : () async {
                          if (nameController.text.trim().isEmpty || emailController.text.trim().isEmpty) {
                            Get.snackbar('Error', 'Name and email are required', backgroundColor: NeonTheme.error, colorText: Colors.white);
                            return;
                          }
                          
                          if (user == null) {
                            if (passwordController.text.trim().isEmpty || passwordController.text.trim().length < 6) {
                              Get.snackbar('Error', 'Password must be at least 6 characters', backgroundColor: NeonTheme.error, colorText: Colors.white);
                              return;
                            }
                            if (passwordController.text.trim() != confirmPasswordController.text.trim()) {
                              Get.snackbar('Error', 'Passwords do not match', backgroundColor: NeonTheme.error, colorText: Colors.white);
                              return;
                            }
                          }
                          
                          setState(() => isSaving = true);
                          try {
                            final data = {
                              'name': nameController.text.trim(),
                              'email': emailController.text.trim().toLowerCase(),
                              'role': selectedRole,
                              'is_active': isActive,
                            };
                            if (phoneController.text.trim().isNotEmpty) {
                              data['phone'] = phoneController.text.trim();
                            }
                            
                            if (user == null) {
                              data['password'] = passwordController.text.trim();
                              await api.staffApi.create(data);
                              Get.snackbar('Success', 'User created successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            } else {
                              // For update, don't send password unless it's being changed
                              if (passwordController.text.trim().isNotEmpty) {
                                if (passwordController.text.trim().length < 6) {
                                  Get.snackbar('Error', 'Password must be at least 6 characters', backgroundColor: NeonTheme.error, colorText: Colors.white);
                                  if (mounted) setState(() => isSaving = false);
                                  return;
                                }
                                if (passwordController.text.trim() != confirmPasswordController.text.trim()) {
                                  Get.snackbar('Error', 'Passwords do not match', backgroundColor: NeonTheme.error, colorText: Colors.white);
                                  if (mounted) setState(() => isSaving = false);
                                  return;
                                }
                                data['password'] = passwordController.text.trim();
                              }
                              await api.staffApi.update(user['id'] ?? user['_id'], data);
                              Get.snackbar('Success', 'User updated successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            }
                            Get.back();
                            _fetchUsers();
                          } catch (e) {
                            Get.snackbar('Error', 'Failed to save user: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
                          } finally {
                            if (mounted) setState(() => isSaving = false);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.neonGreen,
                          foregroundColor: Colors.black,
                          padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                        ),
                        child: isSaving
                            ? SizedBox(width: 20.w, height: 20.w, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.black)))
                            : Text(user == null ? 'Create' : 'Update', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                      ),
          ),
        ],
      ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}
