import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Privacy Policy',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 80.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Privacy Policy for TheXL Gym', style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8.h),
            Text(
              'Last Updated: ${DateTime.now().year}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            SizedBox(height: 24.h),
            
            _buildSection(
              'Introduction',
              'TheXL Gym ("we", "our", or "us") is committed to protecting your privacy. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our mobile application and services.',
            ),
            
            _buildSection(
              '1. Information We Collect',
              'We collect information that you provide directly to us, including:\n\n'
              '• Personal Information: Name, email address, phone number, date of birth, gender\n'
              '• Health Information: Medical conditions, fitness goals, body composition data\n'
              '• Membership Information: Membership type, payment details, attendance records\n'
              '• Biometric Data: Body composition measurements, weight, body fat percentage\n'
              '• Photos and Videos: Profile pictures, progress photos (with your consent)',
            ),
            
            _buildSection(
              '2. How We Use Your Information',
              'We use your information to:\n\n'
              '• Provide and maintain our services\n'
              '• Process your membership and payments\n'
              '• Track your fitness progress and goals\n'
              '• Communicate with you about your membership, classes, and events\n'
              '• Send you notifications about bookings, payments, and reminders\n'
              '• Improve our services and develop new features\n'
              '• Comply with legal obligations',
            ),
            
            _buildSection(
              '3. Data Sharing and Disclosure',
              'We may share your information with:\n\n'
              '• Trainers and Nutritionists: To provide personalized fitness and diet plans\n'
              '• Service Providers: Payment processors, SMS/email services (with appropriate safeguards)\n'
              '• Legal Requirements: When required by law or to protect our rights\n\n'
              'We do not sell your personal information to third parties.',
            ),
            
            _buildSection(
              '4. Data Security',
              'We implement appropriate technical and organizational measures to protect your personal information, including:\n\n'
              '• Encryption of sensitive data\n'
              '• Secure servers and databases\n'
              '• Regular security assessments\n'
              '• Access controls and authentication\n\n'
              'However, no method of transmission over the internet is 100% secure.',
            ),
            
            _buildSection(
              '5. Your Rights',
              'You have the right to:\n\n'
              '• Access your personal information\n'
              '• Correct inaccurate information\n'
              '• Request deletion of your information\n'
              '• Object to processing of your information\n'
              '• Withdraw consent for data processing\n'
              '• Export your data in a portable format',
            ),
            
            _buildSection(
              '6. Data Retention',
              'We retain your personal information for as long as necessary to provide our services and comply with legal obligations. You may request deletion of your account at any time through the app settings.',
            ),
            
            _buildSection(
              '7. Children\'s Privacy',
              'Our services are not directed to children under 16. We do not knowingly collect personal information from children under 16. Parents/guardians must provide consent for minors between 16-18.',
            ),
            
            _buildSection(
              '8. Changes to This Policy',
              'We may update this Privacy Policy from time to time. We will notify you of any changes by posting the new Privacy Policy on this page and updating the "Last Updated" date.',
            ),
            
            _buildSection(
              '9. Contact Us',
              'If you have questions about this Privacy Policy, please contact us:\n\n'
              'TheXL Gym\n'
              'Email: privacy@thexlgym.com\n'
              'Phone: +91 98765 43210\n'
              'Address: Sangli, Maharashtra, India',
            ),
            
            SizedBox(height: 24.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: AppTheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(children: [
                  Icon(Icons.info_outline, color: AppTheme.primary),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      'By using our services, you acknowledge that you have read and understood this Privacy Policy.',
                      style: TextStyle(fontSize: 12.sp),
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

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 8.h),
        Text(
          content,
          style: TextStyle(fontSize: 14.sp, height: 1.6),
        ),
        SizedBox(height: 24.h),
      ],
    );
  }
}

