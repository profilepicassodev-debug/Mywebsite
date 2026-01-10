import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class FollowUpPage extends StatefulWidget {
  const FollowUpPage({super.key});

  @override
  State<FollowUpPage> createState() => _FollowUpPageState();
}

class _FollowUpPageState extends State<FollowUpPage> {
  List<Map<String, dynamic>> _followUps = [];
  List<Map<String, dynamic>> _filteredFollowUps = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchFollowUps();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchFollowUps() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching follow-ups...');
      final followUpsList = await api.frontDeskApi.getFollowUps();
      final List<Map<String, dynamic>> processedFollowUps = (followUpsList as List).map((item) {
        if (item is Map<String, dynamic>) {
          return item;
        }
        return <String, dynamic>{};
      }).where((item) => item.isNotEmpty).cast<Map<String, dynamic>>().toList();
      
      print('✅ Parsed ${processedFollowUps.length} follow-ups');
      setState(() {
        _followUps = processedFollowUps;
        _filteredFollowUps = processedFollowUps;
      });
    } catch (e) {
      print('❌ Error fetching follow-ups: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch follow-ups. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      setState(() {
        _followUps = [];
        _filteredFollowUps = [];
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredFollowUps = _followUps;
      } else {
        _filteredFollowUps = _followUps.where((followUp) {
          final memberName = (followUp['member_name'] ?? followUp['member']?['name'] ?? '').toString().toLowerCase();
          final date = (followUp['follow_up_date'] ?? followUp['date'] ?? '').toString().toLowerCase();
          final status = (followUp['status'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return memberName.contains(searchLower) || date.contains(searchLower) || status.contains(searchLower);
        }).toList();
      }
    });
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    try {
      final dateTime = DateTime.parse(date.toString());
      return DateFormat('MMM dd, yyyy').format(dateTime);
    } catch (e) {
      return date.toString();
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return NeonTheme.neonGreen;
      case 'pending':
        return NeonTheme.neonOrange;
      case 'overdue':
        return NeonTheme.warning;
      default:
        return NeonTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFollowUpDialog(),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'New Follow-up',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonOrange))
            : RefreshIndicator(
                onRefresh: _fetchFollowUps,
                color: NeonTheme.neonOrange,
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
                                color: NeonTheme.neonOrange.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.update_rounded,
                                color: NeonTheme.neonOrange,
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
                                    'FOLLOW-UPS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage member follow-ups',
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
                            controller: _searchController,
                            onChanged: _onSearchChanged,
                            style: NeonTheme.bodyMedium,
                            decoration: InputDecoration(
                              hintText: 'Search follow-ups...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Follow-ups List
                    _filteredFollowUps.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonOrange,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.calendar_today_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No follow-ups found',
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
                                  child: _buildFollowUpCard(_filteredFollowUps[index]),
                                );
                              },
                              childCount: _filteredFollowUps.length,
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

  Widget _buildFollowUpCard(Map<String, dynamic> followUp) {
    final memberName = followUp['member_name'] ?? followUp['member']?['name'] ?? 'Unknown';
    final date = _formatDate(followUp['follow_up_date'] ?? followUp['date']);
    final status = (followUp['status'] ?? 'pending').toString().toLowerCase();
    final statusColor = _getStatusColor(status);
    
    IconData statusIcon = Icons.pending_rounded;
    switch (status) {
      case 'completed':
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'cancelled':
        statusIcon = Icons.close_rounded;
        break;
      default:
        statusIcon = Icons.pending_rounded;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: memberName,
        subtitle: date,
        trailing: status.toUpperCase(),
        leadingIcon: statusIcon,
        accentColor: statusColor,
        onTap: () => _editFollowUp(followUp),
        padding: EdgeInsets.all(NeonTheme.spacingLG),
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
              ),
            ),
            SizedBox(width: NeonTheme.spacingSM),
            GestureDetector(
              onTap: () => _deleteFollowUp(followUp),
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
      ),
    );
  }

  Future<void> _editFollowUp(Map<String, dynamic> followUp) async {
    String? selectedEnquiryId = followUp['enquiry_id']?.toString();
    final notesController = TextEditingController(text: followUp['notes'] ?? '');
    DateTime? followUpDate = followUp['follow_up_date'] != null 
        ? DateTime.tryParse(followUp['follow_up_date'].toString()) 
        : DateTime.now();
    List<Map<String, dynamic>> enquiries = [];
    bool isLoadingData = true;
    bool isSaving = false;

    Future<void> loadData() async {
      try {
        final enquiriesList = await api.frontDeskApi.getEnquiries();
        
        if (mounted) {
          setState(() {
            enquiries = (enquiriesList as List).cast<Map<String, dynamic>>();
            isLoadingData = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => isLoadingData = false);
          Get.snackbar('Error', 'Failed to load enquiries: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
        }
      }
    }

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) {
          if (isLoadingData && enquiries.isEmpty) {
            loadData();
          }
          
          return Container(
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
                          'EDIT FOLLOW-UP',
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
                  if (isLoadingData)
                    Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
                  else ...[
                    // Enquiry dropdown
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: DropdownButton<String>(
                        value: selectedEnquiryId,
                        isExpanded: true,
                        hint: Text('Select Enquiry', style: TextStyle(color: NeonTheme.textSecondary)),
                        items: enquiries.map((e) => DropdownMenuItem(
                          value: e['id']?.toString() ?? e['_id']?.toString(),
                          child: Text(e['name'] ?? e['first_name'] ?? 'Unknown'),
                        )).toList(),
                        onChanged: (val) => setState(() => selectedEnquiryId = val),
                      ),
                    ),
                    SizedBox(height: NeonTheme.spacingLG),
                    // Follow-up date
                    GestureDetector(
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: followUpDate ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) setState(() => followUpDate = date);
                      },
                      child: Container(
                        padding: EdgeInsets.all(NeonTheme.spacingLG),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today_rounded, color: NeonTheme.textSecondary),
                            SizedBox(width: NeonTheme.spacingMD),
                            Text(
                              followUpDate != null 
                                  ? DateFormat('MMM dd, yyyy').format(followUpDate!)
                                  : 'Select Follow-up Date',
                              style: TextStyle(
                                color: followUpDate != null ? NeonTheme.textPrimary : NeonTheme.textSecondary,
                                fontSize: 15.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: NeonTheme.spacingLG),
                    // Notes
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: TextField(
                        controller: notesController,
                        maxLines: 3,
                        style: TextStyle(color: Colors.black, fontSize: 15.sp),
                        decoration: InputDecoration(
                          labelText: 'Notes',
                          labelStyle: TextStyle(color: Colors.black54),
                          prefixIcon: Icon(Icons.note_rounded, color: Colors.black54),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.r),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.95),
                        ),
                      ),
                    ),
                    SizedBox(height: NeonTheme.spacing2XL),
                    ElevatedButton(
                      onPressed: isSaving || selectedEnquiryId == null || followUpDate == null ? null : () async {
                        setState(() => isSaving = true);
                        try {
                          await api.frontDeskApi.updateFollowUp(followUp['id'] ?? followUp['_id'], {
                            'enquiry_id': selectedEnquiryId,
                            'follow_up_date': followUpDate!.toIso8601String().split('T')[0],
                            'notes': notesController.text.trim(),
                          });
                          Get.back();
                          Get.snackbar('Success', 'Follow-up updated successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                          _fetchFollowUps();
                        } catch (e) {
                          Get.snackbar('Error', 'Failed to update: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
                        } finally {
                          if (mounted) setState(() => isSaving = false);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.neonBlue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                        minimumSize: Size(double.infinity, 0),
                      ),
                      child: isSaving
                          ? SizedBox(width: 20.w, height: 20.w, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                          : Text('UPDATE', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Future<void> _deleteFollowUp(Map<String, dynamic> followUp) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text('DELETE FOLLOW-UP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        content: Text('Are you sure you want to delete this follow-up?', style: TextStyle(color: NeonTheme.textSecondary)),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('CANCEL', style: TextStyle(color: NeonTheme.textSecondary, fontWeight: FontWeight.w700))),
          TextButton(onPressed: () => Get.back(result: true), child: Text('DELETE', style: TextStyle(color: NeonTheme.neonRed, fontWeight: FontWeight.w700))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await api.frontDeskApi.deleteFollowUp(followUp['id'] ?? followUp['_id']);
        Get.snackbar('Success', 'Follow-up deleted successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
        _fetchFollowUps();
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
      }
    }
  }

  void _showFollowUpDialog() {
    String? selectedEnquiryId;
    final notesController = TextEditingController();
    List<Map<String, dynamic>> enquiries = [];
    bool isLoadingData = true;
    bool isSaving = false;

    // Load enquiries
    Future<void> loadData() async {
      try {
        final enquiriesList = await api.frontDeskApi.getEnquiries();
        
        if (mounted) {
          setState(() {
            enquiries = (enquiriesList as List).cast<Map<String, dynamic>>();
            isLoadingData = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => isLoadingData = false);
          Get.snackbar('Error', 'Failed to load enquiries: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
        }
      }
    }

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) {
          if (isLoadingData && enquiries.isEmpty) {
            loadData();
          }
          
          return Container(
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
                          'CREATE FOLLOW-UP',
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
                  
                  if (isLoadingData)
                    Center(child: Padding(
                      padding: EdgeInsets.all(20.w),
                      child: CircularProgressIndicator(color: NeonTheme.neonOrange),
                    ))
                  else ...[
                    // Enquiry Selection
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: DropdownButtonFormField<String>(
                        value: selectedEnquiryId,
                        decoration: InputDecoration(
                          labelText: 'Enquiry *',
                          labelStyle: TextStyle(color: Colors.black54),
                          prefixIcon: Icon(Icons.phone_rounded, color: Colors.black54),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.r),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        dropdownColor: Colors.white,
                        style: TextStyle(color: Colors.black, fontSize: 15.sp),
                        items: enquiries.map((enquiry) {
                          final name = enquiry['name'] ?? enquiry['first_name'] ?? 'Unknown';
                          final id = enquiry['id'] ?? enquiry['_id'];
                          return DropdownMenuItem<String>(
                            value: id.toString(),
                            child: Text(name),
                          );
                        }).toList(),
                        onChanged: (value) => setState(() => selectedEnquiryId = value),
                      ),
                    ),
                    SizedBox(height: NeonTheme.spacingLG),
                    
                    // Notes
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: TextField(
                        controller: notesController,
                        maxLines: 4,
                        style: TextStyle(color: Colors.black, fontSize: 15.sp),
                        decoration: InputDecoration(
                          labelText: 'Follow-up Notes *',
                          labelStyle: TextStyle(color: Colors.black54),
                          prefixIcon: Icon(Icons.note_rounded, color: Colors.black54),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.r),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.95),
                        ),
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
                              if (selectedEnquiryId == null || notesController.text.trim().isEmpty) {
                                Get.snackbar('Error', 'Enquiry and notes are required', backgroundColor: NeonTheme.error, colorText: Colors.white);
                                return;
                              }
                              
                              setState(() => isSaving = true);
                              try {
                                final data = {
                                  'enquiry_id': selectedEnquiryId,
                                  'notes': notesController.text.trim(),
                                };
                                
                                await api.frontDeskApi.createFollowUp(data);
                                Get.snackbar('Success', 'Follow-up created successfully', backgroundColor: NeonTheme.neonOrange, colorText: Colors.white);
                                Get.back();
                                _fetchFollowUps();
                              } catch (e) {
                                Get.snackbar('Error', 'Failed to create follow-up: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
                                if (mounted) setState(() => isSaving = false);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: NeonTheme.neonOrange,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                            ),
                            child: isSaving
                                ? SizedBox(width: 20.w, height: 20.w, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                                : Text('Create', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20.h),
                  ],
                ],
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}
