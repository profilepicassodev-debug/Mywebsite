import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class PhoneEnquiryProcessPage extends StatefulWidget {
  const PhoneEnquiryProcessPage({super.key});

  @override
  State<PhoneEnquiryProcessPage> createState() => _PhoneEnquiryProcessPageState();
}

class _PhoneEnquiryProcessPageState extends State<PhoneEnquiryProcessPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _enquiries = [];
  String _filter = 'all'; // all, morning, evening, transferred
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _notesController = TextEditingController();
  String _enquiryType = 'phone';
  String _shift = 'morning'; // morning, evening
  DateTime? _enquiryDate;
  TimeOfDay? _preferredCallTime;

  @override
  void initState() {
    super.initState();
    _fetchEnquiries();
  }

  Future<void> _fetchEnquiries() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/front-desk/phone-enquiries', queryParams: {
        'filter': _filter,
      });
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _enquiries = List<Map<String, dynamic>>.from(
            data['data'] ?? data ?? [],
          );
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch enquiries');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createEnquiry() async {
    if (!_formKey.currentState!.validate()) return;
    if (_enquiryDate == null) {
      Get.snackbar('Error', 'Please select enquiry date');
      return;
    }

    try {
      final response = await _apiService.post(
        '/front-desk/phone-enquiries',
        body: {
          'name': _nameController.text,
          'phone': _phoneController.text,
          'email': _emailController.text,
          'enquiry_type': _enquiryType,
          'shift': _shift,
          'enquiry_date': _enquiryDate!.toIso8601String().split('T')[0],
          'preferred_call_time': _preferredCallTime != null
              ? '${_preferredCallTime!.hour.toString().padLeft(2, '0')}:${_preferredCallTime!.minute.toString().padLeft(2, '0')}'
              : null,
          'notes': _notesController.text,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Enquiry created');
        setState(() {
          _showForm = false;
          _nameController.clear();
          _phoneController.clear();
          _emailController.clear();
          _notesController.clear();
          _enquiryDate = null;
          _preferredCallTime = null;
        });
        _fetchEnquiries();
      } else {
        Get.snackbar('Error', 'Failed to create enquiry');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create enquiry');
    }
  }

  Future<void> _transferEnquiry(String enquiryId, String toShift) async {
    try {
      final response = await _apiService.post(
        '/front-desk/phone-enquiries/$enquiryId/transfer',
        body: {'to_shift': toShift},
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Enquiry transferred');
        _fetchEnquiries();
      } else {
        Get.snackbar('Error', 'Failed to transfer enquiry');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to transfer enquiry');
    }
  }

  @override
  Widget build(BuildContext context) {
    final morningEnquiries = _enquiries.where((e) => e['shift'] == 'morning').length;
    final eveningEnquiries = _enquiries.where((e) => e['shift'] == 'evening').length;
    final transferredEnquiries = _enquiries.where((e) => e['transferred'] == true).length;

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Phone Enquiry Process',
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
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Morning',
                          value: '$morningEnquiries',
                          icon: Icons.wb_sunny,
                          color: AppTheme.warning,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: StatCard(
                          title: 'Evening',
                          value: '$eveningEnquiries',
                          icon: Icons.nightlight,
                          color: AppTheme.info,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: StatCard(
                          title: 'Transferred',
                          value: '$transferredEnquiries',
                          icon: Icons.swap_horiz,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterTab('all', 'All'),
                        SizedBox(width: 8.w),
                        _buildFilterTab('morning', 'Morning'),
                        SizedBox(width: 8.w),
                        _buildFilterTab('evening', 'Evening'),
                        SizedBox(width: 8.w),
                        _buildFilterTab('transferred', 'Transferred'),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h),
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
                              'New Phone Enquiry',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Name *',
                              controller: _nameController,
                              hintText: 'Enter name',
                              prefixIcon: Icons.person,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Phone *',
                              controller: _phoneController,
                              hintText: 'Enter phone number',
                              prefixIcon: Icons.phone,
                              keyboardType: TextInputType.phone,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Email',
                              controller: _emailController,
                              hintText: 'Enter email',
                              prefixIcon: Icons.email,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            SizedBox(height: 16.h),
                            DropdownButtonFormField<String>(
                              value: _shift,
                              decoration: InputDecoration(
                                labelText: 'Shift',
                                prefixIcon: Icon(Icons.access_time),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: 'morning', child: Text('Morning Shift')),
                                DropdownMenuItem(value: 'evening', child: Text('Evening Shift')),
                              ],
                              onChanged: (value) => setState(() => _shift = value ?? 'morning'),
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: _enquiryDate ?? DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setState(() => _enquiryDate = date);
                                }
                              },
                              child: GlassTextField(
                                label: 'Enquiry Date *',
                                controller: TextEditingController(
                                  text: _enquiryDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_enquiryDate!)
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
                                final time = await showTimePicker(
                                  context: context,
                                  initialTime: _preferredCallTime ?? TimeOfDay.now(),
                                );
                                if (time != null) {
                                  setState(() => _preferredCallTime = time);
                                }
                              },
                              child: GlassTextField(
                                label: 'Preferred Call Time',
                                controller: TextEditingController(
                                  text: _preferredCallTime != null
                                      ? _preferredCallTime!.format(context)
                                      : '',
                                ),
                                hintText: 'Select time',
                                prefixIcon: Icons.schedule,
                                enabled: false,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Notes',
                              controller: _notesController,
                              hintText: 'Enter notes',
                              prefixIcon: Icons.note,
                              maxLines: 3,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Create',
                                    onPressed: _createEnquiry,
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
                    'Phone Enquiries',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_enquiries.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.phone_outlined, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No enquiries',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._enquiries.map((enquiry) => _buildEnquiryCard(enquiry)),
                ],
              ),
            ),
    );
  }

  Widget _buildFilterTab(String filter, String label) {
    final isSelected = _filter == filter;
    return GestureDetector(
      onTap: () {
        setState(() {
          _filter = filter;
          _fetchEnquiries();
        });
      },
      child: GlassCard(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Text(
          label,
          style: AppTheme.labelLarge.copyWith(
            color: isSelected ? AppTheme.primaryBlue : AppTheme.darkGray,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 14.sp,
          ),
        ),
      ),
    );
  }

  Widget _buildEnquiryCard(Map<String, dynamic> enquiry) {
    final enquiryDate = enquiry['enquiry_date'] != null
        ? DateTime.tryParse(enquiry['enquiry_date'].toString())
        : null;
    final shift = enquiry['shift'] ?? 'morning';
    final isTransferred = enquiry['transferred'] == true;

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
                child: Icon(Icons.phone, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      enquiry['name'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      enquiry['phone'] ?? 'N/A',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  GlassBadge(
                    label: shift.toUpperCase(),
                    variant: shift == 'morning' ? BadgeVariant.warning : BadgeVariant.info,
                  ),
                  if (isTransferred) ...[
                    SizedBox(height: 4.h),
                    GlassBadge(
                      label: 'TRANSFERRED',
                      variant: BadgeVariant.error,
                    ),
                  ],
                ],
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Date', enquiryDate != null
                  ? DateFormat('dd MMM yyyy').format(enquiryDate)
                  : 'N/A'),
              if (enquiry['preferred_call_time'] != null)
                _buildInfoItem('Preferred Time', enquiry['preferred_call_time']),
            ],
          ),
          if (enquiry['notes'] != null && enquiry['notes'].toString().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Text(
              'Notes: ${enquiry['notes']}',
              style: AppTheme.bodyMedium.copyWith(
                fontSize: 14.sp,
              ),
            ),
          ],
          SizedBox(height: 12.h),
          if (!isTransferred)
            Row(
              children: [
                Expanded(
                  child: GlassButton.secondary(
                    label: 'Transfer to ${shift == 'morning' ? 'Evening' : 'Morning'}',
                    icon: Icons.swap_horiz,
                    onPressed: () => _transferEnquiry(
                      enquiry['id']?.toString() ?? enquiry['_id']?.toString() ?? '',
                      shift == 'morning' ? 'evening' : 'morning',
                    ),
                    fullWidth: true,
                  ),
                ),
              ],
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
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

