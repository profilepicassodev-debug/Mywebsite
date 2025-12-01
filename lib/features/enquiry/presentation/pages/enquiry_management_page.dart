import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/providers/enquiry_provider.dart';
import '../../../../core/models/enquiry_model.dart';
import 'enquiry_form_page.dart';
import 'enquiry_details_page.dart';

class EnquiryManagementPage extends StatefulWidget {
  const EnquiryManagementPage({super.key});

  @override
  State<EnquiryManagementPage> createState() => _EnquiryManagementPageState();
}

class _EnquiryManagementPageState extends State<EnquiryManagementPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EnquiryProvider>(context, listen: false).loadEnquiries();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Enquiry Management',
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
            onPressed: () => _showExportDialog(context),
            icon: Icon(Icons.download_outlined, size: 24.sp),
          ),
          IconButton(
            onPressed: () => Get.to(() => const EnquiryFormPage()),
            icon: Icon(Icons.add_outlined, size: 24.sp),
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<EnquiryProvider>(
          builder: (context, enquiryProvider, child) {
            if (enquiryProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
              children: [
                // Search Bar
                Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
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
                    child: TextField(
                      onChanged: enquiryProvider.setSearchQuery,
                      decoration: InputDecoration(
                        hintText: 'Search enquiries...',
                        hintStyle: GoogleFonts.poppins(
                          color: Colors.grey[400],
                        ),
                        border: InputBorder.none,
                        prefixIcon: Icon(
                          Icons.search,
                          color: Colors.grey[400],
                        ),
                      ),
                    ),
                  ),
                ),

                // Stats Cards
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Total',
                          enquiryProvider.enquiries.length.toString(),
                          FontAwesomeIcons.envelope,
                          AppTheme.primaryColor,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildStatCard(
                          'Pending',
                          enquiryProvider.pendingEnquiries.length.toString(),
                          FontAwesomeIcons.clock,
                          AppTheme.warningColor,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: _buildStatCard(
                          'Overdue',
                          enquiryProvider.overdueEnquiries.length.toString(),
                          FontAwesomeIcons.triangleExclamation,
                          AppTheme.errorColor,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20.h),

                // Filter Chips
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('All', enquiryProvider.statusFilter == 'all'),
                        SizedBox(width: 8.w),
                        _buildFilterChip('Pending', enquiryProvider.statusFilter == 'pending'),
                        SizedBox(width: 8.w),
                        _buildFilterChip('Contacted', enquiryProvider.statusFilter == 'contacted'),
                        SizedBox(width: 8.w),
                        _buildFilterChip('Converted', enquiryProvider.statusFilter == 'converted'),
                        SizedBox(width: 8.w),
                        _buildFilterChip('Closed', enquiryProvider.statusFilter == 'closed'),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                // Enquiries List
                Expanded(
                  child: enquiryProvider.filteredEnquiries.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: 64.sp,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                'No enquiries found',
                                style: GoogleFonts.poppins(
                                  fontSize: 18.sp,
                                  color: Colors.grey[600],
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Create a new enquiry to get started',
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
                          itemCount: enquiryProvider.filteredEnquiries.length,
                          itemBuilder: (context, index) {
                            final enquiry = enquiryProvider.filteredEnquiries[index];
                            return _buildEnquiryCard(enquiry);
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
        Provider.of<EnquiryProvider>(context, listen: false)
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

  Widget _buildEnquiryCard(EnquiryModel enquiry) {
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
        onTap: () => Get.to(() => EnquiryDetailsPage(enquiry: enquiry)),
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
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(25.r),
                  ),
                  child: Icon(
                    FontAwesomeIcons.user,
                    color: AppTheme.primaryColor,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        enquiry.name,
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        enquiry.enquiryType,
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
                    color: _getStatusColor(enquiry.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    enquiry.status.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: _getStatusColor(enquiry.status),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              enquiry.message,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: AppTheme.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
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
                  enquiry.phone,
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: AppTheme.textSecondary,
                  ),
                ),
                SizedBox(width: 16.w),
                Icon(
                  FontAwesomeIcons.whatsapp,
                  size: 14.sp,
                  color: AppTheme.textSecondary,
                ),
                SizedBox(width: 8.w),
                Text(
                  enquiry.whatsappNumber,
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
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
                  'Created ${_getTimeAgo(enquiry.createdAt)}',
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (enquiry.assignedCounselorName != null) ...[
                  SizedBox(width: 16.w),
                  Icon(
                    FontAwesomeIcons.userTie,
                    size: 14.sp,
                    color: AppTheme.textSecondary,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    enquiry.assignedCounselorName!,
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppTheme.warningColor;
      case 'contacted':
        return AppTheme.infoColor;
      case 'converted':
        return AppTheme.successColor;
      case 'closed':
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
          'Filter Enquiries',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Status filter
            Text(
              'Status',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
            SizedBox(height: 8.h),
            // Add filter options here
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

  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Export Enquiries',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Export all enquiries to CSV file?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Implement CSV export
              Provider.of<EnquiryProvider>(context, listen: false).generateCSV();
              // Show success message
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('CSV exported successfully')),
              );
            },
            child: Text('Export'),
          ),
        ],
      ),
    );
  }
}
