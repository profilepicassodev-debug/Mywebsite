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

class ReferralDetailsPage extends StatefulWidget {
  final ReferralModel? referral;

  const ReferralDetailsPage({super.key, this.referral});

  @override
  State<ReferralDetailsPage> createState() => _ReferralDetailsPageState();
}

class _ReferralDetailsPageState extends State<ReferralDetailsPage> {
  late ReferralModel referral;

  @override
  void initState() {
    super.initState();
    referral = widget.referral ?? ReferralModel(
      id: '',
      referrerName: 'Sample Referrer',
      referrerPhone: '1234567890',
      referrerEmail: 'referrer@example.com',
      referredName: 'Sample Referred',
      referredPhone: '0987654321',
      referredEmail: 'referred@example.com',
      referralType: 'Member',
      status: 'pending',
      notes: 'Sample referral',
      rewardAmount: 0.0,
      rewardStatus: 'pending',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Referral Details',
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
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              if (referral.status == 'pending') ...[
                PopupMenuItem(
                  value: 'mark_successful',
                  child: Row(
                    children: [
                      Icon(FontAwesomeIcons.circleCheck, size: 16.sp),
                      SizedBox(width: 8.w),
                      Text('Mark as Successful'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'mark_failed',
                  child: Row(
                    children: [
                      Icon(FontAwesomeIcons.circleXmark, size: 16.sp),
                      SizedBox(width: 8.w),
                      Text('Mark as Failed'),
                    ],
                  ),
                ),
              ],
              PopupMenuItem(
                value: 'assign_reward',
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.gift, size: 16.sp),
                    SizedBox(width: 8.w),
                    Text('Assign Reward'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.trash, size: 16.sp, color: AppTheme.errorColor),
                    SizedBox(width: 8.w),
                    Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 80.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  gradient: _getStatusGradient(referral.status),
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: _getStatusColor(referral.status).withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 60.w,
                          height: 60.w,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(30.r),
                          ),
                          child: Icon(
                            FontAwesomeIcons.handshake,
                            color: Colors.white,
                            size: 30.sp,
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
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Referred by: ${referral.referringMemberName}',
                                style: GoogleFonts.poppins(
                                  fontSize: 16.sp,
                                  color: Colors.white.withValues(alpha: 0.9),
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
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            referral.status.toUpperCase(),
                            style: GoogleFonts.poppins(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'Member Referral',
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30.h),

              // Referral Information
              Text(
                'Referral Information',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 16.h),

              _buildInfoCard([
                _buildInfoRow(FontAwesomeIcons.user, 'Referring Member', referral.referringMemberName ?? 'Unknown'),
                _buildInfoRow(FontAwesomeIcons.idCard, 'Referring Member ID', referral.referringMemberId ?? 'N/A'),
                _buildInfoRow(FontAwesomeIcons.user, 'Referred Member', referral.referredMemberName ?? 'Unknown'),
                _buildInfoRow(FontAwesomeIcons.phone, 'Phone Number', referral.referredMemberPhone ?? 'N/A'),
                _buildInfoRow(FontAwesomeIcons.calendar, 'Referral Date', referral.referralDate != null ? _formatDate(referral.referralDate!) : 'N/A'),
              ]),

              SizedBox(height: 30.h),

              // Reward Information
              if (referral.rewardType != null) ...[
                Text(
                  'Reward Information',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                _buildInfoCard([
                  _buildInfoRow(FontAwesomeIcons.gift, 'Reward Type', referral.rewardType!),
                  _buildInfoRow(FontAwesomeIcons.circleInfo, 'Reward Details', referral.rewardDetails ?? 'N/A'),
                  if (referral.rewardDate != null)
                    _buildInfoRow(FontAwesomeIcons.calendarCheck, 'Reward Date', _formatDate(referral.rewardDate!)),
                  if (referral.assignedBy != null)
                    _buildInfoRow(FontAwesomeIcons.userTie, 'Assigned By', referral.assignedBy!),
                ]),

                SizedBox(height: 30.h),
              ],

              // Notes Section
              if (referral.notes != null && referral.notes!.isNotEmpty) ...[
                Text(
                  'Notes',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                Container(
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
                  child: Text(
                    referral.notes!,
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),

                SizedBox(height: 30.h),
              ],

              // Action Buttons
              if (referral.status == 'pending') ...[
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _markAsSuccessful(),
                        icon: Icon(FontAwesomeIcons.circleCheck, size: 16.sp),
                        label: Text('Mark as Successful'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.successColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _markAsFailed(),
                        icon: Icon(FontAwesomeIcons.circleXmark, size: 16.sp),
                        label: Text('Mark as Failed'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.errorColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 30.h),
              ],

              // Reward Assignment Button
              if (referral.status == 'successful' && referral.rewardType == null) ...[
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: ElevatedButton.icon(
                    onPressed: () => _showRewardAssignmentDialog(),
                    icon: Icon(FontAwesomeIcons.gift, size: 16.sp),
                    label: Text('Assign Reward'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 30.h),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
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
        children: children,
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16.sp,
            color: AppTheme.textSecondary,
          ),
          SizedBox(width: 12.w),
          Text(
            '$label: ',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppTheme.textPrimary,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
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

  Gradient _getStatusGradient(String status) {
    switch (status) {
      case 'pending':
        return AppTheme.warningGradient;
      case 'successful':
        return AppTheme.successGradient;
      case 'failed':
        return AppTheme.errorGradient;
      default:
        return AppTheme.primaryGradient;
    }
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'mark_successful':
        _markAsSuccessful();
        break;
      case 'mark_failed':
        _markAsFailed();
        break;
      case 'assign_reward':
        _showRewardAssignmentDialog();
        break;
      case 'delete':
        _showDeleteConfirmationDialog();
        break;
    }
  }

  void _markAsSuccessful() {
    Provider.of<ReferralProvider>(context, listen: false)
        .markReferralAsSuccessful(referral.id, 'membership_extension', '30 days extension', 'Admin');
    
    setState(() {
      referral = referral.copyWith(
        status: 'successful',
        rewardType: 'membership_extension',
        rewardDetails: '30 days extension',
        rewardDate: DateTime.now(),
        assignedBy: 'Admin',
      );
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Referral marked as successful'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  void _markAsFailed() {
    Provider.of<ReferralProvider>(context, listen: false)
        .updateReferral(referral.id, referral.copyWith(status: 'failed'));
    
    setState(() {
      referral = referral.copyWith(status: 'failed');
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Referral marked as failed'),
        backgroundColor: AppTheme.errorColor,
      ),
    );
  }

  void _showRewardAssignmentDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Assign Reward'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('Membership Extension'),
              subtitle: Text('Extend membership by 30 days'),
              onTap: () {
                Navigator.pop(context);
                Provider.of<ReferralProvider>(context, listen: false)
                    .assignMembershipExtension(referral.id, 30, 'Admin');
                setState(() {
                  referral = referral.copyWith(
                    rewardType: 'membership_extension',
                    rewardDetails: '30 days extension',
                    rewardDate: DateTime.now(),
                    assignedBy: 'Admin',
                  );
                });
              },
            ),
            Consumer<ReferralProvider>(
              builder: (context, referralProvider, child) {
                return Column(
                  children: referralProvider.accessoryItems.map((accessory) {
                    return ListTile(
                      title: Text(accessory.name),
                      subtitle: Text('Stock: ${accessory.stock}'),
                      onTap: () {
                        Navigator.pop(context);
                        Provider.of<ReferralProvider>(context, listen: false)
                            .assignAccessoryReward(referral.id, accessory.id, 'Admin');
                        setState(() {
                          referral = referral.copyWith(
                            rewardType: 'accessory_gift',
                            rewardDetails: accessory.name,
                            rewardDate: DateTime.now(),
                            assignedBy: 'Admin',
                          );
                        });
                      },
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Referral'),
        content: Text('Are you sure you want to delete this referral? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<ReferralProvider>(context, listen: false)
                  .updateReferral(referral.id, referral.copyWith(status: 'deleted'));
              Get.back();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Referral deleted successfully'),
                  backgroundColor: AppTheme.errorColor,
                ),
              );
            },
            child: Text('Delete', style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );
  }
}
