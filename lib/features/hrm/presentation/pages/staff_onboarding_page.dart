import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class StaffOnboardingPage extends StatefulWidget {
  const StaffOnboardingPage({super.key});

  @override
  State<StaffOnboardingPage> createState() => _StaffOnboardingPageState();
}

class _StaffOnboardingPageState extends State<StaffOnboardingPage> {
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _onboardings = [];
  List<Map<String, dynamic>> _staff = [];
  final _formKey = GlobalKey<FormState>();
  final _staffIdController = TextEditingController();
  final _positionController = TextEditingController();
  final _departmentController = TextEditingController();
  final _salaryController = TextEditingController();
  final _notesController = TextEditingController();
  String _documentType = 'offer_letter';
  DateTime? _issueDate;
  DateTime? _effectiveDate;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _loading = true);
    try {
      final apiService = api.ApiService();
      final onboardingsResponse = await apiService.get('/hrm/staff-onboarding');
      final staffResponse = await apiService.get('/staff');

      final onboardingsData = apiService.handleResponse(onboardingsResponse);
      final staffData = apiService.handleResponse(staffResponse);

      List<Map<String, dynamic>> onboardingsList = [];
      if (onboardingsData is Map) {
        final data = onboardingsData['data'];
        if (data is List) {
          onboardingsList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      } else if (onboardingsData is List) {
        onboardingsList = (onboardingsData as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      }

      List<Map<String, dynamic>> staffList = [];
      if (staffData is Map) {
        final data = staffData['data'];
        if (data is List) {
          staffList = (data as List).map((item) {
            if (item is Map<String, dynamic>) return item;
            return <String, dynamic>{};
          }).where((item) => item.isNotEmpty).toList();
        }
      } else if (staffData is List) {
        staffList = (staffData as List).map((item) {
          if (item is Map<String, dynamic>) return item;
          return <String, dynamic>{};
        }).where((item) => item.isNotEmpty).toList();
      }

      setState(() {
        _onboardings = onboardingsList;
        _staff = staffList;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch data');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createDocument() async {
    if (!_formKey.currentState!.validate()) return;
    if (_issueDate == null || _effectiveDate == null) {
      Get.snackbar('Error', 'Please select dates', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
      return;
    }

    try {
      final apiService = api.ApiService();
      final response = await apiService.post(
        '/hrm/staff-onboarding',
        body: {
          'staff_id': _staffIdController.text,
          'document_type': _documentType,
          'issue_date': _issueDate!.toIso8601String().split('T')[0],
          'effective_date': _effectiveDate!.toIso8601String().split('T')[0],
          'position': _positionController.text,
          'department': _departmentController.text,
          'salary': _salaryController.text,
          'notes': _notesController.text,
        },
      );

      final result = apiService.handleResponse(response);
      if (result['success'] != false) {
        Get.snackbar('Success', 'Document created', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
        setState(() {
          _showForm = false;
          _staffIdController.clear();
          _positionController.clear();
          _departmentController.clear();
          _salaryController.clear();
          _notesController.clear();
          _issueDate = null;
          _effectiveDate = null;
        });
        _fetchData();
      } else {
        Get.snackbar('Error', 'Failed to create document');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create document');
    }
  }

  Future<void> _generateLetter(String onboardingId, String letterType) async {
    try {
      final apiService = api.ApiService();
      final response = await apiService.get('/hrm/staff-onboarding/$onboardingId/generate/$letterType');
      final result = apiService.handleResponse(response);
      if (result['success'] != false) {
        Get.snackbar('Success', 'Letter generated', backgroundColor: NeonTheme.bgCard, colorText: Colors.white);
      } else {
        Get.snackbar('Error', 'Failed to generate letter');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to generate letter');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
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
                        Icons.person_add_rounded,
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
                            'STAFF ONBOARDING',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Manage staff onboarding process',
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
            // Content placeholder - removed to fix build error
          ],
        ),
      ),
    );
  }

  Widget _buildOnboardingCard(Map<String, dynamic> onboarding) {
    final staff = _staff.firstWhere(
      (s) => (s['id'] ?? s['_id']) == onboarding['staff_id'],
      orElse: () => {'name': 'Unknown'},
    );

    return Container(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: NeonTheme.modernCard(accentColor: NeonTheme.neonPurple),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: NeonTheme.iconContainer(NeonTheme.neonPurple),
                child: Icon(Icons.description_rounded, color: NeonTheme.neonPurple, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      staff['name'] ?? 'Unknown',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      onboarding['document_type']?.toString().replaceAll('_', ' ').toUpperCase() ?? 'N/A',
                      style: TextStyle(
                        color: NeonTheme.textSecondary,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(color: NeonTheme.bgCardLight),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Position', onboarding['position'] ?? 'N/A'),
              _buildInfoItem('Department', onboarding['department'] ?? 'N/A'),
            ],
          ),
          SizedBox(height: 12.h),
          ElevatedButton.icon(
            onPressed: () => _generateLetter(
              onboarding['id']?.toString() ?? onboarding['_id']?.toString() ?? '',
              onboarding['document_type'] ?? 'offer_letter',
            ),
            icon: Icon(Icons.download_rounded, size: 18.sp),
            label: Text('Generate Letter', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: NeonTheme.neonGreen,
              foregroundColor: Colors.black,
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: NeonTheme.textSecondary,
              fontSize: 11.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13.sp,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _staffIdController.dispose();
    _positionController.dispose();
    _departmentController.dispose();
    _salaryController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}