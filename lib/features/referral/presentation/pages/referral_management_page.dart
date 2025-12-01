import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/providers/referral_provider.dart';
import '../../../../core/models/referral_model.dart';
import 'referral_form_page.dart';
import 'referral_details_page.dart';

class ReferralManagementPage extends StatefulWidget {
  const ReferralManagementPage({super.key});

  @override
  State<ReferralManagementPage> createState() => _ReferralManagementPageState();
}

class _ReferralManagementPageState extends State<ReferralManagementPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ReferralProvider>(context, listen: false).loadReferrals();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Referral Management',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: [
          IconButton(
            onPressed: () => _showFilterDialog(context),
            icon: Icon(Icons.filter_list_outlined, size: 24.sp),
          ),
          IconButton(
            onPressed: () => Get.to(() => const ReferralFormPage()),
            icon: Icon(Icons.add_outlined, size: 24.sp),
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<ReferralProvider>(
          builder: (context, referralProvider, child) {
            if (referralProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
              children: [
                // Stats Cards
                Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Total',
                          referralProvider.referrals.length.toString(),
                          FontAwesomeIcons.handshake,
                          AppTheme.primaryColor,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildStatCard(
                          'Successful',
                          referralProvider.successfulReferrals.length.toString(),
                          FontAwesomeIcons.circleCheck,
                          AppTheme.successColor,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildStatCard(
                          'Pending',
                          referralProvider.pendingReferrals.length.toString(),
                          FontAwesomeIcons.clock,
                          AppTheme.warningColor,
                        ),
                      ),
                    ],
                  ),
                ),

                // Filter Chips
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('All', referralProvider.statusFilter == 'all'),
                        SizedBox(width: 8.w),
                        _buildFilterChip('Pending', referralProvider.statusFilter == 'pending'),
                        SizedBox(width: 8.w),
                        _buildFilterChip('Successful', referralProvider.statusFilter == 'successful'),
                        SizedBox(width: 8.w),
                        _buildFilterChip('Failed', referralProvider.statusFilter == 'failed'),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                // Referrals List
                Expanded(
                  child: referralProvider.filteredReferrals.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                FontAwesomeIcons.handshake,
                                size: 64.sp,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                'No referrals found',
                                style: GoogleFonts.poppins(
                                  fontSize: 18.sp,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Create a new referral to get started',
                                style: GoogleFonts.poppins(
                                  fontSize: 14.sp,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 80.h),
                          itemCount: referralProvider.filteredReferrals.length,
                          itemBuilder: (context, index) {
                            final referral = referralProvider.filteredReferrals[index];
                            return _buildReferralCard(referral);
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24.sp),
          SizedBox(height: 8.h),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return FilterChip(
      label: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 12.sp,
          color: isSelected ? Colors.white : AppTheme.textPrimary,
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        Provider.of<ReferralProvider>(context, listen: false)
            .setStatusFilter(selected ? label.toLowerCase() : 'all');
      },
      backgroundColor: Colors.white,
      selectedColor: AppTheme.primaryColor,
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: isSelected ? AppTheme.primaryColor : Colors.grey[300]!,
      ),
    );
  }

  Widget _buildReferralCard(ReferralModel referral) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => Get.to(() => ReferralDetailsPage(referral: referral)),
        borderRadius: BorderRadius.circular(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 50.w,
                  height: 50.w,
                  decoration: BoxDecoration(
                    color: _getStatusColor(referral.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                  child: Icon(
                    FontAwesomeIcons.handshake,
                    color: _getStatusColor(referral.status),
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        referral.referredMemberName ?? 'Unknown',
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Referred by: ${referral.referringMemberName}',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(referral.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    referral.status.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: _getStatusColor(referral.status),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(
                  FontAwesomeIcons.phone,
                  size: 14.sp,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(width: 8.w),
                Text(
                  referral.referredMemberPhone ?? 'N/A',
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: AppTheme.textSecondary,
                  ),
                ),
                SizedBox(width: 16.w),
                Icon(
                  FontAwesomeIcons.calendar,
                  size: 14.sp,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Referred ${referral.referralDate != null ? _getTimeAgo(referral.referralDate!) : 'Unknown'}',
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            if (referral.rewardType != null) ...[
              SizedBox(height: 8.h),
              Row(
                children: [
                  Icon(
                    FontAwesomeIcons.gift,
                    size: 14.sp,
                    color: AppTheme.successColor,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Reward: ${referral.rewardDetails}',
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      color: AppTheme.successColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppTheme.warningColor;
      case 'successful':
        return AppTheme.successColor;
      case 'failed':
        return AppTheme.errorColor;
      default:
        return AppTheme.textSecondary;
    }
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} days ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Filter Referrals',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Filter options will be implemented here'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
}
