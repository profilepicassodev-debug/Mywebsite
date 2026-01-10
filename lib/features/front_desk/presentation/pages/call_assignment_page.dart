import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class CallAssignmentPage extends StatefulWidget {
  const CallAssignmentPage({super.key});

  @override
  State<CallAssignmentPage> createState() => _CallAssignmentPageState();
}

class _CallAssignmentPageState extends State<CallAssignmentPage> {
  List<Map<String, dynamic>> _assignments = [];
  List<Map<String, dynamic>> _filteredAssignments = [];
  bool _loading = true;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchCallAssignments();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchCallAssignments() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching call assignments...');
      final assignmentsList = await api.frontDeskApi.getCallAssignments();
      final List<Map<String, dynamic>> processedAssignments = (assignmentsList as List).map((item) {
        if (item is Map<String, dynamic>) {
          return item;
        }
        return <String, dynamic>{};
      }).where((item) => item.isNotEmpty).cast<Map<String, dynamic>>().toList();
      
      print('✅ Parsed ${processedAssignments.length} call assignments');
      setState(() {
        _assignments = processedAssignments;
        _filteredAssignments = processedAssignments;
      });
    } catch (e) {
      print('❌ Error fetching call assignments: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch call assignments. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      if (mounted) {
        setState(() {
          _assignments = [];
          _filteredAssignments = [];
        });
      }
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
        _filteredAssignments = _assignments;
      } else {
        _filteredAssignments = _assignments.where((assignment) {
          final enquiryName = (assignment['enquiry_name'] ?? assignment['enquiry']?['name'] ?? '').toString().toLowerCase();
          final counsellorName = (assignment['counsellor_name'] ?? assignment['counsellor']?['name'] ?? '').toString().toLowerCase();
          final status = (assignment['status'] ?? '').toString().toLowerCase();
          final searchLower = query.toLowerCase();
          return enquiryName.contains(searchLower) || counsellorName.contains(searchLower) || status.contains(searchLower);
        }).toList();
      }
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return NeonTheme.neonGreen;
      case 'pending':
        return NeonTheme.neonOrange;
      case 'in_progress':
        return NeonTheme.neonBlue;
      default:
        return NeonTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCallAssignmentDialog(),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'New Assignment',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
            : RefreshIndicator(
                onRefresh: _fetchCallAssignments,
                color: NeonTheme.neonBlue,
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
                                Icons.assignment_rounded,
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
                                    'CALL ASSIGNMENTS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage call assignments',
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
                              hintText: 'Search assignments...',
                              hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                              prefixIcon: Icon(Icons.search, color: NeonTheme.neonBlue, size: 22.sp),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Assignments List
                    _filteredAssignments.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonBlue,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.phone_disabled_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No call assignments found',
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
                                  child: _buildAssignmentCard(_filteredAssignments[index]),
                                );
                              },
                              childCount: _filteredAssignments.length,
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

  Widget _buildAssignmentCard(Map<String, dynamic> assignment) {
    final enquiryName = assignment['enquiry_name'] ?? assignment['enquiry']?['name'] ?? 'Unknown';
    final counsellorName = assignment['counsellor_name'] ?? assignment['counsellor']?['name'] ?? 'N/A';
    final status = (assignment['status'] ?? 'pending').toString().toLowerCase();
    final statusColor = _getStatusColor(status);

    IconData statusIcon = Icons.pending_rounded;
    switch (status) {
      case 'completed':
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'in_progress':
        statusIcon = Icons.phone_in_talk_rounded;
        break;
      default:
        statusIcon = Icons.phone_rounded;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: enquiryName,
        subtitle: 'Counsellor: $counsellorName',
        trailing: status.toUpperCase(),
        leadingIcon: statusIcon,
        accentColor: statusColor,
        onTap: () => _editAssignment(assignment),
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
              onTap: () => _deleteAssignment(assignment),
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

  Future<void> _editAssignment(Map<String, dynamic> assignment) async {
    String? selectedEnquiryId = assignment['enquiry_id']?.toString();
    String? selectedCounsellorId = assignment['counsellor_id']?.toString();
    final notesController = TextEditingController(text: assignment['notes'] ?? '');
    List<Map<String, dynamic>> enquiries = [];
    List<Map<String, dynamic>> counsellors = [];
    bool isLoadingData = true;
    bool isSaving = false;

    Future<void> loadData() async {
      try {
        final enquiriesList = await api.frontDeskApi.getEnquiries();
        final staffList = await api.staffApi.getAll();
        
        if (mounted) {
          setState(() {
            enquiries = (enquiriesList as List).cast<Map<String, dynamic>>();
            counsellors = (staffList as List).where((s) {
              final role = (s['role'] ?? '').toString().toLowerCase();
              return role == 'front_desk' || role == 'counsellor';
            }).cast<Map<String, dynamic>>().toList();
            isLoadingData = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => isLoadingData = false);
          Get.snackbar('Error', 'Failed to load data: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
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
                          'EDIT ASSIGNMENT',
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
                      padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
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
                    // Counsellor dropdown
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: DropdownButton<String>(
                        value: selectedCounsellorId,
                        isExpanded: true,
                        hint: Text('Select Counsellor', style: TextStyle(color: NeonTheme.textSecondary)),
                        items: counsellors.map((c) => DropdownMenuItem(
                          value: c['id']?.toString() ?? c['_id']?.toString(),
                          child: Text(c['name'] ?? 'Unknown'),
                        )).toList(),
                        onChanged: (val) => setState(() => selectedCounsellorId = val),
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
                      onPressed: isSaving || selectedEnquiryId == null || selectedCounsellorId == null ? null : () async {
                        setState(() => isSaving = true);
                        try {
                          await api.frontDeskApi.updateCallAssignment(assignment['id'] ?? assignment['_id'], {
                            'enquiry_id': selectedEnquiryId,
                            'counsellor_id': selectedCounsellorId,
                            'notes': notesController.text.trim(),
                          });
                          Get.back();
                          Get.snackbar('Success', 'Assignment updated successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                          _fetchCallAssignments();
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

  Future<void> _deleteAssignment(Map<String, dynamic> assignment) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text('DELETE ASSIGNMENT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        content: Text('Are you sure you want to delete this call assignment?', style: TextStyle(color: NeonTheme.textSecondary)),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('CANCEL', style: TextStyle(color: NeonTheme.textSecondary, fontWeight: FontWeight.w700))),
          TextButton(onPressed: () => Get.back(result: true), child: Text('DELETE', style: TextStyle(color: NeonTheme.neonRed, fontWeight: FontWeight.w700))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await api.frontDeskApi.deleteCallAssignment(assignment['id'] ?? assignment['_id']);
        Get.snackbar('Success', 'Assignment deleted successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
        _fetchCallAssignments();
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
      }
    }
  }

  void _showCallAssignmentDialog() {
    String? selectedEnquiryId;
    String? selectedCounsellorId;
    final notesController = TextEditingController();
    List<Map<String, dynamic>> enquiries = [];
    List<Map<String, dynamic>> counsellors = [];
    bool isLoadingData = true;
    bool isSaving = false;

    // Load enquiries and counsellors
    Future<void> loadData() async {
      try {
        final enquiriesList = await api.frontDeskApi.getEnquiries();
        final staffList = await api.staffApi.getAll();
        
        if (mounted) {
          setState(() {
            enquiries = (enquiriesList as List).cast<Map<String, dynamic>>();
            counsellors = (staffList as List).where((s) {
              final role = (s['role'] ?? '').toString().toLowerCase();
              return role == 'front_desk' || role == 'counsellor';
            }).cast<Map<String, dynamic>>().toList();
            isLoadingData = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => isLoadingData = false);
          Get.snackbar('Error', 'Failed to load data: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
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
                          'ASSIGN CALL',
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
                      padding: EdgeInsets.all(NeonTheme.spacingXL),
                      child: CircularProgressIndicator(color: NeonTheme.neonBlue),
                    ))
                  else ...[
                    // Enquiry Selection
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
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
                    
                    // Counsellor Selection
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: DropdownButtonFormField<String>(
                        value: selectedCounsellorId,
                        decoration: InputDecoration(
                          labelText: 'Assign To (Counsellor)',
                          labelStyle: TextStyle(color: Colors.black54),
                          prefixIcon: Icon(Icons.person_rounded, color: Colors.black54),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16.r),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        dropdownColor: Colors.white,
                        style: TextStyle(color: Colors.black, fontSize: 15.sp),
                        items: counsellors.map((counsellor) {
                          final name = counsellor['name'] ?? 'Unknown';
                          final id = counsellor['id'] ?? counsellor['_id'];
                          return DropdownMenuItem<String>(
                            value: id.toString(),
                            child: Text(name),
                          );
                        }).toList(),
                        onChanged: (value) => setState(() => selectedCounsellorId = value),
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
                              if (selectedEnquiryId == null) {
                                Get.snackbar('Error', 'Please select an enquiry', backgroundColor: NeonTheme.error, colorText: Colors.white);
                                return;
                              }
                              
                              setState(() => isSaving = true);
                              try {
                                final data = {
                                  'enquiry_id': selectedEnquiryId,
                                  'notes': notesController.text.trim(),
                                };
                                if (selectedCounsellorId != null) {
                                  data['assigned_to'] = selectedCounsellorId;
                                }
                                
                                await api.frontDeskApi.createCallAssignment(data);
                                Get.snackbar('Success', 'Call assigned successfully', backgroundColor: NeonTheme.neonBlue, colorText: Colors.white);
                                Get.back();
                                _fetchCallAssignments();
                              } catch (e) {
                                Get.snackbar('Error', 'Failed to assign call: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
                                if (mounted) setState(() => isSaving = false);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: NeonTheme.neonBlue,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                            ),
                            child: isSaving
                                ? SizedBox(width: 20.w, height: 20.w, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                                : Text('Assign', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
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
