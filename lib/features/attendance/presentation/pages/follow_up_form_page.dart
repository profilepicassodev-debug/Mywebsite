import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/follow_up_provider.dart';
import '../../../../core/models/follow_up_model.dart';
import '../../../../core/models/attendance_model.dart';

class FollowUpFormPage extends StatefulWidget {
  final AttendanceModel? member;

  const FollowUpFormPage({super.key, this.member});

  @override
  State<FollowUpFormPage> createState() => _FollowUpFormPageState();
}

class _FollowUpFormPageState extends State<FollowUpFormPage> {
  final _formKey = GlobalKey<FormBuilderState>();
  String? _selectedMemberId;
  String? _selectedCounselorId;
  String? _selectedCallingNumber;
  DateTime? _promisedRejoinDate;

  @override
  void initState() {
    super.initState();
    if (widget.member != null) {
      _selectedMemberId = widget.member!.memberId;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(
          'Create Follow-up',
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
                            FontAwesomeIcons.phone,
                            color: Colors.white,
                            size: 24.sp,
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            'Follow-up Call',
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
                        'Schedule a follow-up call for absent member',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30.h),

                // Member Selection
                Text(
                  'Member Selection',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                Consumer<FollowUpProvider>(
                  builder: (context, followUpProvider, child) {
                    return FormBuilderDropdown<String>(
                      name: 'memberId',
                      initialValue: _selectedMemberId,
                      decoration: InputDecoration(
                        labelText: 'Select Member',
                        prefixIcon: Icon(FontAwesomeIcons.user),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      items: followUpProvider.membersAbsentForThreeDays.map((member) {
                        return DropdownMenuItem(
                          value: member.memberId,
                          child: Text('${member.memberName} (${member.membershipId})'),
                        );
                      }).toList(),
                      validator: FormBuilderValidators.required(),
                      onChanged: (value) {
                        setState(() {
                          _selectedMemberId = value;
                        });
                      },
                    );
                  },
                ),

                SizedBox(height: 30.h),

                // Counselor Assignment
                Text(
                  'Counselor Assignment',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                Consumer<FollowUpProvider>(
                  builder: (context, followUpProvider, child) {
                    return FormBuilderDropdown<String>(
                      name: 'counselorId',
                      decoration: InputDecoration(
                        labelText: 'Select Counselor',
                        prefixIcon: Icon(FontAwesomeIcons.userTie),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      items: followUpProvider.counselors.asMap().entries.map((entry) {
                        return DropdownMenuItem(
                          value: entry.key.toString(),
                          child: Text(entry.value),
                        );
                      }).toList(),
                      validator: FormBuilderValidators.required(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCounselorId = value;
                        });
                      },
                    );
                  },
                ),

                SizedBox(height: 30.h),

                // Calling Number
                Text(
                  'Calling Number',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                Consumer<FollowUpProvider>(
                  builder: (context, followUpProvider, child) {
                    return FormBuilderDropdown<String>(
                      name: 'callingNumber',
                      decoration: InputDecoration(
                        labelText: 'Select Calling Number',
                        prefixIcon: Icon(FontAwesomeIcons.phone),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      items: followUpProvider.callingNumbers.map((number) {
                        return DropdownMenuItem(
                          value: number,
                          child: Text(number),
                        );
                      }).toList(),
                      validator: FormBuilderValidators.required(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCallingNumber = value;
                        });
                      },
                    );
                  },
                ),

                SizedBox(height: 30.h),

                // Follow-up Date
                Text(
                  'Follow-up Details',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                FormBuilderDateTimePicker(
                  name: 'followUpDate',
                  decoration: InputDecoration(
                    labelText: 'Follow-up Date',
                    prefixIcon: Icon(FontAwesomeIcons.calendar),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  validator: FormBuilderValidators.required(),
                  initialValue: DateTime.now().add(const Duration(days: 1)),
                ),

                SizedBox(height: 16.h),

                FormBuilderDateTimePicker(
                  name: 'promisedRejoinDate',
                  decoration: InputDecoration(
                    labelText: 'Promised Rejoin Date (Optional)',
                    prefixIcon: Icon(FontAwesomeIcons.calendarCheck),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _promisedRejoinDate = value;
                    });
                  },
                ),

                SizedBox(height: 30.h),

                // Comments
                Text(
                  'Comments',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                FormBuilderTextField(
                  name: 'comments',
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Add comments or notes',
                    hintText: 'Enter any additional notes...',
                    prefixIcon: Icon(FontAwesomeIcons.comment),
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
                      'Create Follow-up',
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
      
      // Get member details
      final followUpProvider = Provider.of<FollowUpProvider>(context, listen: false);
      final member = followUpProvider.membersAbsentForThreeDays.firstWhere(
        (m) => m.memberId == formData['memberId'],
      );
      
      final counselorName = followUpProvider.counselors[int.parse(formData['counselorId'])];
      
      final followUp = FollowUpModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        memberId: formData['memberId'],
        memberName: member.memberName,
        counselorId: formData['counselorId'],
        counselorName: counselorName,
        callingNumber: formData['callingNumber'],
        followUpDate: formData['followUpDate'],
        status: 'pending',
        comments: formData['comments'],
        promisedRejoinDate: formData['promisedRejoinDate'],
        createdAt: DateTime.now(),
      );

      followUpProvider.createFollowUp(followUp);
      
      Get.back();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Follow-up created successfully'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }
}
