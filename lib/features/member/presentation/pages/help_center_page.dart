import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  final RxList<Map<String, dynamic>> _faqs = <Map<String, dynamic>>[].obs;
  final RxMap<int, bool> _expandedFaqs = <int, bool>{}.obs;

  @override
  void initState() {
    super.initState();
    _loadFAQs();
  }

  void _loadFAQs() {
    // Load FAQs - can be made dynamic later with API
    _faqs.value = [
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
        'answer': 'Navigate to the Bookings section and select "Book Slot". Choose your preferred service type, date, and available time slot.',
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
      {
        'question': 'How do I track my progress?',
        'answer': 'Visit the "Progress" section to view your analytics, body measurements, and InBody reports. All your fitness data is tracked and displayed here.',
      },
      {
        'question': 'How do I purchase supplements?',
        'answer': 'Go to the "Store" section, browse products, and add items to your cart. Complete the checkout process to place your order.',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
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
                      mainAxisAlignment: MainAxisAlignment.center,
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
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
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
          Obx(() {
            if (_faqs.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  child: PremiumCard(
                    padding: EdgeInsets.all(40.w),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.help_outline_rounded, size: 64.sp, color: NeonTheme.textTertiary),
                          SizedBox(height: 16.h),
                          Text(
                            'No FAQs available',
                            style: NeonTheme.titleMedium.copyWith(
                              fontSize: 18.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= _faqs.length) return null;
                  return Padding(
                    padding: EdgeInsets.fromLTRB(20.w, index == 0 ? 20.h : 0, 20.w, 12.h),
                    child: _buildFAQCard(_faqs[index], index),
                  );
                },
                childCount: _faqs.length,
              ),
            );
          }),

          // Additional Help
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
              child: PremiumCard(
                padding: EdgeInsets.all(20.w),
                accentColor: NeonTheme.neonBlue,
                borderRadius: 16,
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: NeonTheme.neonBlue.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(Icons.chat_bubble_outline_rounded, color: NeonTheme.neonBlue, size: 32.sp),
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
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Open a support ticket',
                            style: NeonTheme.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Get.snackbar('Info', 'Support ticket system coming soon');
                      },
                      icon: Icon(Icons.arrow_forward_ios_rounded, color: NeonTheme.neonBlue),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          SliverToBoxAdapter(child: SizedBox(height: 20.h)),
        ],
      ),
    );
  }

  Widget _buildContactCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: PremiumCard(
        padding: EdgeInsets.all(20.w),
        accentColor: color,
        borderRadius: 16,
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

  Widget _buildFAQCard(Map<String, dynamic> faq, int index) {
    return Obx(() {
      final isExpanded = _expandedFaqs[index] ?? false;
      
      return PremiumCard(
        padding: EdgeInsets.zero,
        borderRadius: 16,
        child: Theme(
          data: Theme.of(context).copyWith(
            dividerColor: Colors.transparent,
            unselectedWidgetColor: NeonTheme.textSecondary,
          ),
          child: ExpansionTile(
            initiallyExpanded: isExpanded,
            onExpansionChanged: (expanded) {
              _expandedFaqs[index] = expanded;
            },
            title: Text(
              faq['question'] ?? '',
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
                  faq['answer'] ?? '',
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
            tilePadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
          ),
        ),
      );
    });
  }
}
