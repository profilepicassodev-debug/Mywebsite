import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class BuddyReferralsPage extends StatefulWidget {
  const BuddyReferralsPage({super.key});

  @override
  State<BuddyReferralsPage> createState() => _BuddyReferralsPageState();
}

class _BuddyReferralsPageState extends State<BuddyReferralsPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _referrals = [];
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _referralNameController = TextEditingController();
  final _referralPhoneController = TextEditingController();
  final _preferredCallTimeController = TextEditingController();
  DateTime? _admissionDate;

  @override
  void initState() {
    super.initState();
    _fetchReferrals();
  }

  Future<void> _fetchReferrals() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/front-desk/buddy-referrals');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _referrals = List<Map<String, dynamic>>.from(
            data['data'] ?? data ?? [],
          );
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch referrals');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createReferral() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final response = await _apiService.post(
        '/front-desk/buddy-referrals',
        body: {
          'member_id': _memberIdController.text,
          'referral_name': _referralNameController.text,
          'referral_phone': _referralPhoneController.text,
          'preferred_call_time': _preferredCallTimeController.text,
          'admission_date': _admissionDate?.toIso8601String().split('T')[0],
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Referral created successfully');
        setState(() {
          _showForm = false;
          _memberIdController.clear();
          _referralNameController.clear();
          _referralPhoneController.clear();
          _preferredCallTimeController.clear();
          _admissionDate = null;
        });
        _fetchReferrals();
      } else {
        Get.snackbar('Error', 'Failed to create referral');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create referral');
    }
  }

  Future<void> _callReferral(String referralId) async {
    try {
      final response = await _apiService.post(
        '/front-desk/buddy-referrals/$referralId/call',
      );
      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Referral call recorded');
        _fetchReferrals();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to record call');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingCalls = _referrals.where((r) {
      final admissionDate = r['admission_date'] != null
          ? DateTime.tryParse(r['admission_date'].toString())
          : null;
      if (admissionDate == null) return false;
      final timeSinceAdmission = DateTime.now().difference(admissionDate);
      return timeSinceAdmission.inMinutes < 30 && r['call_made'] != true;
    }).length;

    final totalReferrals = _referrals.length;

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Buddy Referrals',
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
                  // Stats
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          title: 'Total Referrals',
                          value: '$totalReferrals',
                          icon: Icons.people,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: StatCard(
                          title: 'Pending Calls',
                          value: '$pendingCalls',
                          icon: Icons.phone_callback,
                          color: AppTheme.warning,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),

                  // Form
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
                              'Add Buddy Referral',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Member ID *',
                              controller: _memberIdController,
                              hintText: 'Enter member ID',
                              prefixIcon: Icons.person,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Referral Name *',
                              controller: _referralNameController,
                              hintText: 'Enter referral name',
                              prefixIcon: Icons.person_outline,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Referral Phone *',
                              controller: _referralPhoneController,
                              hintText: 'Enter phone number',
                              keyboardType: TextInputType.phone,
                              prefixIcon: Icons.phone,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Preferred Call Time',
                              controller: _preferredCallTimeController,
                              hintText: 'e.g., 10:00 AM',
                              prefixIcon: Icons.access_time,
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime.now().subtract(Duration(days: 365)),
                                  lastDate: DateTime.now(),
                                );
                                if (date != null) {
                                  setState(() => _admissionDate = date);
                                }
                              },
                              child: GlassTextField(
                                label: 'Admission Date',
                                controller: TextEditingController(
                                  text: _admissionDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_admissionDate!)
                                      : '',
                                ),
                                hintText: 'Select date',
                                prefixIcon: Icons.calendar_today,
                                enabled: false,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Create Referral',
                                    onPressed: _createReferral,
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

                  // Referrals List
                  Text(
                    'Referrals',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_referrals.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.people_outline, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No referrals',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._referrals.map((referral) => _buildReferralCard(referral)),
                ],
              ),
            ),
    );
  }

  Widget _buildReferralCard(Map<String, dynamic> referral) {
    final admissionDate = referral['admission_date'] != null
        ? DateTime.tryParse(referral['admission_date'].toString())
        : null;
    final timeSinceAdmission = admissionDate != null
        ? DateTime.now().difference(admissionDate)
        : null;
    final needsCall = timeSinceAdmission != null &&
        timeSinceAdmission.inMinutes < 30 &&
        referral['call_made'] != true;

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
                      AppTheme.success.withValues(alpha: 0.3),
                      AppTheme.success.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.person_add, color: AppTheme.success, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      referral['referral_name'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      referral['referral_phone'] ?? 'N/A',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.darkGray,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
              ),
              if (needsCall)
                GlassBadge(
                  label: 'Call Now',
                  variant: BadgeVariant.error,
                )
              else if (referral['call_made'] == true)
                GlassBadge(
                  label: 'Called',
                  variant: BadgeVariant.success,
                ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Member', referral['member_name'] ?? referral['member_id'] ?? 'N/A'),
              _buildInfoItem('Admission', admissionDate != null
                  ? DateFormat('dd MMM yyyy').format(admissionDate)
                  : 'N/A'),
            ],
          ),
          if (referral['preferred_call_time'] != null) ...[
            SizedBox(height: 8.h),
            Text(
              'Preferred Call Time: ${referral['preferred_call_time']}',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.darkGray,
                fontSize: 12.sp,
              ),
            ),
          ],
          SizedBox(height: 12.h),
          if (needsCall)
            GlassButton.primary(
              label: 'Call Referral',
              icon: Icons.phone,
              onPressed: () => _callReferral(referral['id']?.toString() ?? ''),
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
    _memberIdController.dispose();
    _referralNameController.dispose();
    _referralPhoneController.dispose();
    _preferredCallTimeController.dispose();
    super.dispose();
  }
}

