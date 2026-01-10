import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;

class IntegrationsSettingsPage extends StatefulWidget {
  const IntegrationsSettingsPage({super.key});

  @override
  State<IntegrationsSettingsPage> createState() => _IntegrationsSettingsPageState();
}

class _IntegrationsSettingsPageState extends State<IntegrationsSettingsPage> {
  Map<String, bool> _integrations = {
    'whatsapp': false,
    'sms': false,
    'email': true,
    'payment': false,
    'biometric': false,
    'analytics': false,
  };

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadIntegrations();
  }

  Future<void> _loadIntegrations() async {
    setState(() => _loading = true);
    try {
      final response = await api.settingsApi.get();
      final features = response['features'] ?? {};
      setState(() {
        _integrations['essl_integration'] = features['essl_integration'] ?? false;
        _integrations['inbody_integration'] = features['inbody_integration'] ?? false;
        _integrations['cafe_management'] = features['cafe_management'] ?? false;
        _integrations['nutrition_management'] = features['nutrition_management'] ?? false;
        _integrations['email'] = response['emailNotifications'] ?? response['notifications']?['email_enabled'] ?? true;
        _integrations['sms'] = response['smsNotifications'] ?? response['notifications']?['sms_enabled'] ?? false;
        _loading = false;
      });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load integrations: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  Future<void> _toggleIntegration(String key, bool value) async {
    setState(() => _integrations[key] = value);
    try {
      await api.settingsApi.update({
        'features': {
          if (key == 'biometric') 'essl_integration': value,
          if (key == 'analytics') 'inbody_integration': value,
        },
        if (key == 'email') 'emailNotifications': value,
        if (key == 'sms') 'smsNotifications': value,
      });
      Get.snackbar('Success', 'Integration updated');
    } catch (e) {
      setState(() => _integrations[key] = !value);
      Get.snackbar('Error', 'Failed to update: ${e.toString()}');
    }
  }

  Widget _buildIntegrationCard(String id, String name, String description, IconData icon, Color color) {
    final isEnabled = _integrations[id] ?? false;
    
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: (isEnabled ? color : NeonTheme.textTertiary).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: NeonTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isEnabled,
            onChanged: (value) => _toggleIntegration(id, value),
            activeColor: NeonTheme.neonGreen,
            activeTrackColor: NeonTheme.neonGreen.withOpacity(0.5),
            inactiveThumbColor: NeonTheme.textTertiary,
            inactiveTrackColor: NeonTheme.bgCardLight,
          ),
        ],
      ),
    );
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
            : RefreshIndicator(
                onRefresh: _loadIntegrations,
                color: NeonTheme.neonGreen,
                backgroundColor: NeonTheme.bgCard,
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
                                Icons.integration_instructions_rounded,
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
                                    'INTEGRATIONS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage external service integrations',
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
                    // Integrations List
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildIntegrationCard(
                              'email',
                              'Email Service',
                              'Send emails via SMTP',
                              Icons.email_rounded,
                              NeonTheme.neonBlue,
                            ),
                            SizedBox(height: 12.h),
                            _buildIntegrationCard(
                              'sms',
                              'SMS Gateway',
                              'Send SMS notifications',
                              Icons.message_rounded,
                              NeonTheme.neonBlue,
                            ),
                            SizedBox(height: 12.h),
                            _buildIntegrationCard(
                              'whatsapp',
                              'WhatsApp Business',
                              'Send messages via WhatsApp',
                              Icons.chat_rounded,
                              NeonTheme.neonGreen,
                            ),
                            SizedBox(height: 12.h),
                            _buildIntegrationCard(
                              'payment',
                              'Payment Gateway',
                              'Process online payments',
                              Icons.payment_rounded,
                              NeonTheme.neonYellow,
                            ),
                            SizedBox(height: 12.h),
                            _buildIntegrationCard(
                              'biometric',
                              'Biometric System (eSSL)',
                              'Thumb attendance integration',
                              Icons.fingerprint_rounded,
                              NeonTheme.neonOrange,
                            ),
                            SizedBox(height: 12.h),
                            _buildIntegrationCard(
                              'analytics',
                              'Analytics',
                              'InBody and analytics integration',
                              Icons.analytics_rounded,
                              NeonTheme.neonPurple,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

