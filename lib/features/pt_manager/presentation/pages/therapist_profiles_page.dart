import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';

class TherapistProfilesPage extends StatefulWidget {
  const TherapistProfilesPage({super.key});

  @override
  State<TherapistProfilesPage> createState() => _TherapistProfilesPageState();
}

class _TherapistProfilesPageState extends State<TherapistProfilesPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _therapists = [];
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _specializationController = TextEditingController();
  final _experienceController = TextEditingController();
  String _morningStart = '07:00';
  String _morningEnd = '12:00';
  String _eveningStart = '17:00';
  String _eveningEnd = '21:00';

  @override
  void initState() {
    super.initState();
    _fetchTherapists();
  }

  Future<void> _fetchTherapists() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/pt-manager/massage/therapists');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _therapists = List<Map<String, dynamic>>.from(data['data'] ?? data ?? []);
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch therapists');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createTherapist() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final response = await _apiService.post(
        '/pt-manager/massage/therapists',
        body: {
          'name': _nameController.text,
          'phone': _phoneController.text,
          'email': _emailController.text,
          'specialization': _specializationController.text,
          'experience': _experienceController.text,
          'shift_timings': {
            'morning': {'start': _morningStart, 'end': _morningEnd},
            'evening': {'start': _eveningStart, 'end': _eveningEnd},
          },
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Therapist added successfully');
        setState(() {
          _showForm = false;
          _nameController.clear();
          _phoneController.clear();
          _emailController.clear();
          _specializationController.clear();
          _experienceController.clear();
        });
        _fetchTherapists();
      } else {
        Get.snackbar('Error', 'Failed to add therapist');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to add therapist');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Therapist Profiles',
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
                              'Add Therapist',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Name *',
                              controller: _nameController,
                              hintText: 'Enter therapist name',
                              prefixIcon: Icons.person,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Phone *',
                              controller: _phoneController,
                              hintText: 'Enter phone number',
                              keyboardType: TextInputType.phone,
                              prefixIcon: Icons.phone,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Email',
                              controller: _emailController,
                              hintText: 'Enter email',
                              keyboardType: TextInputType.emailAddress,
                              prefixIcon: Icons.email,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Specialization',
                              controller: _specializationController,
                              hintText: 'Enter specialization',
                              prefixIcon: Icons.medical_services,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Experience',
                              controller: _experienceController,
                              hintText: 'Enter years of experience',
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.work,
                            ),
                            SizedBox(height: 20.h),
                            Text(
                              'Shift Timings',
                              style: AppTheme.titleSmall.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.sp,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Morning Start', style: AppTheme.labelSmall),
                                      GlassTextField(
                                        controller: TextEditingController(text: _morningStart),
                                        hintText: 'HH:mm',
                                        onChanged: (v) => setState(() => _morningStart = v),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Morning End', style: AppTheme.labelSmall),
                                      GlassTextField(
                                        controller: TextEditingController(text: _morningEnd),
                                        hintText: 'HH:mm',
                                        onChanged: (v) => setState(() => _morningEnd = v),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12.h),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Evening Start', style: AppTheme.labelSmall),
                                      GlassTextField(
                                        controller: TextEditingController(text: _eveningStart),
                                        hintText: 'HH:mm',
                                        onChanged: (v) => setState(() => _eveningStart = v),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Evening End', style: AppTheme.labelSmall),
                                      GlassTextField(
                                        controller: TextEditingController(text: _eveningEnd),
                                        hintText: 'HH:mm',
                                        onChanged: (v) => setState(() => _eveningEnd = v),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Add Therapist',
                                    onPressed: _createTherapist,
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
                    'Therapists',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (_therapists.isEmpty)
                    GlassCard.strong(
                      padding: EdgeInsets.all(40.w),
                      child: Column(
                        children: [
                          Icon(Icons.person_outline, size: 64.sp, color: AppTheme.mediumGray),
                          SizedBox(height: 16.h),
                          Text(
                            'No therapists',
                            style: AppTheme.titleMedium.copyWith(
                              color: AppTheme.darkGray,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._therapists.map((therapist) => _buildTherapistCard(therapist)),
                ],
              ),
            ),
    );
  }

  Widget _buildTherapistCard(Map<String, dynamic> therapist) {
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
                child: Icon(Icons.spa, color: AppTheme.primaryBlue, size: 24.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      therapist['name'] ?? 'Unknown',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      therapist['specialization'] ?? 'N/A',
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
          _buildInfoRow('Phone', therapist['phone'] ?? 'N/A', Icons.phone),
          SizedBox(height: 8.h),
          _buildInfoRow('Email', therapist['email'] ?? 'N/A', Icons.email),
          if (therapist['shift_timings'] != null) ...[
            SizedBox(height: 8.h),
            _buildInfoRow('Morning', '${therapist['shift_timings']['morning']?['start'] ?? 'N/A'} - ${therapist['shift_timings']['morning']?['end'] ?? 'N/A'}', Icons.wb_sunny),
            SizedBox(height: 8.h),
            _buildInfoRow('Evening', '${therapist['shift_timings']['evening']?['start'] ?? 'N/A'} - ${therapist['shift_timings']['evening']?['end'] ?? 'N/A'}', Icons.nightlight),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryBlue, size: 16.sp),
        SizedBox(width: 8.w),
        Text(
          '$label: ',
          style: AppTheme.bodySmall.copyWith(
            color: AppTheme.mediumGray,
            fontSize: 12.sp,
          ),
        ),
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
    _specializationController.dispose();
    _experienceController.dispose();
    super.dispose();
  }
}

