import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class StaffOnboardingPage extends StatefulWidget {
  const StaffOnboardingPage({super.key});

  @override
  State<StaffOnboardingPage> createState() => _StaffOnboardingPageState();
}

class _StaffOnboardingPageState extends State<StaffOnboardingPage> {
  final ApiService _apiService = ApiService();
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
      final onboardingsResponse = await _apiService.get('/hrm/staff-onboarding');
      final staffResponse = await _apiService.get('/staff');

      if (onboardingsResponse.statusCode == 200) {
        final data = json.decode(onboardingsResponse.body);
        setState(() {
          _onboardings = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
      if (staffResponse.statusCode == 200) {
        final data = json.decode(staffResponse.body);
        setState(() {
          _staff = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch data');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createDocument() async {
    if (!_formKey.currentState!.validate()) return;
    if (_issueDate == null || _effectiveDate == null) {
      Get.snackbar('Error', 'Please select dates');
      return;
    }

    try {
      final response = await _apiService.post(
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

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Document created');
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
      final response = await _apiService.get('/hrm/staff-onboarding/$onboardingId/generate/$letterType');
      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Letter generated');
      } else {
        Get.snackbar('Error', 'Failed to generate letter');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to generate letter');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Staff Onboarding',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.pureBlack),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: AppTheme.primaryBlue),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
      ),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_showForm)
                    GlassCard.strong(
                      padding: EdgeInsets.all(20.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Create Document',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            DropdownButtonFormField<String>(
                              value: _staffIdController.text.isNotEmpty ? _staffIdController.text : null,
                              decoration: InputDecoration(
                                labelText: 'Staff *',
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: _staff.map((s) => DropdownMenuItem(
                                value: s['id']?.toString() ?? s['_id']?.toString(),
                                child: Text(s['name'] ?? 'Unknown'),
                              )).toList(),
                              onChanged: (value) => setState(() => _staffIdController.text = value ?? ''),
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _documentType,
                              decoration: InputDecoration(
                                labelText: 'Document Type',
                                prefixIcon: Icon(Icons.description),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'offer_letter', child: Text('Offer Letter')),
                                DropdownMenuItem(value: 'appointment_letter', child: Text('Appointment Letter')),
                                DropdownMenuItem(value: 'promotion_letter', child: Text('Promotion Letter')),
                              ],
                              onChanged: (value) => setState(() => _documentType = value ?? 'offer_letter'),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Position *',
                              controller: _positionController,
                              hintText: 'Enter position',
                              prefixIcon: Icons.work,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Department *',
                              controller: _departmentController,
                              hintText: 'Enter department',
                              prefixIcon: Icons.business,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Salary',
                              controller: _salaryController,
                              hintText: 'Enter salary',
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.currency_rupee,
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime.now().subtract(Duration(days: 365)),
                                  lastDate: DateTime.now().add(Duration(days: 365)),
                                );
                                if (date != null) {
                                  setState(() => _issueDate = date);
                                }
                              },
                              child: GlassTextField(
                                label: 'Issue Date *',
                                controller: TextEditingController(
                                  text: _issueDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_issueDate!)
                                      : '',
                                ),
                                hintText: 'Select date',
                                prefixIcon: Icons.calendar_today,
                                enabled: false,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime.now().subtract(Duration(days: 365)),
                                  lastDate: DateTime.now().add(Duration(days: 365)),
                                );
                                if (date != null) {
                                  setState(() => _effectiveDate = date);
                                }
                              },
                              child: GlassTextField(
                                label: 'Effective Date *',
                                controller: TextEditingController(
                                  text: _effectiveDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_effectiveDate!)
                                      : '',
                                ),
                                hintText: 'Select date',
                                prefixIcon: Icons.calendar_today,
                                enabled: false,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Notes',
                              controller: _notesController,
                              hintText: 'Additional notes',
                              prefixIcon: Icons.note,
                              maxLines: 3,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Create',
                                    onPressed: _createDocument,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: GlassButton.secondary(
                                    label: 'Cancel',
                                    onPressed: () => setState(() => _showForm = false),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  Text(
                    'Onboarding Documents',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_onboardings.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.person_add_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No documents',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._onboardings.map((onboarding) => _buildOnboardingCard(onboarding)),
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

    return GlassCard.strong(
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryBlue.withValues(alpha: 0.3),
                      AppTheme.primaryBlue.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.description, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      staff['name'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      onboarding['document_type'] ?? 'N/A',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Position', onboarding['position'] ?? 'N/A'),
              _buildInfoItem('Department', onboarding['department'] ?? 'N/A'),
            ],
          ),
          SizedBox(height: 12.h),
          GlassButton.secondary(
            label: 'Generate Letter',
            icon: Icons.download,
            onPressed: () => _generateLetter(
              onboarding['id']?.toString() ?? onboarding['_id']?.toString() ?? '',
              onboarding['document_type'] ?? 'offer_letter',
            ),
            fullWidth: true,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.labelSmall.copyWith(
            color: AppTheme.mediumGray,
            fontSize: 11.sp,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 13.sp,
          ),
        ),
      ],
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

