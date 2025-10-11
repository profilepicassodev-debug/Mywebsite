import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/membership_freeze_provider.dart';
import '../../../../core/models/membership_freeze_model.dart';

class MembershipFreezeFormPage extends StatefulWidget {
  const MembershipFreezeFormPage({super.key});

  @override
  State<MembershipFreezeFormPage> createState() => _MembershipFreezeFormPageState();
}

class _MembershipFreezeFormPageState extends State<MembershipFreezeFormPage> {
  final _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Freeze Membership',
          style: GoogleFonts.poppins(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _submitForm,
            child: Text(
              'Submit',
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
          padding: EdgeInsets.all(20.w),
          child: FormBuilder(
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
                        color: AppTheme.primaryColor.withOpacity(0.3),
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
                            'Membership Freeze Request',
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
                        'Request to temporarily freeze your membership',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Colors.white.withOpacity(0.9),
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

                FormBuilderTextField(
                  name: 'memberName',
                  decoration: InputDecoration(
                    labelText: 'Member Name',
                    hintText: 'Enter your full name',
                    prefixIcon: Icon(FontAwesomeIcons.user),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    FormBuilderValidators.minLength(2),
                  ]),
                ),

                SizedBox(height: 16.h),

                FormBuilderTextField(
                  name: 'membershipId',
                  decoration: InputDecoration(
                    labelText: 'Membership ID',
                    hintText: 'Enter your membership ID',
                    prefixIcon: Icon(FontAwesomeIcons.idCard),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  validator: FormBuilderValidators.compose([
                    FormBuilderValidators.required(),
                    FormBuilderValidators.minLength(2),
                  ]),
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

                Consumer<MembershipFreezeProvider>(
                  builder: (context, freezeProvider, child) {
                    return FormBuilderDropdown<String>(
                      name: 'reason',
                      decoration: InputDecoration(
                        labelText: 'Reason for Freeze',
                        prefixIcon: Icon(FontAwesomeIcons.list),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      items: freezeProvider.freezeReasons.map((reason) {
                        return DropdownMenuItem(
                          value: reason,
                          child: Text(reason),
                        );
                      }).toList(),
                      validator: FormBuilderValidators.required(),
                    );
                  },
                ),

                SizedBox(height: 16.h),

                FormBuilderTextField(
                  name: 'description',
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Description (Optional)',
                    hintText: 'Provide additional details...',
                    prefixIcon: Icon(FontAwesomeIcons.comment),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),

                SizedBox(height: 30.h),

                // Freeze Period
                Text(
                  'Freeze Period',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                FormBuilderDateTimePicker(
                  name: 'startDate',
                  decoration: InputDecoration(
                    labelText: 'Start Date',
                    prefixIcon: Icon(FontAwesomeIcons.calendar),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  validator: FormBuilderValidators.required(),
                  initialValue: DateTime.now(),
                ),

                SizedBox(height: 16.h),

                FormBuilderDateTimePicker(
                  name: 'endDate',
                  decoration: InputDecoration(
                    labelText: 'End Date',
                    prefixIcon: Icon(FontAwesomeIcons.calendarCheck),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  validator: FormBuilderValidators.required(),
                  initialValue: DateTime.now().add(const Duration(days: 30)),
                ),

                SizedBox(height: 30.h),

                // Document Upload
                Text(
                  'Document Upload',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        FontAwesomeIcons.fileUpload,
                        size: 48.sp,
                        color: AppTheme.primaryColor,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'Upload Supporting Document',
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Upload medical certificate, travel documents, or other supporting documents',
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          color: AppTheme.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16.h),
                      ElevatedButton.icon(
                        onPressed: () {
                          // Implement file picker
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('File upload functionality will be implemented'),
                              backgroundColor: AppTheme.infoColor,
                            ),
                          );
                        },
                        icon: Icon(FontAwesomeIcons.upload, size: 16.sp),
                        label: Text('Choose File'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30.h),

                // Terms and Conditions
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundColor,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Terms and Conditions',
                        style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        '• Membership freeze is subject to approval\n'
                        '• Freeze period cannot exceed 3 months\n'
                        '• Membership will be extended by the freeze duration\n'
                        '• Supporting documents may be required\n'
                        '• Freeze requests are processed within 24-48 hours',
                        style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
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
                      'Submit Freeze Request',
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
    if (_formKey.currentState?.saveAndValidate() ?? false) {
      final formData = _formKey.currentState!.value;
      
      final startDate = formData['startDate'] as DateTime;
      final endDate = formData['endDate'] as DateTime;
      final freezeDurationDays = endDate.difference(startDate).inDays;
      
      final freezeRequest = MembershipFreezeModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        memberId: DateTime.now().millisecondsSinceEpoch.toString(),
        memberName: formData['memberName'],
        membershipId: formData['membershipId'],
        reason: formData['reason'],
        description: formData['description'],
        startDate: startDate,
        endDate: endDate,
        status: 'pending',
        createdAt: DateTime.now(),
        freezeDurationDays: freezeDurationDays,
      );

      Provider.of<MembershipFreezeProvider>(context, listen: false).createFreezeRequest(freezeRequest);
      
      Get.back();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Freeze request submitted successfully'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }
}
