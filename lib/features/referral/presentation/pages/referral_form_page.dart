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

class ReferralFormPage extends StatefulWidget {
  const ReferralFormPage({super.key});

  @override
  State<ReferralFormPage> createState() => _ReferralFormPageState();
}

class _ReferralFormPageState extends State<ReferralFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _referrerNameController = TextEditingController();
  final _referrerPhoneController = TextEditingController();
  final _referrerEmailController = TextEditingController();
  final _referredNameController = TextEditingController();
  final _referredPhoneController = TextEditingController();
  final _referredEmailController = TextEditingController();
  final _notesController = TextEditingController();
  
  String _selectedStatus = 'pending';
  String _selectedReferralType = 'Member';

  @override
  void dispose() {
    _referrerNameController.dispose();
    _referrerPhoneController.dispose();
    _referrerEmailController.dispose();
    _referredNameController.dispose();
    _referredPhoneController.dispose();
    _referredEmailController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'New Referral',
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
                            FontAwesomeIcons.handshake,
                            color: Colors.white,
                            size: 24.sp,
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            'Referral Form',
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
                        'Record member referrals and track rewards',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30.h),

                // Referrer Information
                Text(
                  'Referrer Information',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                // Referrer Name
                TextFormField(
                  controller: _referrerNameController,
                  decoration: InputDecoration(
                    labelText: 'Referrer Name',
                    hintText: 'Enter referrer name',
                    prefixIcon: Icon(FontAwesomeIcons.user),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter referrer name';
                    }
                    if (value.length < 2) {
                      return 'Name must be at least 2 characters';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 16.h),

                // Referrer Phone
                TextFormField(
                  controller: _referrerPhoneController,
                  decoration: InputDecoration(
                    labelText: 'Referrer Phone',
                    hintText: 'Enter referrer phone number',
                    prefixIcon: Icon(FontAwesomeIcons.phone),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter referrer phone';
                    }
                    if (value.length < 10) {
                      return 'Phone must be at least 10 digits';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 16.h),

                // Referrer Email
                TextFormField(
                  controller: _referrerEmailController,
                  decoration: InputDecoration(
                    labelText: 'Referrer Email',
                    hintText: 'Enter referrer email',
                    prefixIcon: Icon(FontAwesomeIcons.envelope),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter referrer email';
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 30.h),

                // Referred Person Information
                Text(
                  'Referred Person Information',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                // Referred Name
                TextFormField(
                  controller: _referredNameController,
                  decoration: InputDecoration(
                    labelText: 'Referred Name',
                    hintText: 'Enter referred person name',
                    prefixIcon: Icon(FontAwesomeIcons.user),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter referred person name';
                    }
                    if (value.length < 2) {
                      return 'Name must be at least 2 characters';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 16.h),

                // Referred Phone
                TextFormField(
                  controller: _referredPhoneController,
                  decoration: InputDecoration(
                    labelText: 'Referred Phone',
                    hintText: 'Enter referred person phone',
                    prefixIcon: Icon(FontAwesomeIcons.phone),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter referred person phone';
                    }
                    if (value.length < 10) {
                      return 'Phone must be at least 10 digits';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 16.h),

                // Referred Email
                TextFormField(
                  controller: _referredEmailController,
                  decoration: InputDecoration(
                    labelText: 'Referred Email',
                    hintText: 'Enter referred person email',
                    prefixIcon: Icon(FontAwesomeIcons.envelope),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter referred person email';
                    }
                    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),

                SizedBox(height: 30.h),

                // Referral Details
                Text(
                  'Referral Details',
                  style: GoogleFonts.poppins(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                SizedBox(height: 16.h),

                // Referral Type
                DropdownButtonFormField<String>(
                  initialValue: _selectedReferralType,
                  decoration: InputDecoration(
                    labelText: 'Referral Type',
                    prefixIcon: Icon(FontAwesomeIcons.tag),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  items: [
                    'Member',
                    'Personal Training',
                    'Diet Consultation',
                    'Massage',
                    'Swimming',
                    'Other',
                  ].map((type) => DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedReferralType = value!;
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
                    'contacted',
                    'interested',
                    'signed_up',
                    'not_interested',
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

                // Notes
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Notes',
                    hintText: 'Enter referral notes...',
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
                      'Create Referral',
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
      final referral = ReferralModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        referrerName: _referrerNameController.text,
        referrerPhone: _referrerPhoneController.text,
        referrerEmail: _referrerEmailController.text,
        referredName: _referredNameController.text,
        referredPhone: _referredPhoneController.text,
        referredEmail: _referredEmailController.text,
        referralType: _selectedReferralType,
        status: _selectedStatus,
        notes: _notesController.text,
        rewardAmount: 0.0,
        rewardStatus: 'pending',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      Provider.of<ReferralProvider>(context, listen: false).addReferral(referral);
      
      Get.back();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Referral created successfully'),
          backgroundColor: AppTheme.successColor,
        ),
      );
    }
  }
}
