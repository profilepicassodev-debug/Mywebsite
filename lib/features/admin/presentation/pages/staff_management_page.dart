import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/staff_provider.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class _AddStaffDialog extends StatefulWidget {
  const _AddStaffDialog();

  @override
  State<_AddStaffDialog> createState() => _AddStaffDialogState();
}

class _AddStaffDialogState extends State<_AddStaffDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  StaffRole _role = StaffRole.trainer;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: NeonTheme.bgCard,
      title: Text(
        'ADD STAFF',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          letterSpacing: 2.0,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: TextField(
              controller: _name,
              style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
                hintText: 'Name',
                hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG, vertical: NeonTheme.spacingMD),
              ),
            ),
          ),
          SizedBox(height: NeonTheme.spacingLG),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: TextField(
              controller: _email,
              style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
                hintText: 'Email',
                hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG, vertical: NeonTheme.spacingMD),
              ),
            ),
          ),
          SizedBox(height: NeonTheme.spacingLG),
          Container(
                        padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: DropdownButton<StaffRole>(
            value: _role,
              isExpanded: true,
              underline: const SizedBox(),
              dropdownColor: Colors.white,
              style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
            items: StaffRole.values
                  .map((StaffRole r) => DropdownMenuItem<StaffRole>(value: r, child: Text(r.name.toUpperCase())))
                .toList(),
            onChanged: (StaffRole? v) => setState(() => _role = v ?? StaffRole.trainer),
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'CANCEL',
            style: TextStyle(color: NeonTheme.textSecondary, fontWeight: FontWeight.w700),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            final StaffMember m = StaffMember(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              name: _name.text,
              email: _email.text,
              role: _role,
            );
            Navigator.pop(context, m);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: NeonTheme.neonGreen,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100.r)),
          ),
          child: Text(
            'ADD',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.5),
          ),
        ),
      ],
    );
  }
}

class StaffManagementPage extends StatefulWidget {
  const StaffManagementPage({super.key});

  @override
  State<StaffManagementPage> createState() => _StaffManagementPageState();
}

class _StaffManagementPageState extends State<StaffManagementPage> {
  List<Map<String, dynamic>> _staff = [];
  List<Map<String, dynamic>> _filteredStaff = [];
  bool _loading = true;
  String _searchQuery = '';
  String _roleFilter = 'all';

  @override
  void initState() {
    super.initState();
    _fetchStaff();
  }

  Future<void> _fetchStaff() async {
    setState(() => _loading = true);
    try {
      final response = await api.staffApi.getAll();
      final List<Map<String, dynamic>> staffList;
      if (response is List) {
        staffList = List<Map<String, dynamic>>.from(response);
      } else if (response is Map) {
        final data = (response as Map)['data'];
        if (data is List) {
          staffList = List<Map<String, dynamic>>.from(data);
        } else {
          staffList = <Map<String, dynamic>>[];
        }
      } else {
        staffList = <Map<String, dynamic>>[];
      }
      setState(() {
        _staff = staffList;
        _applyFilters();
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch staff: ${e.toString()}');
      print('Error fetching staff: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredStaff = _staff.where((staff) {
        // Search filter
        if (_searchQuery.isNotEmpty) {
          final name = (staff['name'] ?? staff['first_name'] ?? '').toString().toLowerCase();
          final email = (staff['email'] ?? '').toString().toLowerCase();
          final phone = (staff['phone'] ?? staff['phone_number'] ?? '').toString().toLowerCase();
          final searchLower = _searchQuery.toLowerCase();
          if (!name.contains(searchLower) && !email.contains(searchLower) && !phone.contains(searchLower)) {
            return false;
          }
        }

        // Role filter
        if (_roleFilter != 'all') {
          final role = (staff['role'] ?? '').toString().toLowerCase();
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

  Future<void> _deleteStaff(String staffId, String staffName) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text(
          'DELETE',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ),
        content: Text(
          'Are you sure you want to delete $staffName? This action cannot be undone.',
          style: TextStyle(color: NeonTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'CANCEL',
              style: TextStyle(color: NeonTheme.textSecondary, fontWeight: FontWeight.w700),
            ),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text(
              'DELETE',
              style: TextStyle(color: NeonTheme.neonRed, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await api.staffApi.delete(staffId);
        Get.snackbar('Success', 'Staff deleted successfully');
        _fetchStaff();
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete staff: ${e.toString()}');
      }
    }
  }

  void _viewStaffDetails(Map<String, dynamic> staff) {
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
                    'STAFF DETAILS',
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
              _buildDetailRow('Name', staff['name'] ?? staff['first_name'] ?? 'N/A'),
              _buildDetailRow('Email', staff['email'] ?? 'N/A'),
              _buildDetailRow('Phone', staff['phone'] ?? staff['phone_number'] ?? 'N/A'),
              _buildDetailRow('Role', (staff['role'] ?? 'N/A').toString().toUpperCase()),
              _buildDetailRow('Status', (staff['status'] ?? staff['active'] ?? 'active').toString().toUpperCase()),
              if (staff['department'] != null)
                _buildDetailRow('Department', staff['department']),
              if (staff['hire_date'] != null)
                _buildDetailRow('Hire Date', staff['hire_date']),
              SizedBox(height: NeonTheme.spacing2XL),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                        _showStaffDialog(staff: staff);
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
                              color: Colors.white,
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
                        _deleteStaff(staff['id'] ?? staff['_id'], staff['name'] ?? 'this staff member');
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingLG),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120.w,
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
                color: Colors.white,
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
        backgroundColor: NeonTheme.neonGreen,
        onPressed: () => _showStaffDialog(),
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'Add Staff',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                  strokeWidth: 3,
                ),
              )
            : RefreshIndicator(
                onRefresh: _fetchStaff,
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
                                color: NeonTheme.neonGreen.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.people_rounded,
                                color: NeonTheme.neonGreen,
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
                                    'STAFF MANAGEMENT',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage staff members',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonGreen),
                              onPressed: _fetchStaff,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Search Section
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.bgCard,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(color: NeonTheme.bgCardLight),
                          ),
                          child: TextField(
                            controller: TextEditingController(text: _searchQuery),
                            onChanged: _onSearchChanged,
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search staff...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonGreen, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Filter Section
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                decoration: BoxDecoration(
                                  color: NeonTheme.bgCard,
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(color: NeonTheme.bgCardLight),
                                ),
                                child: DropdownButton<String>(
                                  value: _roleFilter,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  icon: Icon(Icons.filter_list_rounded, color: NeonTheme.neonGreen),
                                  dropdownColor: NeonTheme.bgCard,
                                  style: NeonTheme.bodyMedium,
                                  items: const [
                                    DropdownMenuItem(value: 'all', child: Text('All Roles')),
                                    DropdownMenuItem(value: 'trainer', child: Text('Trainer')),
                                    DropdownMenuItem(value: 'nutritionist', child: Text('Nutritionist')),
                                    DropdownMenuItem(value: 'front_desk', child: Text('Front Desk')),
                                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                                    DropdownMenuItem(value: 'cafe', child: Text('Cafe')),
                                    DropdownMenuItem(value: 'accountant', child: Text('Accountant')),
                                    DropdownMenuItem(value: 'pt_manager', child: Text('PT Manager')),
                                  ],
                                  onChanged: _onRoleFilterChanged,
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonBlue.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.3)),
                              ),
                              child: Text(
                                '${_filteredStaff.length}',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w800,
                                  color: NeonTheme.neonBlue,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Staff List
                    ...(_filteredStaff.isEmpty
                        ? [
                            SliverFillRemaining(
                              child: Center(
                                child: Container(
                                  padding: EdgeInsets.all(40.w),
                                  child: PremiumCard(
                                    padding: EdgeInsets.all(40.w),
                                    borderRadius: 20.0,
                                    accentColor: NeonTheme.neonGreen,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.people_outline, size: 80.sp, color: NeonTheme.textTertiary),
                                        SizedBox(height: 20.h),
                                        Text(
                                          'No staff found',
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
                                ),
                              ),
                            ),
                          ]
                        : [
                            SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  return Padding(
                                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                    child: _buildStaffCard(_filteredStaff[index]),
                                  );
                                },
                                childCount: _filteredStaff.length,
                              ),
                            ),
                          ]),
                    // Bottom padding for FAB
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildStaffCard(Map<String, dynamic> staff) {
    final name = staff['name'] ??
        (staff['first_name'] != null
            ? '${staff['first_name']} ${staff['last_name'] ?? ''}'.trim()
            : 'Unknown');
    final role = (staff['role'] ?? 'N/A').toString().toUpperCase();
    final status = (staff['status'] ?? staff['active'] ?? 'active').toString().toLowerCase();
    final isActive = status == 'active' || status == 'true';
    final statusColor = isActive ? NeonTheme.neonGreen : NeonTheme.neonRed;

    Color roleColor = NeonTheme.neonBlue;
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
    }

    return PremiumListCard(
      title: name,
      subtitle: (staff['email'] ?? '').toString().isNotEmpty ? staff['email'] : role,
      trailing: isActive ? 'ACTIVE' : 'INACTIVE',
      leadingIcon: Icons.person_rounded,
      accentColor: roleColor,
      onTap: () => _viewStaffDetails(staff),
      padding: EdgeInsets.all(NeonTheme.spacing2XL),
      customTrailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isActive ? 'ACTIVE' : 'INACTIVE',
            style: NeonTheme.bodySmall.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(width: NeonTheme.spacingSM),
              IconButton(
            icon: Icon(Icons.more_vert_rounded, color: NeonTheme.textSecondary, size: 20),
            onPressed: () => _showStaffOptions(staff),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  void _showStaffDialog({Map<String, dynamic>? staff}) {
    final nameController = TextEditingController(text: staff?['name'] ?? '');
    final emailController = TextEditingController(text: staff?['email'] ?? '');
    final phoneController = TextEditingController(text: staff?['phone'] ?? staff?['phone_number'] ?? '');
    
    String selectedRole = staff?['role'] ?? 'trainer';
    String selectedStatus = (staff?['status'] ?? staff?['active'] ?? 'active').toString().toLowerCase();
    if (selectedStatus == 'true') selectedStatus = 'active';
    if (selectedStatus == 'false') selectedStatus = 'inactive';
    bool isSaving = false;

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
                        staff == null ? 'CREATE STAFF' : 'EDIT STAFF',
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
                SizedBox(height: NeonTheme.spacingLG),
                
                // Email
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    enabled: staff == null,
                    style: TextStyle(color: staff == null ? Colors.black : Colors.black54, fontSize: 15.sp),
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
                SizedBox(height: NeonTheme.spacingLG),
                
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
                SizedBox(height: NeonTheme.spacingLG),
                
                // Role
                Container(
                        padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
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
                    items: const [
                      DropdownMenuItem(value: 'trainer', child: Text('Trainer')),
                      DropdownMenuItem(value: 'nutritionist', child: Text('Nutritionist')),
                      DropdownMenuItem(value: 'front_desk', child: Text('Front Desk')),
                      DropdownMenuItem(value: 'admin', child: Text('Admin')),
                      DropdownMenuItem(value: 'cafe', child: Text('Cafe')),
                      DropdownMenuItem(value: 'accountant', child: Text('Accountant')),
                      DropdownMenuItem(value: 'pt_manager', child: Text('PT Manager')),
                      DropdownMenuItem(value: 'back_office', child: Text('Back Office')),
                    ],
                    onChanged: (value) => setState(() => selectedRole = value ?? 'trainer'),
                  ),
                ),
                SizedBox(height: NeonTheme.spacingLG),
                
                // Status
                Container(
                        padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: InputDecoration(
                      labelText: 'Status *',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.check_circle_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    dropdownColor: Colors.white,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    items: const [
                      DropdownMenuItem(value: 'active', child: Text('Active')),
                      DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                    ],
                    onChanged: (value) => setState(() => selectedStatus = value ?? 'active'),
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
                          
                          setState(() => isSaving = true);
                          try {
                            final data = {
                              'name': nameController.text.trim(),
                              'email': emailController.text.trim().toLowerCase(),
                              'role': selectedRole,
                              'status': selectedStatus,
                            };
                            if (phoneController.text.trim().isNotEmpty) {
                              data['phone'] = phoneController.text.trim();
                            }
                            
                            if (staff == null) {
                              await api.staffApi.create(data);
                              Get.snackbar('Success', 'Staff created successfully', backgroundColor: NeonTheme.neonGreen, colorText: Colors.black);
                            } else {
                              await api.staffApi.update(staff['id'] ?? staff['_id'], data);
                              Get.snackbar('Success', 'Staff updated successfully', backgroundColor: NeonTheme.neonGreen, colorText: Colors.black);
                            }
                            Get.back();
                            _fetchStaff();
                          } catch (e) {
                            Get.snackbar('Error', 'Failed to save staff: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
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
                            : Text(staff == null ? 'Create' : 'Update', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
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

  void _showStaffOptions(Map<String, dynamic> staff) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.visibility_rounded, color: NeonTheme.neonBlue),
              title: Text('View Details', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              onTap: () {
                Get.back();
                _viewStaffDetails(staff);
              },
            ),
            ListTile(
              leading: Icon(Icons.edit_rounded, color: NeonTheme.neonGreen),
              title: Text('Edit Staff', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              onTap: () {
                Get.back();
                _showStaffDialog(staff: staff);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_rounded, color: NeonTheme.neonRed),
              title: Text('Delete Staff', style: TextStyle(color: NeonTheme.neonRed, fontWeight: FontWeight.w600)),
              onTap: () {
                Get.back();
                _deleteStaff(
                  staff['id'] ?? staff['_id'],
                  staff['name'] ?? 'this staff member',
                );
              },
            ),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }
}


