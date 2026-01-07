import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/neon_theme.dart';

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  final List<Map<String, dynamic>> _faqs = [
    {
      'question': 'How do I reset my password?',
      'answer': 'Go to the login page and tap "Forgot Password". Enter your email address and you\'ll receive a password reset link.',
    },
    {
      'question': 'How do I check in to the gym?',
      'answer': 'Use the biometric scanner at the reception desk. Your attendance will be automatically recorded when you scan your fingerprint or use face recognition.',
    },
    {
      'question': 'How do I book a training session?',
      'answer': 'Navigate to the Bookings section and select "Book Session". Choose your preferred service type, date, and time.',
    },
    {
      'question': 'How do I view my workout plan?',
      'answer': 'Go to "My Workouts" from the dashboard. You can view both workout cards and training plans assigned by your trainer.',
    },
    {
      'question': 'How do I request a membership freeze?',
      'answer': 'Go to "My Membership" and tap "Request Membership Freeze". Fill in the required details and submit your request.',
    },
    {
      'question': 'How do I download my invoice?',
      'answer': 'Go to "Billing & Invoices", find the payment you want, and tap the "Download" button on the payment card.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: NeonTheme.bgCard,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: NeonTheme.textPrimary, size: 20.sp),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'HELP & SUPPORT',
          style: NeonTheme.titleLarge.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Aesthetic Header - Full Width
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    NeonTheme.neonBlue.withOpacity(0.3),
                    NeonTheme.neonPurple.withOpacity(0.3),
                  ],
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios_new, color: NeonTheme.textPrimary, size: 20.sp),
                    onPressed: () => Get.back(),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: NeonTheme.neonBlue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      Icons.help_outline_rounded,
                      color: NeonTheme.neonBlue,
                      size: 28.sp,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'HELP & SUPPORT',
                          style: NeonTheme.headlineSmall.copyWith(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w900,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Find answers to common questions',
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

          // Contact Options
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Contact Us',
                    style: NeonTheme.headlineSmall.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  _buildContactCard(
                    'Email Support',
                    'support@thexlgym.com',
                    Icons.email_rounded,
                    NeonTheme.neonBlue,
                    () async {
                      final Uri emailUri = Uri(
                        scheme: 'mailto',
                        path: 'support@thexlgym.com',
                      );
                      if (await canLaunchUrl(emailUri)) {
                        await launchUrl(emailUri);
                      } else {
                        Get.snackbar('Error', 'Could not open email client');
                      }
                    },
                  ),
                  SizedBox(height: 12.h),
                  _buildContactCard(
                    'Phone Support',
                    '+91 98765 43210',
                    Icons.phone_rounded,
                    NeonTheme.neonGreen,
                    () async {
                      final Uri phoneUri = Uri(scheme: 'tel', path: '+919876543210');
                      if (await canLaunchUrl(phoneUri)) {
                        await launchUrl(phoneUri);
                      } else {
                        Get.snackbar('Error', 'Could not open phone dialer');
                      }
                    },
                  ),
                  SizedBox(height: 12.h),
                  _buildContactCard(
                    'Visit Us',
                    'Find our gym locations',
                    Icons.location_on_rounded,
                    NeonTheme.neonOrange,
                    () {
                      Get.snackbar('Info', 'Location feature coming soon');
                    },
                  ),
                ],
              ),
            ),
          ),

          // FAQ Section
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Frequently Asked Questions',
                    style: NeonTheme.headlineSmall.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 16.h),
                ],
              ),
            ),
          ),

          // FAQ List
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                  child: _buildFAQCard(_faqs[index]),
                );
              },
              childCount: _faqs.length,
            ),
          ),

          // Additional Help
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
              child: Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      NeonTheme.neonBlue.withOpacity(0.8),
                      NeonTheme.neonPurple.withOpacity(0.8),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(Icons.chat_bubble_outline_rounded, color: Colors.white, size: 32.sp),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Still need help?',
                            style: NeonTheme.titleMedium.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Open a support ticket',
                            style: NeonTheme.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Get.snackbar('Info', 'Support ticket system coming soon');
                      },
                      icon: Icon(Icons.arrow_forward_rounded, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: NeonTheme.modernCard(
          accentColor: color,
          borderRadius: 16,
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: color, size: 24.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: NeonTheme.titleMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: NeonTheme.bodySmall.copyWith(
                      fontSize: 14.sp,
                      color: NeonTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 16.sp, color: NeonTheme.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQCard(Map<String, dynamic> faq) {
    final isExpanded = false.obs;
    return Obx(() => Container(
      decoration: NeonTheme.modernCard(
        borderRadius: 16,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          unselectedWidgetColor: NeonTheme.textSecondary,
        ),
        child: ExpansionTile(
          title: Text(
            faq['question'],
            style: NeonTheme.titleMedium.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
              child: Text(
                faq['answer'],
                style: NeonTheme.bodyMedium.copyWith(
                  fontSize: 14.sp,
                  color: NeonTheme.textSecondary,
                  height: 1.6,
                ),
              ),
            ),
          ],
          iconColor: NeonTheme.neonGreen,
          collapsedIconColor: NeonTheme.textSecondary,
          backgroundColor: Colors.transparent,
          collapsedBackgroundColor: Colors.transparent,
        ),
      ),
    ));
  }
}
