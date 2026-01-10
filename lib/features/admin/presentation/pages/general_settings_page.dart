import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';

class GeneralSettingsPage extends StatefulWidget {
  const GeneralSettingsPage({super.key});

  @override
  State<GeneralSettingsPage> createState() => _GeneralSettingsPageState();
}

class _GeneralSettingsPageState extends State<GeneralSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  bool _saving = false;

  final _gymNameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _taxRateController = TextEditingController();
  
  String _timezone = 'Asia/Kolkata';
  String _currency = 'INR';
  String _workingHoursStart = '06:00';
  String _workingHoursEnd = '22:00';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _gymNameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _taxRateController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    setState(() => _loading = true);
    try {
      final response = await api.settingsApi.get();
      setState(() {
        _gymNameController.text = response['gym_name'] ?? response['gymName'] ?? '';
        _addressController.text = response['address'] ?? '';
        _phoneController.text = response['phone'] ?? '';
        _emailController.text = response['email'] ?? '';
        _taxRateController.text = response['tax_rate'] ?? response['taxRate'] ?? '';
        _timezone = response['timezone'] ?? 'Asia/Kolkata';
        _currency = response['currency'] ?? 'INR';
        _workingHoursStart = response['working_hours_start'] ?? response['workingHoursStart'] ?? '06:00';
        _workingHoursEnd = response['working_hours_end'] ?? response['workingHoursEnd'] ?? '22:00';
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load settings: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      await api.settingsApi.update({
        'gym_name': _gymNameController.text.trim(),
        'address': _addressController.text.trim(),
        'phone': _phoneController.text.trim(),
        'email': _emailController.text.trim(),
        'tax_rate': _taxRateController.text.trim(),
        'timezone': _timezone,
        'currency': _currency,
        'working_hours_start': _workingHoursStart,
        'working_hours_end': _workingHoursEnd,
      });
      Get.snackbar('Success', 'Settings saved successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to save settings: ${e.toString()}');
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: _loading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                  strokeWidth: 3,
                ),
              )
            : CustomScrollView(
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
                              Icons.settings_rounded,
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
                                  'GENERAL SETTINGS',
                                  style: NeonTheme.headlineSmall.copyWith(
                                    fontSize: 20.sp,
                                    fontWeight: FontWeight.w900,
                                    height: 1.2,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  'Configure gym settings',
                                  style: NeonTheme.bodySmall.copyWith(
                                    fontSize: 12.sp,
                                    color: NeonTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_saving)
                            Padding(
                              padding: EdgeInsets.all(8.w),
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                                strokeWidth: 2,
                              ),
                            )
                          else
                            IconButton(
                              icon: Icon(Icons.save_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                              onPressed: _saveSettings,
                            ),
                        ],
                      ),
                    ),
                  ),
                  // Form
                  SliverToBoxAdapter(
                    child: Container(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Basic Information Section
                            PremiumCard(
                              padding: EdgeInsets.all(20.w),
                              borderRadius: 20.0,
                              accentColor: NeonTheme.neonGreen,
                              enableGlow: true,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'BASIC INFORMATION',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w800,
                                      color: NeonTheme.textSecondary,
                                      letterSpacing: 2.0,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  _buildFormField(
                                    controller: _gymNameController,
                                    hint: 'Gym Name',
                                    icon: Icons.business_rounded,
                                  ),
                                  SizedBox(height: 16.h),
                                  _buildFormField(
                                    controller: _addressController,
                                    hint: 'Address',
                                    icon: Icons.location_on_rounded,
                                    maxLines: 3,
                                  ),
                                  SizedBox(height: 16.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildFormField(
                                          controller: _phoneController,
                                          hint: 'Phone',
                                          icon: Icons.phone_rounded,
                                          keyboardType: TextInputType.phone,
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: _buildFormField(
                                          controller: _emailController,
                                          hint: 'Email',
                                          icon: Icons.email_rounded,
                                          keyboardType: TextInputType.emailAddress,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 20.h),
                            // Business Settings Section
                            PremiumCard(
                              padding: EdgeInsets.all(20.w),
                              borderRadius: 20.0,
                              accentColor: NeonTheme.neonGreen,
                              enableGlow: true,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'BUSINESS SETTINGS',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w800,
                                      color: NeonTheme.textSecondary,
                                      letterSpacing: 2.0,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  _buildDropdown(
                                    value: _currency,
                                    hint: 'Currency',
                                    items: ['INR', 'USD', 'EUR', 'GBP'],
                                    onChanged: (value) => setState(() => _currency = value ?? 'INR'),
                                  ),
                                  SizedBox(height: 16.h),
                                  _buildDropdown(
                                    value: _timezone,
                                    hint: 'Timezone',
                                    items: ['Asia/Kolkata', 'UTC', 'America/New_York', 'Europe/London'],
                                    onChanged: (value) => setState(() => _timezone = value ?? 'Asia/Kolkata'),
                                  ),
                                  SizedBox(height: 16.h),
                                  _buildFormField(
                                    controller: _taxRateController,
                                    hint: 'Tax Rate (%)',
                                    icon: Icons.percent_rounded,
                                    keyboardType: TextInputType.number,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 20.h),
                            // Working Hours Section
                            PremiumCard(
                              padding: EdgeInsets.all(20.w),
                              borderRadius: 20.0,
                              accentColor: NeonTheme.neonGreen,
                              enableGlow: true,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'WORKING HOURS',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w800,
                                      color: NeonTheme.textSecondary,
                                      letterSpacing: 2.0,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildTimePicker(
                                          label: 'Start Time',
                                          value: _workingHoursStart,
                                          onTap: () async {
                                            final TimeOfDay? picked = await showTimePicker(
                                              context: context,
                                              initialTime: TimeOfDay(
                                                hour: int.parse(_workingHoursStart.split(':')[0]),
                                                minute: int.parse(_workingHoursStart.split(':')[1]),
                                              ),
                                              builder: (context, child) {
                                                return Theme(
                                                  data: ThemeData.dark(),
                                                  child: child!,
                                                );
                                              },
                                            );
                                            if (picked != null) {
                                              setState(() {
                                                _workingHoursStart = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                                              });
                                            }
                                          },
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: _buildTimePicker(
                                          label: 'End Time',
                                          value: _workingHoursEnd,
                                          onTap: () async {
                                            final TimeOfDay? picked = await showTimePicker(
                                              context: context,
                                              initialTime: TimeOfDay(
                                                hour: int.parse(_workingHoursEnd.split(':')[0]),
                                                minute: int.parse(_workingHoursEnd.split(':')[1]),
                                              ),
                                              builder: (context, child) {
                                                return Theme(
                                                  data: ThemeData.dark(),
                                                  child: child!,
                                                );
                                              },
                                            );
                                            if (picked != null) {
                                              setState(() {
                                                _workingHoursEnd = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                                              });
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 20.h),
                            // Save Button
                            ElevatedButton(
                              onPressed: _saveSettings,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: NeonTheme.neonGreen,
                                foregroundColor: Colors.black,
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100.r)),
                              ),
                              child: Text(
                                'SAVE SETTINGS',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ],
                ),
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
          prefixIcon: Icon(icon, color: Colors.black, size: 22.sp),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required String hint,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.black54, fontSize: 15.sp),
          border: InputBorder.none,
        ),
        dropdownColor: Colors.white,
        style: TextStyle(color: Colors.black, fontSize: 15.sp, fontWeight: FontWeight.w500),
        items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildTimePicker({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            Icon(Icons.access_time_rounded, color: Colors.black, size: 22.sp),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black54,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

