import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/api_service.dart';
import 'dart:convert';

class GoogleFormIntegrationPage extends StatefulWidget {
  const GoogleFormIntegrationPage({super.key});

  @override
  State<GoogleFormIntegrationPage> createState() => _GoogleFormIntegrationPageState();
}

class _GoogleFormIntegrationPageState extends State<GoogleFormIntegrationPage> {
  final ApiService _apiService = ApiService();
  bool _loading = true;
  bool _showForm = false;
  Map<String, dynamic>? _config;
  
  final _formKey = GlobalKey<FormState>();
  final _formUrlController = TextEditingController();
  final _formIdController = TextEditingController();
  final _syncIntervalController = TextEditingController(text: '30');
  final _webhookUrlController = TextEditingController();
  bool _enabled = true;
  bool _autoSync = true;

  @override
  void initState() {
    super.initState();
    _fetchConfig();
  }

  Future<void> _fetchConfig() async {
    setState(() => _loading = true);
    try {
      final response = await _apiService.get('/front-desk/google-form-config');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _config = data['data'] ?? data;
          if (_config != null) {
            _formUrlController.text = _config!['form_url'] ?? '';
            _formIdController.text = _config!['form_id'] ?? '';
            _syncIntervalController.text = _config!['sync_interval']?.toString() ?? '30';
            _webhookUrlController.text = _config!['webhook_url'] ?? '';
            _enabled = _config!['enabled'] ?? true;
            _autoSync = _config!['auto_sync'] ?? true;
          }
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch configuration');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveConfig() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      // Extract form ID from URL if not provided
      String? formId = _formIdController.text.isEmpty ? null : _formIdController.text;
      if (formId == null && _formUrlController.text.isNotEmpty) {
        final regex = RegExp(r'/d/([a-zA-Z0-9-_]+)');
        final match = regex.firstMatch(_formUrlController.text);
        if (match != null) {
          formId = match.group(1);
        }
      }

      final response = await _apiService.post(
        '/front-desk/google-form-config',
        body: {
          'form_url': _formUrlController.text,
          'form_id': formId,
          'enabled': _enabled,
          'auto_sync': _autoSync,
          'sync_interval': int.tryParse(_syncIntervalController.text) ?? 30,
          'webhook_url': _webhookUrlController.text,
        },
      );

      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Configuration saved successfully');
        setState(() => _showForm = false);
        _fetchConfig();
      } else {
        Get.snackbar('Error', 'Failed to save configuration');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save configuration');
    }
  }

  Future<void> _testConnection() async {
    try {
      final response = await _apiService.get('/front-desk/google-form/test-connection');
      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Connection test successful!');
      } else {
        Get.snackbar('Error', 'Connection test failed');
      }
    } catch (e) {
      Get.snackbar('Error', 'Connection test failed');
    }
  }

  Future<void> _syncNow() async {
    try {
      final response = await _apiService.post('/front-desk/google-form/sync');
      if (response.statusCode == 200) {
        Get.snackbar('Success', 'Form data synced successfully');
        _fetchConfig();
      } else {
        Get.snackbar('Error', 'Failed to sync form data');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to sync form data');
    }
  }

  @override
  void dispose() {
    _formUrlController.dispose();
    _formIdController.dispose();
    _syncIntervalController.dispose();
    _webhookUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Google Form Integration',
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
                  // Header
                  Text(
                    'Integrate Google Forms for enquiry submissions',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.darkGray,
                      fontSize: 14.sp,
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Action Buttons
                  Row(
                    children: [
                      if (_config != null && _config!['enabled'] == true) ...[
                        GlassButton.secondary(
                          label: 'Test Connection',
                          icon: Icons.check_circle,
                          onPressed: _testConnection,
                        ),
                        SizedBox(width: 12.w),
                        GlassButton.primary(
                          label: 'Sync Now',
                          icon: Icons.link,
                          onPressed: _syncNow,
                        ),
                        SizedBox(width: 12.w),
                      ],
                      GlassButton.primary(
                        label: _config != null ? 'Update Config' : 'Setup Integration',
                        icon: Icons.settings,
                        onPressed: () => setState(() => _showForm = !_showForm),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),

                  // Configuration Form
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
                              _config != null ? 'Update' : 'Setup Google Form Integration',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            GlassTextField(
                              label: 'Google Form URL *',
                              controller: _formUrlController,
                              hintText: 'https://docs.google.com/forms/d/...',
                              keyboardType: TextInputType.url,
                              prefixIcon: Icons.link,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Form ID',
                              controller: _formIdController,
                              hintText: 'Auto-extracted from URL',
                              prefixIcon: Icons.tag,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Sync Interval (minutes)',
                              controller: _syncIntervalController,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.timer,
                            ),
                            SizedBox(height: 16.h),
                            GlassTextField(
                              label: 'Webhook URL',
                              controller: _webhookUrlController,
                              hintText: 'Optional webhook URL',
                              keyboardType: TextInputType.url,
                              prefixIcon: Icons.webhook,
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Checkbox(
                                  value: _enabled,
                                  onChanged: (val) => setState(() => _enabled = val ?? true),
                                  activeColor: AppTheme.primaryBlue,
                                ),
                                Text(
                                  'Enable Google Form Integration',
                                  style: AppTheme.bodyMedium.copyWith(
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Checkbox(
                                  value: _autoSync,
                                  onChanged: (val) => setState(() => _autoSync = val ?? true),
                                  activeColor: AppTheme.primaryBlue,
                                ),
                                Text(
                                  'Auto-sync form submissions',
                                  style: AppTheme.bodyMedium.copyWith(
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 20.h),
                            Row(
                              children: [
                                Expanded(
                                  child: GlassButton.primary(
                                    label: 'Save Configuration',
                                    onPressed: _saveConfig,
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

                  // Current Configuration Status
                  if (_config != null)
                    GlassCard.strong(
                      padding: EdgeInsets.all(20.w),
                      margin: EdgeInsets.only(bottom: 16.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Integration Status',
                            style: AppTheme.titleLarge.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 18.sp,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          _buildStatusItem('Status', _config!['enabled'] == true ? 'Enabled' : 'Disabled',
                              _config!['enabled'] == true),
                          if (_config!['form_url'] != null)
                            _buildStatusItem('Form URL', _config!['form_url'], null, isLink: true),
                          if (_config!['form_id'] != null)
                            _buildStatusItem('Form ID', _config!['form_id'], null),
                          _buildStatusItem('Auto-sync', _config!['auto_sync'] == true ? 'Enabled' : 'Disabled',
                              _config!['auto_sync'] == true),
                          if (_config!['auto_sync'] == true && _config!['sync_interval'] != null)
                            _buildStatusItem('Sync Interval', 'Every ${_config!['sync_interval']} minutes', null),
                          if (_config!['last_sync'] != null)
                            _buildStatusItem('Last Sync', _formatDate(_config!['last_sync']), null),
                          if (_config!['total_synced'] != null)
                            _buildStatusItem('Total Synced', '${_config!['total_synced']} submissions', null),
                        ],
                      ),
                    ),

                  // Instructions
                  GlassCard.strong(
                    padding: EdgeInsets.all(20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.description, color: AppTheme.primaryBlue, size: 24.sp),
                            SizedBox(width: 8.w),
                            Text(
                              'Setup Instructions',
                              style: AppTheme.titleLarge.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 18.sp,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.h),
                        _buildInstruction('1. Create a Google Form',
                            'Create a Google Form with fields for: Name, Phone, Email, Enquiry Type, Preferred Time, etc.'),
                        SizedBox(height: 12.h),
                        _buildInstruction('2. Get Form URL',
                            'Copy the Google Form URL from the "Send" button or form settings.'),
                        SizedBox(height: 12.h),
                        _buildInstruction('3. Configure API Access',
                            'Ensure your backend has Google Forms API access configured with proper credentials.'),
                        SizedBox(height: 12.h),
                        _buildInstruction('4. Enable Integration',
                            'Paste the form URL above and enable the integration. The system will automatically sync new submissions.'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatusItem(String label, String value, bool? isEnabled, {bool isLink = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: 14.sp,
            ),
          ),
          if (isEnabled != null)
            GlassBadge(
              label: value,
              variant: isEnabled ? BadgeVariant.success : BadgeVariant.defaultBadge,
            )
          else if (isLink)
            GestureDetector(
              onTap: () {
                // Open URL
              },
              child: Text(
                'Open Form',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.primaryBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 14.sp,
                ),
              ),
            )
          else
            Text(
              value,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.darkGray,
                fontSize: 14.sp,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInstruction(String title, String description) {
    return GlassCard.subtle(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.titleSmall.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            description,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.darkGray,
              fontSize: 12.sp,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date is String) {
      try {
        final dt = DateTime.parse(date);
        return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute}';
      } catch (e) {
        return date;
      }
    }
    return date.toString();
  }
}

