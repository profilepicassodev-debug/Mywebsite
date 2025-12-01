import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class AboutGymPage extends StatelessWidget {
  const AboutGymPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'About The XL Gym',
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
        padding: EdgeInsets.only(bottom: 80.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Image/Logo
            Container(
              width: double.infinity,
              height: 200.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primary, AppTheme.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(20.w),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.fitness_center, size: 60.sp,
                      color: AppTheme.primary,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text('TheXL Gym', style: TextStyle(
                      color: Colors.white,
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text('Fitness Is Life...', style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            
            Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // About Section
                  Text('About Us', style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'TheXL Gym is a premium fitness center dedicated to helping you achieve your health and fitness goals. With state-of-the-art equipment, expert trainers, and personalized nutrition guidance, we provide a comprehensive wellness experience.',
                    style: TextStyle(fontSize: 15.sp, height: 1.6),
                  ),
                  SizedBox(height: 24.h),
                  
                  // Facilities
                  Text('Our Facilities', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16.h),
                  _buildFacilityCard(
                    icon: Icons.fitness_center,
                    title: 'Modern Gym',
                    description: 'State-of-the-art equipment for strength and cardio training',
                    color: Colors.blue,
                  ),
                  _buildFacilityCard(
                    icon: Icons.pool,
                    title: 'Swimming Tank',
                    description: 'Olympic-sized pool for swimming enthusiasts',
                    color: Colors.cyan,
                  ),
                  _buildFacilityCard(
                    icon: Icons.restaurant_menu,
                    title: 'Nutri-Cafe',
                    description: 'Healthy meals and supplements tailored to your diet plan',
                    color: Colors.green,
                  ),
                  _buildFacilityCard(
                    icon: Icons.spa,
                    title: 'Massage & Spa',
                    description: 'Relaxation and recovery treatments',
                    color: Colors.purple,
                  ),
                  _buildFacilityCard(
                    icon: Icons.monitor_heart,
                    title: 'BC Machine',
                    description: 'Advanced body composition analysis',
                    color: Colors.orange,
                  ),
                  
                  SizedBox(height: 24.h),
                  
                  // Services
                  Text('Our Services', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16.h),
                  _buildServiceItem('Personal Training'),
                  _buildServiceItem('Customized Diet Plans'),
                  _buildServiceItem('Group Fitness Classes'),
                  _buildServiceItem('Yoga & Meditation'),
                  _buildServiceItem('Zumba & Dance'),
                  _buildServiceItem('Body Composition Analysis'),
                  _buildServiceItem('Nutrition Counseling'),
                  _buildServiceItem('Fitness Assessments'),
                  
                  SizedBox(height: 24.h),
                  
                  // Contact Information
                  Text('Contact Us', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16.h),
                  _buildContactCard(
                    icon: Icons.location_on,
                    title: 'Address',
                    content: 'Sangli, Maharashtra, India',
                    onTap: () => _launchMaps(),
                  ),
                  _buildContactCard(
                    icon: Icons.phone,
                    title: 'Phone',
                    content: '+91 98765 43210',
                    onTap: () => _launchPhone(),
                  ),
                  _buildContactCard(
                    icon: Icons.email,
                    title: 'Email',
                    content: 'info@thexlgym.com',
                    onTap: () => _launchEmail(),
                  ),
                  
                  SizedBox(height: 24.h),
                  
                  // Social Media
                  Text('Follow Us', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildSocialButton(
                        icon: FontAwesomeIcons.facebook,
                        label: 'Facebook',
                        color: const Color(0xFF1877F2),
                        onTap: () {},
                      ),
                      _buildSocialButton(
                        icon: FontAwesomeIcons.instagram,
                        label: 'Instagram',
                        color: const Color(0xFFE4405F),
                        onTap: () {},
                      ),
                      _buildSocialButton(
                        icon: FontAwesomeIcons.youtube,
                        label: 'YouTube',
                        color: const Color(0xFFFF0000),
                        onTap: () {},
                      ),
                      _buildSocialButton(
                        icon: FontAwesomeIcons.whatsapp,
                        label: 'WhatsApp',
                        color: const Color(0xFF25D366),
                        onTap: () => _launchWhatsApp(),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 24.h),
                  
                  // Hours
                  Text('Operating Hours', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16.h),
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      children: [
                        _buildHourRow('Monday - Saturday', '6:00 AM - 10:00 PM'),
                        const Divider(height: 24),
                        _buildHourRow('Sunday', '7:00 AM - 8:00 PM'),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 24.h),
                  
                  // App Version
                  Center(
                    child: Column(
                      children: [
                        Text(
                          'TheXL Gym Mobile App',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 14.sp),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Version 1.3.11',
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 12.sp),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          '© ${DateTime.now().year} TheXL Gym. All rights reserved.',
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 12.sp),
                        ),
                      ],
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

  Widget _buildFacilityCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, color: Colors.white, size: 24.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4.h),
                Text(
                  description,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceItem(String service) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: AppTheme.primary, size: 20.sp),
          SizedBox(width: 12.w),
          Text(service, style: TextStyle(fontSize: 15.sp)),
        ],
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String content,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 12),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.primary, size: 24.sp),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12.sp),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    content,
                    style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16.sp, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30.r),
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: FaIcon(icon, color: Colors.white, size: 24.sp),
          ),
        ),
        SizedBox(height: 8.h),
        Text(label, style: TextStyle(fontSize: 12.sp)),
      ],
    );
  }

  Widget _buildHourRow(String day, String hours) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(day, style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600)),
        Text(hours, style: TextStyle(color: Colors.grey.shade700, fontSize: 15.sp)),
      ],
    );
  }

  void _launchMaps() async {
    // Replace with actual coordinates
    const url = 'https://maps.google.com/?q=TheXL+Gym+Sangli';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
  }

  void _launchPhone() async {
    final uri = Uri(scheme: 'tel', path: '+919876543210');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _launchEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'info@thexlgym.com',
      query: 'subject=Inquiry from TheXL Gym App',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _launchWhatsApp() async {
    final uri = Uri.parse('https://wa.me/919876543210?text=Hello TheXL Gym');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

