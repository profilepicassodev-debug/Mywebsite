import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/routing/app_routes.dart';

class AdminMembersPage extends StatefulWidget {
  const AdminMembersPage({super.key});

  @override
  State<AdminMembersPage> createState() => _AdminMembersPageState();
}

class _AdminMembersPageState extends State<AdminMembersPage> {
  List<Map<String, dynamic>> _members = [];
  List<Map<String, dynamic>> _filteredMembers = [];
  bool _loading = true;
  String _searchQuery = '';
  String _statusFilter = 'all';
  
  // Pagination
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalCount = 0;
  int _pageSize = 50;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _fetchMembers();
  }

  Future<void> _fetchMembers({bool loadMore = false}) async {
    if (!loadMore) {
      setState(() {
        _loading = true;
        _currentPage = 1;
        _members = [];
      });
    }
    
    try {
      print('📡 Fetching members - Page: $_currentPage, Limit: $_pageSize');
      final response = await api.membersApi.getAll(params: {
        'limit': '$_pageSize',
        'page': '$_currentPage',
        if (_statusFilter != 'all') 'status': _statusFilter,
      });
      
      List<Map<String, dynamic>> membersList = [];
      Map<String, dynamic>? paginationInfo;
      
      if (response is List) {
        // Old format - direct list
        membersList = List<Map<String, dynamic>>.from(response.map((e) => e as Map<String, dynamic>));
        _totalCount = membersList.length;
        _totalPages = 1;
      } else if (response is Map) {
        // New format with pagination
        final data = (response as Map<String, dynamic>)['data'];
        if (data is List) {
          membersList = List<Map<String, dynamic>>.from(data.map((e) => e as Map<String, dynamic>));
        }
        
        paginationInfo = (response as Map<String, dynamic>)['pagination'];
        if (paginationInfo != null) {
          _currentPage = paginationInfo['page'] ?? _currentPage;
          _totalPages = paginationInfo['total_pages'] ?? 1;
          _totalCount = paginationInfo['total'] ?? membersList.length;
          _hasMore = _currentPage < _totalPages;
        } else {
          _totalCount = loadMore ? _members.length + membersList.length : membersList.length;
          _totalPages = (_totalCount / _pageSize).ceil();
          _hasMore = membersList.length == _pageSize;
        }
      }
      
      print('✅ Loaded ${membersList.length} members (Page $_currentPage/$_totalPages, Total: $_totalCount)');
      
      setState(() {
        if (loadMore) {
          _members.addAll(membersList);
        } else {
          _members = membersList;
        }
        _applyFilters();
      });
    } catch (e) {
      print('❌ Error fetching members: $e');
      if (mounted && !loadMore) {
        Get.snackbar(
          'Warning',
          'Some data may not be available. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }
  
  Future<void> _loadNextPage() async {
    if (!_hasMore || _loading || _currentPage >= _totalPages) return;
    
    setState(() {
      _currentPage++;
    });
    
    await _fetchMembers(loadMore: true);
  }
  
  Future<void> _loadPreviousPage() async {
    if (_currentPage <= 1) return;
    
    setState(() {
      _currentPage--;
    });
    
    await _fetchMembers();
  }

  void _applyFilters() {
    // Client-side filtering for search (applied to current page)
    setState(() {
      if (_searchQuery.isEmpty) {
        _filteredMembers = _members;
      } else {
        _filteredMembers = _members.where((member) {
          final name = (member['name'] ?? member['first_name'] ?? '').toString().toLowerCase();
          final email = (member['email'] ?? '').toString().toLowerCase();
          final phone = (member['phone'] ?? member['phone_number'] ?? '').toString().toLowerCase();
          final query = _searchQuery.toLowerCase();
          return name.contains(query) || email.contains(query) || phone.contains(query);
        }).toList();
      }
    });
  }
  
  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
    _applyFilters();
    // If search is cleared and we're not on first page, go back to first page
    if (value.isEmpty && _currentPage > 1) {
      setState(() => _currentPage = 1);
      _fetchMembers();
    }
  }
  
  void _onStatusFilterChanged(String status) {
    setState(() {
      _statusFilter = status;
      _currentPage = 1; // Reset to first page when filter changes
    });
    _fetchMembers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.frontDeskRegistrationNew),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.person_add_rounded, color: Colors.black),
        label: Text(
          'New Member',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _fetchMembers,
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
                          Icons.people_rounded,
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
                              'MEMBERS',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Manage all members',
                              style: NeonTheme.bodySmall.copyWith(
                                fontSize: 12.sp,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.add_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                        onPressed: () => Get.toNamed(AppRoutes.frontDeskRegistrationNew),
                      ),
                    ],
                  ),
                ),
              ),
              // Search and Filter - Premium Design
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                  child: Column(
                    children: [
                      // Search bar - Premium
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(color: NeonTheme.bgCardLight),
                        ),
                        child: TextField(
                          onChanged: _onSearchChanged,
                          style: NeonTheme.bodyMedium,
                          decoration: InputDecoration(
                            hintText: 'Search members...',
                            hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                            prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 22.sp),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: NeonTheme.spacingLG),
                          ),
                        ),
                      ),
                      SizedBox(height: NeonTheme.spacingLG),
                      // Filter pills - Premium
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterPill('All', 'all'),
                            SizedBox(width: NeonTheme.spacingMD),
                            _buildFilterPill('Active', 'active'),
                            SizedBox(width: NeonTheme.spacingMD),
                            _buildFilterPill('Inactive', 'inactive'),
                            SizedBox(width: NeonTheme.spacingMD),
                            _buildFilterPill('Frozen', 'frozen'),
                          ],
                        ),
                      ),
                      SizedBox(height: NeonTheme.spacingMD),
                      // Count and Pagination Info - Premium
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _totalCount > 0 
                              ? 'Showing ${_filteredMembers.length} of $_totalCount members'
                              : '${_filteredMembers.length} members',
                            style: NeonTheme.bodyMedium.copyWith(
                              color: NeonTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_totalPages > 1)
                            Text(
                              'Page $_currentPage/$_totalPages',
                              style: NeonTheme.bodySmall.copyWith(
                                color: NeonTheme.neonBlue,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Members List
              _loading
                  ? SliverFillRemaining(
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                          strokeWidth: 3,
                        ),
                      ),
                    )
                  : _filteredMembers.isEmpty
                      ? SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.people_outline, size: 80.sp, color: NeonTheme.textTertiary),
                                SizedBox(height: NeonTheme.spacingXL),
                                Text(
                                  'No members found',
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w700,
                                    color: NeonTheme.textSecondary,
                                  ),
                                ),
                                SizedBox(height: NeonTheme.spacingSM),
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
                              if (index == _filteredMembers.length) {
                                // Pagination Controls
                                if (_totalPages > 1) {
                                  return Container(
                                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                                    decoration: BoxDecoration(
                                      color: NeonTheme.bgCard,
                                      border: Border(top: BorderSide(color: NeonTheme.bgCardLight, width: 1)),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        ElevatedButton.icon(
                                          onPressed: _currentPage > 1 ? _loadPreviousPage : null,
                                          icon: Icon(Icons.arrow_back_rounded, size: 18.sp, color: Colors.white),
                                          label: Text('Previous', style: TextStyle(color: Colors.white, fontSize: 14.sp)),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: _currentPage > 1 ? NeonTheme.neonBlue : NeonTheme.bgCardLight,
                                            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                                          ),
                                        ),
                                        Text(
                                          'Page $_currentPage of $_totalPages',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        ElevatedButton.icon(
                                          onPressed: _hasMore ? _loadNextPage : null,
                                          icon: Icon(Icons.arrow_forward_rounded, size: 18.sp, color: Colors.white),
                                          label: Text('Next', style: TextStyle(color: Colors.white, fontSize: 14.sp)),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: _hasMore ? NeonTheme.neonBlue : NeonTheme.bgCardLight,
                                            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                                return SizedBox(height: 80.h); // Bottom padding for FAB
                              }
                              return Padding(
                                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                child: _buildMemberCard(_filteredMembers[index]),
                              );
                            },
                            childCount: _filteredMembers.length + (_totalPages > 1 ? 1 : 0) + 1, // +1 for bottom padding
                          ),
                        ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill(String label, String value) {
    final isActive = _statusFilter == value;
    return GestureDetector(
      onTap: () => _onStatusFilterChanged(value),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: NeonTheme.spacing2XL,
          vertical: NeonTheme.spacingMD,
        ),
        decoration: NeonTheme.pillButton(
          color: NeonTheme.neonGreen,
          isActive: isActive,
        ),
        child: Text(
          label,
          style: NeonTheme.labelMedium.copyWith(
            color: isActive ? Colors.black : NeonTheme.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    final status = (member['status'] ?? 'active').toString().toLowerCase();
    final name = member['name'] ?? '${member['first_name'] ?? ''} ${member['last_name'] ?? ''}'.trim();
    final email = member['email'] ?? 'No email';
    final phone = member['phone'] ?? member['phone_number'] ?? 'No phone';
    
    Color statusColor = NeonTheme.neonGreen;
    if (status == 'inactive') statusColor = NeonTheme.error;
    if (status == 'frozen') statusColor = NeonTheme.info;
    
    return PremiumListCard(
      title: name,
      subtitle: email != 'No email' ? email : phone,
      trailing: status.toUpperCase(),
      leadingIcon: Icons.person_rounded,
      accentColor: statusColor,
      onTap: () => _showMemberDialog(member: member),
      padding: EdgeInsets.all(NeonTheme.spacing2XL),
      customTrailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingSM, vertical: NeonTheme.spacingXS),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              status.toUpperCase(),
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: NeonTheme.spacingSM),
          GestureDetector(
            onTap: () => _deleteMember(member),
            child: Container(
              padding: EdgeInsets.all(NeonTheme.spacingSM),
              decoration: BoxDecoration(
                color: NeonTheme.neonRed.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(Icons.delete_rounded, color: NeonTheme.neonRed, size: 18.sp),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteMember(Map<String, dynamic> member) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text(
          'DELETE MEMBER',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ),
        content: Text(
          'Are you sure you want to delete ${member['name'] ?? member['first_name'] ?? 'this member'}? This action cannot be undone.',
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
        await api.membersApi.delete(member['id'] ?? member['_id']);
        Get.snackbar('Success', 'Member deleted successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
        _fetchMembers();
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete member: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
      }
    }
  }

  void _showMemberDialog({Map<String, dynamic>? member}) {
    // For new members, redirect to registration form instead of simple dialog
    if (member == null) {
      Get.toNamed(AppRoutes.frontDeskRegistrationNew);
      return;
    }
    // For editing existing members, show edit dialog
    String? fullName = member?['name']?.toString();
    List<String>? nameParts = fullName?.split(' ');
    final firstNameController = TextEditingController(text: member?['first_name'] ?? nameParts?[0] ?? '');
    final lastNameController = TextEditingController(text: member?['last_name'] ?? (nameParts != null && nameParts.length > 1 ? nameParts.sublist(1).join(' ') : ''));
    final emailController = TextEditingController(text: member?['email'] ?? '');
    final phoneController = TextEditingController(text: member?['phone'] ?? member?['phone_number'] ?? '');
    final addressController = TextEditingController(text: member?['address'] ?? '');
    final dateOfBirthController = TextEditingController(text: member?['date_of_birth'] ?? '');
    String selectedGender = member?['gender'] ?? 'male';
    String selectedStatus = member?['status'] ?? 'active';
    bool isSaving = false;

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) => Container(
          padding: EdgeInsets.all(NeonTheme.spacing2XL),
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
                        member == null ? 'CREATE MEMBER' : 'EDIT MEMBER',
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
                SizedBox(height: 24.h),
                
                // First Name
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: firstNameController,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'First Name *',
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
                
                // Last Name
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: lastNameController,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Last Name',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.person_outline_rounded, color: Colors.black54),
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
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Email',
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
                      labelText: 'Phone *',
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
                
                // Date of Birth
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: dateOfBirthController,
                    readOnly: true,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Date of Birth (YYYY-MM-DD)',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.calendar_today_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.95),
                      suffixIcon: IconButton(
                        icon: Icon(Icons.event_rounded, color: Colors.black54),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
                            firstDate: DateTime(1950),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            dateOfBirthController.text = '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                          }
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(height: NeonTheme.spacingLG),
                
                // Gender
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: selectedGender,
                    decoration: InputDecoration(
                      labelText: 'Gender',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.people_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    dropdownColor: Colors.white,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    items: ['male', 'female', 'other'].map((gender) {
                      return DropdownMenuItem(
                        value: gender,
                        child: Text(gender[0].toUpperCase() + gender.substring(1)),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => selectedGender = value ?? 'male'),
                  ),
                ),
                SizedBox(height: NeonTheme.spacingLG),
                
                // Status
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: InputDecoration(
                      labelText: 'Status',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.info_rounded, color: Colors.black54),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16.r),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    dropdownColor: Colors.white,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    items: ['active', 'inactive', 'frozen'].map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status[0].toUpperCase() + status.substring(1)),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => selectedStatus = value ?? 'active'),
                  ),
                ),
                SizedBox(height: 24.h),
                
                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isSaving ? null : () => Get.back(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.bgCardLight,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                        ),
                        child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isSaving ? null : () async {
                          if (firstNameController.text.trim().isEmpty || phoneController.text.trim().isEmpty) {
                            Get.snackbar('Error', 'First name and phone are required', backgroundColor: NeonTheme.error, colorText: Colors.white);
                            return;
                          }
                          
                          setState(() => isSaving = true);
                          try {
                            final data = {
                              'first_name': firstNameController.text.trim(),
                              'last_name': lastNameController.text.trim(),
                              'email': emailController.text.trim(),
                              'phone': phoneController.text.trim(),
                              'gender': selectedGender,
                              'status': selectedStatus,
                            };
                            if (dateOfBirthController.text.isNotEmpty) {
                              data['date_of_birth'] = dateOfBirthController.text.trim();
                            }
                            if (addressController.text.isNotEmpty) {
                              data['address'] = addressController.text.trim();
                            }
                            
                            if (member == null) {
                              await api.membersApi.create(data);
                              Get.snackbar('Success', 'Member created successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            } else {
                              await api.membersApi.update(member['id'], data);
                              Get.snackbar('Success', 'Member updated successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            }
                            Get.back();
                            _fetchMembers();
                          } catch (e) {
                            Get.snackbar('Error', 'Failed to save member: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
                          } finally {
                            if (mounted) setState(() => isSaving = false);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: NeonTheme.neonGreen,
                          foregroundColor: Colors.black,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                        ),
                        child: isSaving
                            ? SizedBox(width: 20.w, height: 20.w, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.black)))
                            : Text(member == null ? 'Create' : 'Update', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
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

