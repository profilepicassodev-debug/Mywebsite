import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class AdminEnquiriesPage extends StatefulWidget {
  const AdminEnquiriesPage({super.key});

  @override
  State<AdminEnquiriesPage> createState() => _AdminEnquiriesPageState();
}

class _AdminEnquiriesPageState extends State<AdminEnquiriesPage> {
  List<Map<String, dynamic>> _enquiries = [];
  bool _loading = true;
  String _searchQuery = '';
  String _statusFilter = 'all';
  String _typeFilter = 'all';

  @override
  void initState() {
    super.initState();
    _fetchEnquiries();
  }

  Future<void> _fetchEnquiries() async {
    setState(() => _loading = true);
    try {
      final params = <String, String>{};
      if (_statusFilter != 'all') params['status'] = _statusFilter;
      if (_typeFilter != 'all') params['type'] = _typeFilter;
      
      final response = await api.enquiriesApi.getAll(params: params);
      List<Map<String, dynamic>> enquiriesList = [];
      
      if (response is List) {
        enquiriesList = List<Map<String, dynamic>>.from(response);
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            enquiriesList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
          }
        } catch (e) {
          enquiriesList = [];
        }
      }
      
      setState(() {
        _enquiries = enquiriesList;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load enquiries: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredEnquiries {
    var filtered = _enquiries;
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((enq) {
        final name = (enq['name'] ?? enq['first_name'] ?? '').toString().toLowerCase();
        final email = (enq['email'] ?? '').toString().toLowerCase();
        final phone = (enq['phone'] ?? '').toString().toLowerCase();
        final query = _searchQuery.toLowerCase();
        return name.contains(query) || email.contains(query) || phone.contains(query);
      }).toList();
    }
    return filtered;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'new':
        return NeonTheme.neonBlue;
      case 'in_progress':
        return NeonTheme.neonYellow;
      case 'resolved':
        return NeonTheme.neonGreen;
      case 'archived':
        return NeonTheme.textTertiary;
      default:
        return NeonTheme.textTertiary;
    }
  }

  void _showEnquiryDetails(Map<String, dynamic> enquiry) {
    final statusColor = _getStatusColor(enquiry['status'] ?? 'new');
    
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
                children: [
                  Expanded(
                    child: Text(
                      'ENQUIRY DETAILS',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 20.sp,
                        color: Colors.white,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit_rounded, color: NeonTheme.neonBlue, size: 24.sp),
                    onPressed: () {
                      Get.back();
                      _editEnquiry(enquiry);
                    },
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: NeonTheme.textSecondary),
                    onPressed: () => Get.back(),
                  ),
                ],
              ),
              SizedBox(height: NeonTheme.spacing2XL),
              _buildDetailRow('Name', enquiry['name'] ?? enquiry['first_name'] ?? 'Unknown'),
              _buildDetailRow('Email', enquiry['email'] ?? '-'),
              _buildDetailRow('Phone', enquiry['phone'] ?? '-'),
              _buildDetailRow('Status', (enquiry['status'] ?? 'new').toString().toUpperCase(), statusColor),
              if (enquiry['subject'] != null) _buildDetailRow('Subject', enquiry['subject']),
              if (enquiry['message'] != null) ...[
                SizedBox(height: NeonTheme.spacingLG),
                Text(
                  'MESSAGE',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: NeonTheme.textSecondary,
                    letterSpacing: 1.0,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  enquiry['message'] ?? '',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ],
              SizedBox(height: NeonTheme.spacing2XL),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () async {
                        try {
                          await api.enquiriesApi.update(enquiry['id'], {'status': 'in_progress'});
                          Get.back();
                          Get.snackbar('Success', 'Status updated');
                          _fetchEnquiries();
                        } catch (e) {
                          Get.snackbar('Error', 'Failed to update: ${e.toString()}');
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonYellow,
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Center(
                          child: Text(
                            'IN PROGRESS',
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
                      onTap: () async {
                        try {
                          await api.enquiriesApi.update(enquiry['id'], {'status': 'resolved'});
                          Get.back();
                          Get.snackbar('Success', 'Enquiry resolved');
                          _fetchEnquiries();
                        } catch (e) {
                          Get.snackbar('Error', 'Failed to update: ${e.toString()}');
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonGreen,
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                        child: Center(
                          child: Text(
                            'RESOLVE',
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
      padding: EdgeInsets.only(bottom: 16.h),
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
        onPressed: () => _showEnquiryDialog(),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_task_rounded, color: Colors.black),
        label: Text(
          'New Enquiry',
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
                onRefresh: _fetchEnquiries,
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
                                Icons.help_outline_rounded,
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
                                    'ENQUIRIES',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage member enquiries',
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
                            onChanged: (value) => setState(() => _searchQuery = value),
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search enquiries...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonGreen, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Filter Pills
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildFilterPill('All', 'all', _statusFilter),
                              SizedBox(width: 12.w),
                              _buildFilterPill('New', 'new', _statusFilter),
                              SizedBox(width: 12.w),
                              _buildFilterPill('In Progress', 'in_progress', _statusFilter),
                              SizedBox(width: 12.w),
                              _buildFilterPill('Resolved', 'resolved', _statusFilter),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Enquiries List
                    _filteredEnquiries.isEmpty
                        ? SliverFillRemaining(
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
                                      Icon(Icons.inbox_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No enquiries found',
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
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildEnquiryCard(_filteredEnquiries[index]),
                                );
                              },
                              childCount: _filteredEnquiries.length,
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

  Widget _buildFilterPill(String label, String value, String currentFilter) {
    final isActive = currentFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _statusFilter = value;
        });
        _fetchEnquiries();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingXL, vertical: NeonTheme.spacingMD),
        decoration: BoxDecoration(
          color: isActive ? NeonTheme.neonGreen : NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(100.r),
        ),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: isActive ? Colors.black : NeonTheme.textSecondary,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildEnquiryCard(Map<String, dynamic> enquiry) {
    final status = enquiry['status'] ?? 'new';
    final statusColor = _getStatusColor(status);
    
    return PremiumListCard(
      title: enquiry['name'] ?? enquiry['first_name'] ?? 'Unknown',
      subtitle: enquiry['email'] ?? enquiry['phone'] ?? '-',
      trailing: status.toString().toUpperCase().replaceAll('_', ' '),
      leadingIcon: Icons.inbox_rounded,
      accentColor: statusColor,
      onTap: () => _showEnquiryDetails(enquiry),
      padding: EdgeInsets.all(NeonTheme.spacing2XL),
      customTrailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              status.toString().toUpperCase().replaceAll('_', ' '),
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: () => _deleteEnquiry(enquiry),
            child: Container(
              padding: EdgeInsets.all(6.w),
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

  Future<void> _deleteEnquiry(Map<String, dynamic> enquiry) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text(
          'DELETE ENQUIRY',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ),
        content: Text(
          'Are you sure you want to delete enquiry from ${enquiry['name'] ?? enquiry['first_name'] ?? 'this person'}? This action cannot be undone.',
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
        await api.enquiriesApi.delete(enquiry['id'] ?? enquiry['_id']);
        Get.snackbar('Success', 'Enquiry deleted successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
        _fetchEnquiries();
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete enquiry: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
      }
    }
  }

  void _showEnquiryDialog({Map<String, dynamic>? enquiry}) {
    final nameController = TextEditingController(text: enquiry?['name'] ?? enquiry?['first_name'] ?? '');
    final emailController = TextEditingController(text: enquiry?['email'] ?? '');
    final phoneController = TextEditingController(text: enquiry?['phone'] ?? '');
    final subjectController = TextEditingController(text: enquiry?['subject'] ?? '');
    final messageController = TextEditingController(text: enquiry?['message'] ?? '');
    String selectedStatus = enquiry?['status'] ?? 'new';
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
                        enquiry == null ? 'CREATE ENQUIRY' : 'EDIT ENQUIRY',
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
                
                // Subject
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: subjectController,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Subject',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Icon(Icons.subject_rounded, color: Colors.black54),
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
                
                // Message
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: TextField(
                    controller: messageController,
                    maxLines: 4,
                    style: TextStyle(color: Colors.black, fontSize: 15.sp),
                    decoration: InputDecoration(
                      labelText: 'Message',
                      labelStyle: TextStyle(color: Colors.black54),
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 60.h),
                        child: Icon(Icons.message_rounded, color: Colors.black54),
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
                    items: ['new', 'in_progress', 'resolved', 'archived'].map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status[0].toUpperCase() + status.substring(1).replaceAll('_', ' ')),
                      );
                    }).toList(),
                    onChanged: (value) => setState(() => selectedStatus = value ?? 'new'),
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
                          if (nameController.text.trim().isEmpty || phoneController.text.trim().isEmpty) {
                            Get.snackbar('Error', 'Name and phone are required', backgroundColor: NeonTheme.error, colorText: Colors.white);
                            return;
                          }
                          
                          setState(() => isSaving = true);
                          try {
                            final data = {
                              'name': nameController.text.trim(),
                              'email': emailController.text.trim(),
                              'phone': phoneController.text.trim(),
                              'status': selectedStatus,
                            };
                            if (subjectController.text.isNotEmpty) {
                              data['subject'] = subjectController.text.trim();
                            }
                            if (messageController.text.isNotEmpty) {
                              data['message'] = messageController.text.trim();
                            }
                            
                            if (enquiry == null) {
                              await api.enquiriesApi.create(data);
                              Get.snackbar('Success', 'Enquiry created successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            } else {
                              await api.enquiriesApi.update(enquiry['id'], data);
                              Get.snackbar('Success', 'Enquiry updated successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                            }
                            Get.back();
                            _fetchEnquiries();
                          } catch (e) {
                            Get.snackbar('Error', 'Failed to save enquiry: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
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
                            : Text(enquiry == null ? 'Create' : 'Update', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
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

  void _editEnquiry(Map<String, dynamic> enquiry) {
    _showEnquiryDialog(enquiry: enquiry);
  }
}

