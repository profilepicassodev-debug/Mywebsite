import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/providers/membership_freeze_provider.dart';
import '../../../../core/models/membership_freeze_model.dart';

class MembershipFreezeDetailsPage extends StatefulWidget {
  final MembershipFreezeModel? freezeRequest;

  const MembershipFreezeDetailsPage({super.key, this.freezeRequest});

  @override
  State<MembershipFreezeDetailsPage> createState() => _MembershipFreezeDetailsPageState();
}

class _MembershipFreezeDetailsPageState extends State<MembershipFreezeDetailsPage> {
  late MembershipFreezeModel freezeRequest;

  @override
  void initState() {
    super.initState();
    freezeRequest = widget.freezeRequest ?? MembershipFreezeModel(
      id: '',
      memberName: 'Sample Member',
      memberId: 'MEM001',
      membershipId: 'MEM001',
      reason: 'Medical',
      status: 'pending',
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 30)),
      comments: 'Sample freeze request',
      createdAt: DateTime.now(),
      freezeDurationDays: 30,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Freeze Request Details',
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
          if (freezeRequest.status == 'pending') ...[
            PopupMenuButton<String>(
              onSelected: _handleMenuAction,
              itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'approve',
                  child: Row(
                    children: [
                      Icon(FontAwesomeIcons.circleCheck, size: 16.sp),
                      SizedBox(width: 8.w),
                      Text('Approve'),
                    ],
                  ),
                ),
                  PopupMenuItem(
                    value: 'reject',
                  child: Row(
                    children: [
                      Icon(FontAwesomeIcons.circleXmark, size: 16.sp),
                      SizedBox(width: 8.w),
                      Text('Reject'),
                    ],
                  ),
                ),
              ],
            ),
          ],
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
                  gradient: _getStatusGradient(freezeRequest.status),
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: _getStatusColor(freezeRequest.status).withValues(alpha: 0.3),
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
                            _getStatusIcon(freezeRequest.status),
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
                                freezeRequest.memberName,
                                style: GoogleFonts.poppins(
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'ID: ${freezeRequest.membershipId}',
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
                            freezeRequest.status.toUpperCase(),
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
                      freezeRequest.reason,
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30.h),

              // Freeze Information
              Text(
                'Freeze Information',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 16.h),

              _buildInfoCard([
                _buildInfoRow(FontAwesomeIcons.calendar, 'Start Date', _formatDate(freezeRequest.startDate)),
                _buildInfoRow(FontAwesomeIcons.calendarCheck, 'End Date', _formatDate(freezeRequest.endDate)),
                _buildInfoRow(FontAwesomeIcons.clock, 'Duration', '${freezeRequest.freezeDurationDays} days'),
                _buildInfoRow(FontAwesomeIcons.tag, 'Reason', freezeRequest.reason),
                if (freezeRequest.description != null && freezeRequest.description!.isNotEmpty)
                  _buildInfoRow(FontAwesomeIcons.comment, 'Description', freezeRequest.description!),
              ]),

              SizedBox(height: 30.h),

              // Document Information
              if (freezeRequest.uploadedDocumentName != null) ...[
                Text(
                  'Uploaded Document',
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
                  child: Row(
                    children: [
                      Icon(
                        FontAwesomeIcons.file,
                        color: AppTheme.primaryColor,
                        size: 24.sp,
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              freezeRequest.uploadedDocumentName!,
                              style: GoogleFonts.poppins(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Supporting Document',
                              style: GoogleFonts.poppins(
                                fontSize: 12.sp,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          // Implement document viewer
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Document viewer will be implemented'),
                              backgroundColor: AppTheme.infoColor,
                            ),
                          );
                        },
                        icon: Icon(
                          FontAwesomeIcons.eye,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30.h),
              ],

              // Request Information
              Text(
                'Request Information',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 16.h),

              _buildInfoCard([
                _buildInfoRow(FontAwesomeIcons.calendar, 'Request Date', _formatDate(freezeRequest.createdAt)),
                if (freezeRequest.approvedBy != null)
                  _buildInfoRow(FontAwesomeIcons.userTie, 'Approved By', freezeRequest.approvedBy!),
                if (freezeRequest.approvedAt != null)
                  _buildInfoRow(FontAwesomeIcons.circleCheck, 'Approved Date', _formatDate(freezeRequest.approvedAt!)),
                if (freezeRequest.comments != null && freezeRequest.comments!.isNotEmpty)
                  _buildInfoRow(FontAwesomeIcons.comment, 'Comments', freezeRequest.comments!),
              ]),

              SizedBox(height: 30.h),

              // Action Buttons
              if (freezeRequest.status == 'pending') ...[
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _approveRequest(),
                        icon: Icon(FontAwesomeIcons.circleCheck, size: 16.sp),
                        label: Text('Approve'),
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
                        onPressed: () => _rejectRequest(),
                        icon: Icon(FontAwesomeIcons.circleXmark, size: 16.sp),
                        label: Text('Reject'),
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

              // End Freeze Button (for active freezes)
              if (freezeRequest.status == 'active') ...[
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: ElevatedButton.icon(
                    onPressed: () => _endFreeze(),
                    icon: Icon(FontAwesomeIcons.stop, size: 16.sp),
                    label: Text('End Freeze'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.warningColor,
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
      case 'active':
        return AppTheme.successColor;
      case 'expired':
        return AppTheme.textSecondary;
      case 'rejected':
        return AppTheme.errorColor;
      default:
        return AppTheme.textSecondary;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return FontAwesomeIcons.clock;
      case 'active':
        return FontAwesomeIcons.play;
      case 'expired':
        return FontAwesomeIcons.stop;
      case 'rejected':
        return FontAwesomeIcons.circleXmark;
      default:
        return FontAwesomeIcons.pause;
    }
  }

  Gradient _getStatusGradient(String status) {
    switch (status) {
      case 'pending':
        return AppTheme.warningGradient;
      case 'active':
        return AppTheme.successGradient;
      case 'expired':
        return AppTheme.textGradient;
      case 'rejected':
        return AppTheme.errorGradient;
      default:
        return AppTheme.primaryGradient;
    }
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'approve':
        _approveRequest();
        break;
      case 'reject':
        _rejectRequest();
        break;
    }
  }

  void _approveRequest() {
    Provider.of<MembershipFreezeProvider>(context, listen: false)
        .approveFreezeRequest(freezeRequest.id, 'Admin');
    
    setState(() {
      freezeRequest = freezeRequest.copyWith(
        status: 'active',
        approvedBy: 'Admin',
        approvedAt: DateTime.now(),
      );
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Freeze request approved'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  void _rejectRequest() {
    final commentsController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reject Freeze Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Are you sure you want to reject this freeze request?'),
            SizedBox(height: 16.h),
            TextField(
              controller: commentsController,
              decoration: InputDecoration(
                labelText: 'Reason for rejection (Optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<MembershipFreezeProvider>(context, listen: false)
                  .rejectFreezeRequest(freezeRequest.id, 'Admin', commentsController.text);
              
              setState(() {
                freezeRequest = freezeRequest.copyWith(
                  status: 'rejected',
                  approvedBy: 'Admin',
                  approvedAt: DateTime.now(),
                  comments: commentsController.text,
                );
              });
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Freeze request rejected'),
                  backgroundColor: AppTheme.errorColor,
                ),
              );
            },
            child: Text('Reject'),
          ),
        ],
      ),
    );
  }

  void _endFreeze() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('End Freeze'),
        content: Text('Are you sure you want to end this membership freeze?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<MembershipFreezeProvider>(context, listen: false)
                  .endFreezeRequest(freezeRequest.id);
              
              setState(() {
                freezeRequest = freezeRequest.copyWith(status: 'expired');
              });
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Membership freeze ended'),
                  backgroundColor: AppTheme.warningColor,
                ),
              );
            },
            child: Text('End Freeze'),
          ),
        ],
      ),
    );
  }
}
