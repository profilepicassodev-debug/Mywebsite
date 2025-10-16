import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/enquiry_provider.dart';
import '../../../../core/models/enquiry_model.dart';

class EnquiryDetailsPage extends StatefulWidget {
  final EnquiryModel? enquiry;

  const EnquiryDetailsPage({super.key, this.enquiry});

  @override
  State<EnquiryDetailsPage> createState() => _EnquiryDetailsPageState();
}

class _EnquiryDetailsPageState extends State<EnquiryDetailsPage> {
  late EnquiryModel enquiry;
  final TextEditingController _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    enquiry = widget.enquiry ?? EnquiryModel(
      id: '',
      name: 'Sample Enquiry',
      email: 'sample@example.com',
      phone: '1234567890',
      whatsappNumber: '1234567890',
      enquiryType: 'Membership',
      message: 'Sample message',
      status: 'pending',
      createdAt: DateTime.now(),
      isAutoAssigned: false,
      source: 'Website',
    );
    _notesController.text = enquiry.notes ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Enquiry Details',
          style: GoogleFonts.poppins(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            color: AppTheme.pureWhite,
          ),
        ),
        centerTitle: true, // Added for consistency
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: AppTheme.pureWhite,
        actions: [
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'assign',
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.userTie, size: 16.sp),
                    SizedBox(width: 8.w),
                    Text('Assign Counselor'),
                  ],
                ),
              ),
                PopupMenuItem(
                  value: 'status',
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.flag, size: 16.sp),
                    SizedBox(width: 8.w),
                    Text('Update Status'),
                  ],
                ),
              ),
                PopupMenuItem(
                  value: 'whatsapp',
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.whatsapp, size: 16.sp),
                    SizedBox(width: 8.w),
                    Text('Send WhatsApp'),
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
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 80.h), // Added bottom padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(16.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withValues(alpha: 0.3),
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
                            FontAwesomeIcons.user,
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
                                enquiry.name,
                                style: GoogleFonts.poppins(
                                  fontSize: 24.sp,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                enquiry.enquiryType,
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
                            enquiry.status.toUpperCase(),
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
                      enquiry.message,
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30.h),

              // Contact Information
              Text(
                'Contact Information',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 16.h),

              _buildInfoCard([
                _buildInfoRow(FontAwesomeIcons.envelope, 'Email', enquiry.email),
                _buildInfoRow(FontAwesomeIcons.phone, 'Phone', enquiry.phone),
                _buildInfoRow(FontAwesomeIcons.whatsapp, 'WhatsApp', enquiry.whatsappNumber),
                _buildInfoRow(FontAwesomeIcons.globe, 'Source', enquiry.source ?? 'Unknown'),
              ]),

              SizedBox(height: 30.h),

              // Assignment Information
              Text(
                'Assignment Information',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: 16.h),

              _buildInfoCard([
                _buildInfoRow(
                  FontAwesomeIcons.userTie,
                  'Assigned Counselor',
                  enquiry.assignedCounselorName ?? 'Not Assigned',
                ),
                _buildInfoRow(
                  FontAwesomeIcons.gear,
                  'Assignment Type',
                  enquiry.isAutoAssigned ? 'Auto Assigned' : 'Manual Assignment',
                ),
                _buildInfoRow(
                  FontAwesomeIcons.calendar,
                  'Created Date',
                  _formatDate(enquiry.createdAt),
                ),
                if (enquiry.lastContactDate != null)
                  _buildInfoRow(
                    FontAwesomeIcons.clock,
                    'Last Contact',
                    _formatDate(enquiry.lastContactDate!),
                  ),
              ]),

              SizedBox(height: 30.h),

              // Notes Section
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
                child: TextField(
                  controller: _notesController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Add notes about this enquiry...',
                    border: InputBorder.none,
                  ),
                  onChanged: (value) {
                    // Update notes in real-time
                    final updatedEnquiry = enquiry.copyWith(notes: value);
                    Provider.of<EnquiryProvider>(context, listen: false)
                        .updateEnquiry(enquiry.id, updatedEnquiry);
                  },
                ),
              ),

              SizedBox(height: 30.h),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _updateStatus('contacted'),
                      icon: Icon(FontAwesomeIcons.phone, size: 16.sp),
                      label: Text('Mark as Contacted'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.infoColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _updateStatus('converted'),
                      icon: Icon(FontAwesomeIcons.check, size: 16.sp),
                      label: Text('Mark as Converted'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.successColor,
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
    return '${date.day}/${date.month}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'assign':
        _showCounselorAssignmentDialog();
        break;
      case 'status':
        _showStatusUpdateDialog();
        break;
      case 'whatsapp':
        _sendWhatsAppMessage();
        break;
      case 'delete':
        _showDeleteConfirmationDialog();
        break;
    }
  }

  void _showCounselorAssignmentDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Assign Counselor'),
        content: Consumer<EnquiryProvider>(
          builder: (context, enquiryProvider, child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: enquiryProvider.counselors.map((counselor) {
                return ListTile(
                  title: Text(counselor),
                  onTap: () {
                    Navigator.pop(context);
                    Provider.of<EnquiryProvider>(context, listen: false)
                        .assignCounselor(enquiry.id, counselor, counselor);
                    setState(() {
                      enquiry = enquiry.copyWith(
                        assignedCounselorId: counselor,
                        assignedCounselorName: counselor,
                        isAutoAssigned: false,
                      );
                    });
                  },
                );
              }).toList(),
            );
          },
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

  void _showStatusUpdateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('Pending'),
              onTap: () {
                Navigator.pop(context);
                _updateStatus('pending');
              },
            ),
            ListTile(
              title: Text('Contacted'),
              onTap: () {
                Navigator.pop(context);
                _updateStatus('contacted');
              },
            ),
            ListTile(
              title: Text('Converted'),
              onTap: () {
                Navigator.pop(context);
                _updateStatus('converted');
              },
            ),
            ListTile(
              title: Text('Closed'),
              onTap: () {
                Navigator.pop(context);
                _updateStatus('closed');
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

  void _updateStatus(String status) {
    Provider.of<EnquiryProvider>(context, listen: false)
        .updateEnquiryStatus(enquiry.id, status);
    setState(() {
      enquiry = enquiry.copyWith(status: status);
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Status updated to $status'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  void _sendWhatsAppMessage() {
    // final message = 'Hello ${enquiry.name}, thank you for your enquiry about ${enquiry.enquiryType}. We will get back to you soon!';
    // In a real app, you would use url_launcher here
    // final url = 'https://wa.me/${enquiry.whatsappNumber.replaceAll('+', '')}?text=${Uri.encodeComponent(message)}';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('WhatsApp message prepared'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }

  void _showDeleteConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Enquiry'),
        content: Text('Are you sure you want to delete this enquiry? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<EnquiryProvider>(context, listen: false)
                  .deleteEnquiry(enquiry.id);
              Get.back();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Enquiry deleted successfully'),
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
