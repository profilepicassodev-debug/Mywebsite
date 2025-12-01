import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/providers/follow_up_provider.dart';
import '../../../../core/models/follow_up_model.dart';

class FollowUpHistoryPage extends StatefulWidget {
  final String? memberId;

  const FollowUpHistoryPage({super.key, this.memberId});

  @override
  State<FollowUpHistoryPage> createState() => _FollowUpHistoryPageState();
}

class _FollowUpHistoryPageState extends State<FollowUpHistoryPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<FollowUpProvider>(context, listen: false).loadFollowUps();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Follow-up History',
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
      body: SafeArea(
        child: Consumer<FollowUpProvider>(
          builder: (context, followUpProvider, child) {
            final followUpHistory = followUpProvider.getFollowUpHistory(widget.memberId ?? '');
            
            if (followUpHistory.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      FontAwesomeIcons.clockRotateLeft,
                      size: 64.sp,
                      color: Colors.grey[400],
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'No follow-up history',
                      style: GoogleFonts.poppins(
                        fontSize: 18.sp,
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'No follow-up calls have been made yet',
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 80.h),
              itemCount: followUpHistory.length,
              itemBuilder: (context, index) {
                final followUp = followUpHistory[index];
                return _buildFollowUpHistoryCard(followUp);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildFollowUpHistoryCard(FollowUpModel followUp) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50.w,
                height: 50.w,
                decoration: BoxDecoration(
                  color: _getStatusColor(followUp.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(25.r),
                ),
                child: Icon(
                  FontAwesomeIcons.phone,
                  color: _getStatusColor(followUp.status),
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Follow-up Call',
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Counselor: ${followUp.counselorName}',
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
                  color: _getStatusColor(followUp.status).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  followUp.status.toUpperCase(),
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(followUp.status),
                  ),
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16.h),
          
          // Follow-up Details
          _buildDetailRow(
            FontAwesomeIcons.user,
            'Counselor',
            followUp.counselorName ?? 'Unknown',
          ),
          
          SizedBox(height: 8.h),
          
          _buildDetailRow(
            FontAwesomeIcons.calendar,
            'Follow-up Date',
            followUp.date != null 
                ? '${followUp.date!.day}/${followUp.date!.month}/${followUp.date!.year}'
                : 'Not set',
          ),
          
          if (followUp.completedAt != null) ...[
            SizedBox(height: 8.h),
            _buildDetailRow(
              FontAwesomeIcons.circleCheck,
              'Completed At',
              _formatDate(followUp.completedAt!),
            ),
          ],
          
          if (followUp.promisedRejoinDate != null) ...[
            SizedBox(height: 8.h),
            _buildDetailRow(
              FontAwesomeIcons.calendarCheck,
              'Promised Rejoin Date',
              _formatDate(followUp.promisedRejoinDate!),
            ),
          ],
          
          if (followUp.outcome != null) ...[
            SizedBox(height: 8.h),
            _buildDetailRow(
              FontAwesomeIcons.flag,
              'Outcome',
              followUp.outcome!.replaceAll('_', ' ').toUpperCase(),
            ),
          ],
          
          if (followUp.comments != null && followUp.comments!.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Comments:',
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    followUp.comments!,
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          
          SizedBox(height: 12.h),
          
          // Created Date
          Row(
            children: [
              Icon(
                FontAwesomeIcons.clock,
                size: 12.sp,
                color: AppTheme.textSecondary,
              ),
              SizedBox(width: 8.w),
              Text(
                'Created ${_getTimeAgo(followUp.createdAt)}',
                style: GoogleFonts.poppins(
                  fontSize: 12.sp,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14.sp,
          color: AppTheme.textSecondary,
        ),
        SizedBox(width: 8.w),
        Text(
          '$label: ',
          style: GoogleFonts.poppins(
            fontSize: 12.sp,
            fontWeight: FontWeight.w500,
            color: AppTheme.textPrimary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppTheme.warningColor;
      case 'completed':
        return AppTheme.successColor;
      case 'overdue':
        return AppTheme.errorColor;
      default:
        return AppTheme.textSecondary;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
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
}
