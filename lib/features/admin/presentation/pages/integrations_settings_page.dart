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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: Text(
          'INTEGRATIONS',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontSize: 18.sp,
            letterSpacing: 2.0,
          ),
        ),
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        centerTitle: true,
      ),
      body: _loading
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
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'THIRD-PARTY INTEGRATIONS',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w800,
                        color: NeonTheme.textSecondary,
                        letterSpacing: 2.0,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Manage external service integrations',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: NeonTheme.textTertiary,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    _buildIntegrationCard(
                      'email',
                      'Email Service',
                      'Send emails via SMTP',
                      Icons.email_rounded,
                      NeonTheme.neonBlue,
                    ),
                    _buildIntegrationCard(
                      'sms',
                      'SMS Gateway',
                      'Send SMS notifications',
                      Icons.message_rounded,
                      NeonTheme.neonBlue,
                    ),
                    _buildIntegrationCard(
                      'whatsapp',
                      'WhatsApp Business',
                      'Send messages via WhatsApp',
                      Icons.chat_rounded,
                      NeonTheme.neonGreen,
                    ),
                    _buildIntegrationCard(
                      'payment',
                      'Payment Gateway',
                      'Process online payments',
                      Icons.payment_rounded,
                      NeonTheme.neonYellow,
                    ),
                    _buildIntegrationCard(
                      'biometric',
                      'Biometric System (eSSL)',
                      'Thumb attendance integration',
                      Icons.fingerprint_rounded,
                      NeonTheme.neonOrange,
                    ),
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
    );
  }
}

