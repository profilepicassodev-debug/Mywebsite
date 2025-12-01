import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/providers/membership_freeze_provider.dart';
import '../../../../core/models/membership_freeze_model.dart';
import 'membership_freeze_form_page.dart';
import 'membership_freeze_details_page.dart';

class MembershipFreezePage extends StatefulWidget {
  const MembershipFreezePage({super.key});

  @override
  State<MembershipFreezePage> createState() => _MembershipFreezePageState();
}

class _MembershipFreezePageState extends State<MembershipFreezePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MembershipFreezeProvider>(context, listen: false).loadFreezeRequests();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Membership Freeze',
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
            onPressed: () => Get.to(() => const MembershipFreezeFormPage()),
            icon: Icon(Icons.add_outlined, size: 24.sp),
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<MembershipFreezeProvider>(
          builder: (context, freezeProvider, child) {
            if (freezeProvider.isLoading) {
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
                          freezeProvider.freezeRequests.length.toString(),
                          FontAwesomeIcons.pause,
                          AppTheme.primaryColor,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildStatCard(
                          'Pending',
                          freezeProvider.pendingRequests.length.toString(),
                          FontAwesomeIcons.clock,
                          AppTheme.warningColor,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildStatCard(
                          'Active',
                          freezeProvider.activeFreezes.length.toString(),
                          FontAwesomeIcons.play,
                          AppTheme.successColor,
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
                        _buildFilterChip('All', freezeProvider.statusFilter == 'all'),
                        SizedBox(width: 8.w),
                        _buildFilterChip('Pending', freezeProvider.statusFilter == 'pending'),
                        SizedBox(width: 8.w),
                        _buildFilterChip('Active', freezeProvider.statusFilter == 'active'),
                        SizedBox(width: 8.w),
                        _buildFilterChip('Expired', freezeProvider.statusFilter == 'expired'),
                        SizedBox(width: 8.w),
                        _buildFilterChip('Rejected', freezeProvider.statusFilter == 'rejected'),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                // Freeze Requests List
                Expanded(
                  child: freezeProvider.filteredFreezeRequests.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                FontAwesomeIcons.pause,
                                size: 64.sp,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                'No freeze requests found',
                                style: GoogleFonts.poppins(
                                  fontSize: 18.sp,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Create a freeze request to get started',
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
                          itemCount: freezeProvider.filteredFreezeRequests.length,
                          itemBuilder: (context, index) {
                            final freezeRequest = freezeProvider.filteredFreezeRequests[index];
                            return _buildFreezeRequestCard(freezeRequest);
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
        Provider.of<MembershipFreezeProvider>(context, listen: false)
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

  Widget _buildFreezeRequestCard(MembershipFreezeModel freezeRequest) {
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
        onTap: () => Get.to(() => MembershipFreezeDetailsPage(freezeRequest: freezeRequest)),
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
                    color: _getStatusColor(freezeRequest.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                  child: Icon(
                    _getStatusIcon(freezeRequest.status),
                    color: _getStatusColor(freezeRequest.status),
                    size: 24.sp,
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
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'ID: ${freezeRequest.membershipId}',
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
                    color: _getStatusColor(freezeRequest.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    freezeRequest.status.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: _getStatusColor(freezeRequest.status),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              freezeRequest.reason,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                Icon(
                  FontAwesomeIcons.calendar,
                  size: 14.sp,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(width: 8.w),
                Text(
                  '${_formatDate(freezeRequest.startDate)} - ${_formatDate(freezeRequest.endDate)}',
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: AppTheme.textSecondary,
                  ),
                ),
                SizedBox(width: 16.w),
                Icon(
                  FontAwesomeIcons.clock,
                  size: 14.sp,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(width: 8.w),
                Text(
                  '${freezeRequest.freezeDurationDays} days',
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            if (freezeRequest.uploadedDocumentName != null) ...[
              SizedBox(height: 8.h),
              Row(
                children: [
                  Icon(
                    FontAwesomeIcons.file,
                    size: 14.sp,
                    color: AppTheme.textSecondary,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Document: ${freezeRequest.uploadedDocumentName}',
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      color: AppTheme.textSecondary,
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Filter Freeze Requests',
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
