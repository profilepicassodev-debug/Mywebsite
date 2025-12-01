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

class MembershipFreezeFormPage extends StatefulWidget {
  const MembershipFreezeFormPage({super.key});

  @override
  State<MembershipFreezeFormPage> createState() => _MembershipFreezeFormPageState();
}

class _MembershipFreezeFormPageState extends State<MembershipFreezeFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _memberNameController = TextEditingController();
  final _memberIdController = TextEditingController();
  final _reasonController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _selectedReason = 'Medical';
  String _selectedStatus = 'pending';
  DateTime _freezeStartDate = DateTime.now();
  DateTime _freezeEndDate = DateTime.now().add(const Duration(days: 30));

  @override
  void dispose() {
    _memberNameController.dispose();
    _memberIdController.dispose();
    _reasonController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'New Freeze Request',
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
          TextButton(
            onPressed: _submitForm,
            child: Text(
              'Save',
              style: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryColor,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 80.h),
          child: Form(
            key: _formKey,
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
                          Icon(
                            FontAwesomeIcons.pause,
                            color: Colors.white,
                            size: 24.sp,
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            'Membership Freeze',
                            style: GoogleFonts.poppins(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Request membership freeze for members',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30.h),

                // Member Information
                Text(
                  'Member Information',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                // Member Name
                TextFormField(
                  controller: _memberNameController,
                  decoration: InputDecoration(
                    labelText: 'Member Name',
                    hintText: 'Enter member name',
                    prefixIcon: Icon(FontAwesomeIcons.user),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter member name';
                    }
                    if (value.length < 2) {
                      return 'Name must be at least 2 characters';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 16.h),

                // Member ID
                TextFormField(
                  controller: _memberIdController,
                  decoration: InputDecoration(
                    labelText: 'Member ID',
                    hintText: 'Enter member ID',
                    prefixIcon: Icon(FontAwesomeIcons.idCard),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter member ID';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 30.h),

                // Freeze Details
                Text(
                  'Freeze Details',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                // Reason
                DropdownButtonFormField<String>(
                  initialValue: _selectedReason,
                  decoration: InputDecoration(
                    labelText: 'Reason',
                    prefixIcon: Icon(FontAwesomeIcons.triangleExclamation),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  items: [
                    'Medical',
                    'Travel',
                    'Personal',
                    'Financial',
                    'Work',
                    'Other',
                  ].map((reason) => DropdownMenuItem<String>(
                    value: reason,
                    child: Text(reason),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedReason = value!;
                    });
                  },
                ),

                SizedBox(height: 16.h),

                // Status
                DropdownButtonFormField<String>(
                  initialValue: _selectedStatus,
                  decoration: InputDecoration(
                    labelText: 'Status',
                    prefixIcon: Icon(FontAwesomeIcons.circleCheck),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  items: [
                    'pending',
                    'approved',
                    'rejected',
                    'active',
                    'expired',
                  ].map((status) => DropdownMenuItem<String>(
                    value: status,
                    child: Text(status.toUpperCase()),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedStatus = value!;
                    });
                  },
                ),

                SizedBox(height: 16.h),

                // Freeze Start Date
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _freezeStartDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() {
                        _freezeStartDate = date;
                      });
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        Icon(FontAwesomeIcons.calendar, color: Colors.grey.shade600),
                        SizedBox(width: 12.w),
                        Text(
                          'Start Date: ${_freezeStartDate.day}/${_freezeStartDate.month}/${_freezeStartDate.year}',
                          style: GoogleFonts.poppins(fontSize: 16.sp),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16.h),

                // Freeze End Date
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _freezeEndDate,
                      firstDate: _freezeStartDate,
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() {
                        _freezeEndDate = date;
                      });
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        Icon(FontAwesomeIcons.calendarCheck, color: Colors.grey.shade600),
                        SizedBox(width: 12.w),
                        Text(
                          'End Date: ${_freezeEndDate.day}/${_freezeEndDate.month}/${_freezeEndDate.year}',
                          style: GoogleFonts.poppins(fontSize: 16.sp),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16.h),

                // Notes
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Notes',
                    hintText: 'Enter freeze request notes...',
                    prefixIcon: Icon(FontAwesomeIcons.noteSticky),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),

                SizedBox(height: 30.h),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      'Create Freeze Request',
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 30.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState?.validate() ?? false) {
      final freezeRequest = MembershipFreezeModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        memberName: _memberNameController.text,
        memberId: _memberIdController.text,
        membershipId: _memberIdController.text, // Using memberId as membershipId for now
        reason: _selectedReason,
        status: _selectedStatus,
        startDate: _freezeStartDate,
        endDate: _freezeEndDate,
        comments: _notesController.text,
        createdAt: DateTime.now(),
        freezeDurationDays: _freezeEndDate.difference(_freezeStartDate).inDays,
      );

      Provider.of<MembershipFreezeProvider>(context, listen: false).createFreezeRequest(freezeRequest);
      
      Get.back();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Freeze request created successfully'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }
}
