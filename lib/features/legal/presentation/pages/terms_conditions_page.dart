import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class TermsConditionsPage extends StatelessWidget {
  const TermsConditionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Terms & Conditions',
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
            Text('Terms & Conditions', style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8.h),
            Text(
              'Last Updated: ${DateTime.now().year}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            SizedBox(height: 24.h),
            
            _buildSection(
              'Agreement to Terms',
              'By accessing or using TheXL Gym mobile application and services, you agree to be bound by these Terms and Conditions. If you disagree with any part of these terms, you may not access our services.',
            ),
            
            _buildSection(
              '1. Membership Terms',
              '1.1 Membership Types: We offer various membership plans including monthly, quarterly, and annual options.\n\n'
              '1.2 Payment: Membership fees must be paid in advance. We accept cash, card, and UPI payments.\n\n'
              '1.3 Renewal: Memberships will automatically expire unless renewed. You will receive renewal reminders via the app.\n\n'
              '1.4 Cancellation: Membership cancellations must be requested in writing at least 7 days before the renewal date.\n\n'
              '1.5 Refunds: Membership fees are non-refundable except as required by law.',
            ),
            
            _buildSection(
              '2. Membership Freeze',
              '2.1 Members may request to freeze their membership for medical or personal reasons.\n\n'
              '2.2 Freeze requests must be submitted through the app with appropriate documentation.\n\n'
              '2.3 Maximum freeze period is 30 days per year.\n\n'
              '2.4 Membership expiry date will be extended by the freeze duration.',
            ),
            
            _buildSection(
              '3. Facility Usage',
              '3.1 Members must check in using the app or membership card.\n\n'
              '3.2 Members must follow gym rules and staff instructions at all times.\n\n'
              '3.3 Proper gym attire and footwear are mandatory.\n\n'
              '3.4 Members must use equipment properly and return it to designated areas.\n\n'
              '3.5 Membership is non-transferable and personal to the member.',
            ),
            
            _buildSection(
              '4. Health and Safety',
              '4.1 Members must disclose any medical conditions or injuries to staff.\n\n'
              '4.2 Members use gym facilities at their own risk.\n\n'
              '4.3 We recommend consulting a physician before starting any exercise program.\n\n'
              '4.4 Members must report any equipment malfunction or safety concerns immediately.\n\n'
              '4.5 TheXL Gym is not liable for injuries sustained during workouts.',
            ),
            
            _buildSection(
              '5. Personal Training & Classes',
              '5.1 Personal training sessions must be booked in advance through the app.\n\n'
              '5.2 24-hour notice is required for session cancellations.\n\n'
              '5.3 Late cancellations or no-shows may result in session forfeit.\n\n'
              '5.4 Class bookings are subject to availability and may be limited.',
            ),
            
            _buildSection(
              '6. Nutrition Services',
              '6.1 Diet plans are personalized based on individual health information.\n\n'
              '6.2 Nutritionists are qualified professionals, but plans should be followed under medical supervision.\n\n'
              '6.3 Members with specific dietary requirements or allergies must inform the nutritionist.\n\n'
              '6.4 Results may vary based on individual compliance and metabolism.',
            ),
            
            _buildSection(
              '7. Bookings',
              '7.1 BC Machine, Swimming Tank, and Massage bookings can be made through the app.\n\n'
              '7.2 Bookings are confirmed on a first-come, first-served basis.\n\n'
              '7.3 Members should arrive 10 minutes before their booking time.\n\n'
              '7.4 Repeated no-shows may result in booking restrictions.',
            ),
            
            _buildSection(
              '8. Conduct and Behavior',
              '8.1 Members must maintain respectful and appropriate behavior.\n\n'
              '8.2 Harassment, discrimination, or abusive language will not be tolerated.\n\n'
              '8.3 Photography/videography requires prior permission from management.\n\n'
              '8.4 Violation of conduct rules may result in membership termination without refund.',
            ),
            
            _buildSection(
              '9. Data and Privacy',
              '9.1 We collect and process your data as described in our Privacy Policy.\n\n'
              '9.2 We may use your photos/videos for marketing with your explicit consent.\n\n'
              '9.3 Your health and fitness data is confidential and shared only with assigned trainers/nutritionists.',
            ),
            
            _buildSection(
              '10. Liability Limitation',
              '10.1 TheXL Gym is not liable for loss, theft, or damage to personal belongings.\n\n'
              '10.2 We are not responsible for injuries resulting from improper use of equipment.\n\n'
              '10.3 Our liability is limited to the amount of membership fees paid.',
            ),
            
            _buildSection(
              '11. Changes to Terms',
              'We reserve the right to modify these terms at any time. Changes will be communicated through the app and website. Continued use after changes constitutes acceptance of new terms.',
            ),
            
            _buildSection(
              '12. Termination',
              'We reserve the right to terminate or suspend membership for:\n\n'
              '• Violation of these terms\n'
              '• Non-payment of fees\n'
              '• Inappropriate conduct\n'
              '• Misuse of facilities\n\n'
              'Terminated memberships are non-refundable.',
            ),
            
            _buildSection(
              '13. Governing Law',
              'These terms are governed by the laws of India. Any disputes will be subject to the exclusive jurisdiction of courts in Sangli, Maharashtra.',
            ),
            
            _buildSection(
              '14. Contact Information',
              'For questions about these Terms & Conditions:\n\n'
              'TheXL Gym\n'
              'Email: info@thexlgym.com\n'
              'Phone: +91 98765 43210\n'
              'Address: Sangli, Maharashtra, India',
            ),
            
            SizedBox(height: 24.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.orange),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      'By creating an account or using our services, you acknowledge that you have read, understood, and agree to these Terms & Conditions.',
                      style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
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

