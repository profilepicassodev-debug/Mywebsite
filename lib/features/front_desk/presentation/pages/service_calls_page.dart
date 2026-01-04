import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/utils/realtime_refresh_mixin.dart';
import 'package:intl/intl.dart';

class ServiceCallsPage extends StatefulWidget {
  const ServiceCallsPage({super.key});

  @override
  State<ServiceCallsPage> createState() => _ServiceCallsPageState();
}

class _ServiceCallsPageState extends State<ServiceCallsPage> with RealtimeRefreshMixin {
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _serviceCalls = [];
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _scheduledDate;

  @override
  void initState() {
    super.initState();
    // Start real-time auto-refresh (fetches immediately, then every 10 seconds)
    startAutoRefresh();
  }
  
  // Override fetchData from RealtimeRefreshMixin
  @override
  Future<void> fetchData() async {
    return _fetchServiceCalls();
  }

  @override
  void dispose() {
    _memberIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _fetchServiceCalls() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching service calls...');
      final response = await api.frontDeskApi.getServiceCalls();
      final data = response;
      print('✅ Service calls response: ${data.runtimeType}');
      
      List<Map<String, dynamic>> callsList = [];
      if (response is List) {
        callsList = List<Map<String, dynamic>>.from(response.map((item) => item as Map<String, dynamic>));
      } else if (response is Map) {
        final mapResponse = response as Map;
        final dynamicData = mapResponse['data'];
        if (dynamicData != null && dynamicData is List) {
          final listData = dynamicData as List;
          callsList = List<Map<String, dynamic>>.from(listData.map((item) => item as Map<String, dynamic>));
        }
      }
      
      print('✅ Parsed ${callsList.length} service calls');
      setState(() {
        _serviceCalls = callsList;
      });
    } catch (e) {
      print('❌ Error fetching service calls: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch service calls. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      setState(() => _serviceCalls = []);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _createServiceCall() async {
    if (!_formKey.currentState!.validate()) return;
    if (_scheduledDate == null) {
      Get.snackbar('Error', 'Please select a scheduled date');
      return;
    }

    try {
      await api.frontDeskApi.createServiceCall({
        'member_id': _memberIdController.text,
        'scheduled_date': _scheduledDate!.toIso8601String().split('T')[0],
        'notes': _notesController.text,
        'call_type': 'first',
      });
      Get.snackbar('Success', 'Service call scheduled successfully!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
      setState(() {
        _showForm = false;
        _memberIdController.clear();
        _notesController.clear();
        _scheduledDate = null;
      });
      _fetchServiceCalls();
    } catch (e) {
      Get.snackbar('Error', 'Failed to schedule service call: ${e.toString()}');
    }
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
      case 'scheduled':
        return NeonTheme.neonBlue;
      case 'pending':
        return NeonTheme.neonOrange;
      default:
        return NeonTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final upcomingCalls = _serviceCalls.where((call) {
      final date = call['scheduled_date'] != null
          ? DateTime.tryParse(call['scheduled_date'].toString())
          : null;
      return date != null && date.isAfter(DateTime.now());
    }).length;

    final completedCalls = _serviceCalls.where((call) => (call['status'] ?? '').toString().toLowerCase() == 'completed').length;

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Service Calls', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.white),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
          : RefreshIndicator(
              onRefresh: _fetchServiceCalls,
              color: NeonTheme.neonBlue,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(NeonTheme.spacingLG),
                child: Column(
                  children: [
                    // Stats
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard('Upcoming', '$upcomingCalls', Icons.upcoming_rounded, NeonTheme.neonBlue),
                        ),
                        SizedBox(width: NeonTheme.spacingMD),
                        Expanded(
                          child: _buildStatCard('Completed', '$completedCalls', Icons.check_circle_rounded, NeonTheme.neonGreen),
                        ),
                      ],
                    ),
                    SizedBox(height: NeonTheme.spacingXL),

                    // Create Form
                    if (_showForm)
                      Container(
                        padding: EdgeInsets.all(NeonTheme.spacingXL),
                        margin: EdgeInsets.only(bottom: NeonTheme.spacingLG),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: NeonTheme.bgCardLight, width: 1),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Schedule Service Call', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                              SizedBox(height: NeonTheme.spacingXL),
                              _buildFormField(
                                controller: _memberIdController,
                                label: 'Member ID',
                                icon: Icons.person_rounded,
                                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                              ),
                              SizedBox(height: NeonTheme.spacingLG),
                              GestureDetector(
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now().add(const Duration(days: 365)),
                                    builder: (context, child) {
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          colorScheme: ColorScheme.dark(
                                            primary: NeonTheme.neonBlue,
                                            surface: NeonTheme.bgCard,
                                          ),
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );
                                  if (date != null) {
                                    setState(() => _scheduledDate = date);
                                  }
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
                                        _scheduledDate != null
                                            ? DateFormat('MMM dd, yyyy').format(_scheduledDate!)
                                            : 'Select Scheduled Date',
                                        style: TextStyle(
                                          color: _scheduledDate != null ? NeonTheme.textPrimary : NeonTheme.textSecondary,
                                          fontSize: 15.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: NeonTheme.spacingLG),
                              _buildFormField(
                                controller: _notesController,
                                label: 'Notes',
                                icon: Icons.note_rounded,
                                maxLines: 3,
                              ),
                              SizedBox(height: NeonTheme.spacingXL),
                              ElevatedButton(
                                onPressed: _createServiceCall,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: NeonTheme.neonBlue,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(vertical: NeonTheme.spacingMD),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                  minimumSize: Size(double.infinity, 0),
                                ),
                                child: Text('Schedule Call', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Service Calls List
                    if (_serviceCalls.isEmpty)
                      Container(
                        padding: EdgeInsets.all(NeonTheme.spacing4XL),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.phone_disabled_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: 16.h),
                            Text('No service calls found', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary)),
                          ],
                        ),
                      )
                    else
                      ...(_serviceCalls.map((call) => _buildCallCard(call)).toList()),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return PremiumStatCard(
      title: title,
      value: value,
      icon: icon,
      accentColor: color,
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: NeonTheme.textSecondary),
          prefixIcon: Icon(icon, color: NeonTheme.textSecondary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white.withOpacity(0.95),
        ),
      ),
    );
  }

  Widget _buildCallCard(Map<String, dynamic> call) {
    final memberName = call['member_name'] ?? call['member']?['name'] ?? 'Unknown';
    final scheduledDate = _formatDate(call['scheduled_date'] ?? call['date']);
    final status = (call['status'] ?? 'scheduled').toString().toLowerCase();
    final notes = call['notes'] ?? '';
    final statusColor = _getStatusColor(status);

    IconData statusIcon = Icons.phone_rounded;
    switch (status) {
      case 'completed':
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'scheduled':
        statusIcon = Icons.schedule_rounded;
        break;
      default:
        statusIcon = Icons.phone_rounded;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: NeonTheme.spacingMD),
      child: PremiumListCard(
        title: memberName,
        subtitle: scheduledDate,
        trailing: status.toUpperCase(),
        leadingIcon: statusIcon,
        accentColor: statusColor,
        onTap: () => _editServiceCall(call),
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
              onTap: () => _deleteServiceCall(call),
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

  Future<void> _editServiceCall(Map<String, dynamic> call) async {
    final memberIdController = TextEditingController(text: call['member_id']?.toString() ?? '');
    final notesController = TextEditingController(text: call['notes'] ?? '');
    DateTime? scheduledDate = call['scheduled_date'] != null 
        ? DateTime.tryParse(call['scheduled_date'].toString()) 
        : null;

    await Get.bottomSheet(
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
                    Expanded(child: Text('EDIT SERVICE CALL', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20.sp, color: Colors.white, letterSpacing: 2.0))),
                    IconButton(icon: Icon(Icons.close_rounded, color: NeonTheme.textSecondary), onPressed: () => Get.back()),
                  ],
                ),
                SizedBox(height: NeonTheme.spacing2XL),
                _buildFormField(controller: memberIdController, label: 'Member ID', icon: Icons.person_rounded),
                SizedBox(height: 16.h),
                GestureDetector(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: scheduledDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) setState(() => scheduledDate = date);
                  },
                  child: Container(
                    padding: EdgeInsets.all(NeonTheme.spacingLG),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.95), borderRadius: BorderRadius.circular(16.r)),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today_rounded, color: NeonTheme.textSecondary),
                        SizedBox(width: NeonTheme.spacingMD),
                        Text(scheduledDate != null ? DateFormat('MMM dd, yyyy').format(scheduledDate!) : 'Select Date', style: TextStyle(color: scheduledDate != null ? NeonTheme.textPrimary : NeonTheme.textSecondary, fontSize: 15.sp)),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16.h),
                _buildFormField(controller: notesController, label: 'Notes', icon: Icons.note_rounded, maxLines: 3),
                SizedBox(height: NeonTheme.spacing2XL),
                ElevatedButton(
                  onPressed: scheduledDate == null ? null : () async {
                    try {
                      await api.frontDeskApi.updateServiceCall(call['id'] ?? call['_id'], {
                        'member_id': memberIdController.text.trim(),
                        'scheduled_date': scheduledDate!.toIso8601String().split('T')[0],
                        'notes': notesController.text.trim(),
                      });
                      Get.back();
                      Get.snackbar('Success', 'Service call updated successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
                      _fetchServiceCalls();
                    } catch (e) {
                      Get.snackbar('Error', 'Failed to update: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: NeonTheme.neonBlue, foregroundColor: Colors.white, padding: EdgeInsets.symmetric(vertical: 14.h), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)), minimumSize: Size(double.infinity, 0)),
                  child: Text('UPDATE', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Future<void> _deleteServiceCall(Map<String, dynamic> call) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text('DELETE SERVICE CALL', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        content: Text('Are you sure you want to delete this service call?', style: TextStyle(color: NeonTheme.textSecondary)),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('CANCEL', style: TextStyle(color: NeonTheme.textSecondary, fontWeight: FontWeight.w700))),
          TextButton(onPressed: () => Get.back(result: true), child: Text('DELETE', style: TextStyle(color: NeonTheme.neonRed, fontWeight: FontWeight.w700))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await api.frontDeskApi.deleteServiceCall(call['id'] ?? call['_id']);
        Get.snackbar('Success', 'Service call deleted successfully', backgroundColor: NeonTheme.success, colorText: Colors.white);
        _fetchServiceCalls();
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete: ${e.toString()}', backgroundColor: NeonTheme.error, colorText: Colors.white);
      }
    }
  }
}
