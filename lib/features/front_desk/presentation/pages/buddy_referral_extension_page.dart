import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

class BuddyReferralExtensionPage extends StatefulWidget {
  const BuddyReferralExtensionPage({super.key});

  @override
  State<BuddyReferralExtensionPage> createState() => _BuddyReferralExtensionPageState();
}

class _BuddyReferralExtensionPageState extends State<BuddyReferralExtensionPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _referrals = [];
  final _formKey = GlobalKey<FormState>();
  final _referralIdController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime? _extensionDate;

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
        final allReferrals = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        // Filter eligible referrals (completed and not yet extended)
        setState(() {
          _referrals = allReferrals.where((ref) =>
            ref['status'] == 'completed' && ref['extension_granted'] != true
          ).toList();
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch referrals');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _grantExtension() async {
    if (!_formKey.currentState!.validate()) return;
    if (_extensionDate == null) {
      Get.snackbar('Error', 'Please select extension date');
      return;
    }

    try {
      final response = await _apiService.post(
        '/front-desk/buddy-referrals/${_referralIdController.text}/extension',
        body: {
          'extension_date': _extensionDate!.toIso8601String().split('T')[0],
          'notes': _notesController.text,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Extension granted successfully');
        setState(() {
          _showForm = false;
          _referralIdController.clear();
          _notesController.clear();
          _extensionDate = null;
        });
        _fetchReferrals();
      } else {
        Get.snackbar('Error', 'Failed to grant extension');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to grant extension');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Buddy Referral Extension',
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
                  StatCard(
                    title: 'Eligible Referrals',
                    value: '${_referrals.length}',
                    icon: Icons.extension,
                    color: AppTheme.warning,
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
                              'Grant Extension',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            DropdownButtonFormField<String>(
                              value: _referralIdController.text.isNotEmpty ? _referralIdController.text : null,
                              decoration: InputDecoration(
                                labelText: 'Referral *',
                                prefixIcon: Icon(Icons.person_add),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              items: _referrals.map((ref) => DropdownMenuItem(
                                value: ref['id']?.toString() ?? ref['_id']?.toString(),
                                child: Text('${ref['referral_name'] ?? 'Unknown'} - ${ref['member_name'] ?? 'N/A'}'),
                              )).toList(),
                              onChanged: (value) => setState(() => _referralIdController.text = value ?? ''),
                            ),
                            SizedBox(height: 16.h),
                            GestureDetector(
                              onTap: () async {
                                final date = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now().add(Duration(days: 30)),
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(Duration(days: 365)),
                                );
                                if (date != null) {
                                  setState(() => _extensionDate = date);
                                }
                              },
                              child: GlassTextField(
                                label: 'Extension Date *',
                                controller: TextEditingController(
                                  text: _extensionDate != null
                                      ? DateFormat('yyyy-MM-dd').format(_extensionDate!)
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
                                    label: 'Grant Extension',
                                    onPressed: _grantExtension,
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
                    'Eligible Referrals',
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
                          Icon(Icons.extension, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No eligible referrals',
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
                      AppTheme.warning.withValues(alpha: 0.3),
                      AppTheme.warning.withValues(alpha: 0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.extension, color: AppTheme.warning, size: 24.sp),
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
                      'Member: ${referral['member_name'] ?? 'N/A'}',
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
              _buildInfoItem('Phone', referral['referral_phone'] ?? 'N/A'),
              _buildInfoItem('Status', referral['status'] ?? 'N/A'),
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
    _referralIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

