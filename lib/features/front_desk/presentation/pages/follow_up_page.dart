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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Follow-ups', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(Icons.add_rounded, color: Colors.white),
            onPressed: () => _showFollowUpDialog(),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonOrange))
          : Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(NeonTheme.spacingLG),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                      decoration: InputDecoration(
                        hintText: 'Search follow-ups...',
                        hintStyle: TextStyle(color: NeonTheme.textSecondary),
                        prefixIcon: Icon(Icons.search_rounded, color: NeonTheme.textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.95),
                      ),
                      onChanged: _onSearchChanged,
                    ),
                  ),
                ),
                Expanded(
                  child: _filteredFollowUps.isEmpty
                      ? Center(
                          child: Container(
                            padding: EdgeInsets.all(NeonTheme.spacing4XL),
                            decoration: BoxDecoration(
                              color: NeonTheme.bgCard,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.calendar_today_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                                SizedBox(height: NeonTheme.spacingLG),
                                Text(
                                  'No follow-ups found',
                                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchFollowUps,
                          color: NeonTheme.neonOrange,
                          child: ListView.builder(
                            itemCount: _filteredFollowUps.length,
                            padding: EdgeInsets.symmetric(horizontal: NeonTheme.spacingLG),
                            itemBuilder: (context, index) {
                              return _buildFollowUpCard(_filteredFollowUps[index]);
                            },
                          ),
                        ),
                ),
              ],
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
