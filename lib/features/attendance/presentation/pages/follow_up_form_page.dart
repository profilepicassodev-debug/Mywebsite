import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/providers/follow_up_provider.dart';
import '../../../../core/providers/attendance_provider.dart';
import '../../../../core/models/follow_up_model.dart';
import '../../../../core/models/attendance_model.dart';

class FollowUpFormPage extends StatefulWidget {
  final AttendanceModel? member;

  const FollowUpFormPage({super.key, this.member});

  @override
  State<FollowUpFormPage> createState() => _FollowUpFormPageState();
}

class _FollowUpFormPageState extends State<FollowUpFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  final _commentsController = TextEditingController();
  
  String? _selectedMemberId;
  String _selectedType = 'Phone Call';
  String _selectedStatus = 'pending';
  String _selectedOutcome = 'Contacted';
  DateTime _selectedDate = DateTime.now();
  DateTime? _promisedRejoinDate;

  @override
  void initState() {
    super.initState();
    if (widget.member != null) {
      _selectedMemberId = widget.member!.memberId;
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _commentsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'New Follow-up',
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
                            FontAwesomeIcons.phone,
                            color: Colors.white,
                            size: 24.sp,
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            'Follow-up Form',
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
                        'Record follow-up details for absent members',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30.h),

                // Member Selection
                DropdownButtonFormField<String>(
                  initialValue: _selectedMemberId,
                  decoration: InputDecoration(
                    labelText: 'Select Member',
                    prefixIcon: Icon(FontAwesomeIcons.user),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  items: Provider.of<AttendanceProvider>(context).absentMembers.map((member) {
                    return DropdownMenuItem<String>(
                      value: member.memberId,
                      child: Text('${member.memberName ?? 'Unknown'} (${member.membershipId ?? 'N/A'})'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedMemberId = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a member';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 16.h),

                // Follow-up Type
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration: InputDecoration(
                    labelText: 'Follow-up Type',
                    prefixIcon: Icon(FontAwesomeIcons.list),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  items: [
                    'Phone Call',
                    'WhatsApp',
                    'Email',
                    'SMS',
                    'Visit',
                    'Other',
                  ].map((type) => DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedType = value!;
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
                    'completed',
                    'failed',
                    'rescheduled',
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

                // Outcome
                DropdownButtonFormField<String>(
                  initialValue: _selectedOutcome,
                  decoration: InputDecoration(
                    labelText: 'Outcome',
                    prefixIcon: Icon(FontAwesomeIcons.flag),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  items: [
                    'Contacted',
                    'No Answer',
                    'Busy',
                    'Wrong Number',
                    'Not Interested',
                    'Will Return',
                    'Other',
                  ].map((outcome) => DropdownMenuItem<String>(
                    value: outcome,
                    child: Text(outcome),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedOutcome = value!;
                    });
                  },
                ),

                SizedBox(height: 16.h),

                // Date
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (date != null) {
                      setState(() {
                        _selectedDate = date;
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
                          'Date: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                          style: GoogleFonts.poppins(fontSize: 16.sp),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16.h),

                // Promised Rejoin Date
                InkWell(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 7)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                    );
                    if (date != null) {
                      setState(() {
                        _promisedRejoinDate = date;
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
                          _promisedRejoinDate != null
                              ? 'Promised Return: ${_promisedRejoinDate!.day}/${_promisedRejoinDate!.month}/${_promisedRejoinDate!.year}'
                              : 'Promised Return Date (Optional)',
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
                    hintText: 'Enter follow-up notes...',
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
    if (_formKey.currentState?.validate() ?? false) {
      final member = Provider.of<AttendanceProvider>(context, listen: false)
          .absentMembers
          .firstWhere((m) => m.memberId == _selectedMemberId);

      final followUp = FollowUpModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        memberId: _selectedMemberId!,
        memberName: member.memberName ?? 'Unknown',
        membershipId: member.membershipId ?? '',
        type: _selectedType,
        status: _selectedStatus,
        outcome: _selectedOutcome,
        notes: _notesController.text,
        comments: _commentsController.text,
        date: _selectedDate,
        promisedRejoinDate: _promisedRejoinDate,
        assignedCounselor: member.assignedCounselor ?? 'Unknown',
        counselorName: member.assignedCounselor ?? 'Unknown',
        createdAt: DateTime.now(),
      );

      Provider.of<FollowUpProvider>(context, listen: false).createFollowUp(followUp);
      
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
