import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/signature_pad.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();
  
  // Controllers
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _occupationController = TextEditingController();
  final TextEditingController _instaIdController = TextEditingController();
  final TextEditingController _emergencyNameController = TextEditingController();
  final TextEditingController _emergencyContact1Controller = TextEditingController();
  final TextEditingController _emergencyRelation1Controller = TextEditingController();
  final TextEditingController _emergencyContact2Controller = TextEditingController();
  final TextEditingController _emergencyRelation2Controller = TextEditingController();
  final TextEditingController _physicianNameController = TextEditingController();
  final TextEditingController _physicianPhoneController = TextEditingController();
  final TextEditingController _reference1NameController = TextEditingController();
  final TextEditingController _reference1ContactController = TextEditingController();
  final TextEditingController _reference2NameController = TextEditingController();
  final TextEditingController _reference2ContactController = TextEditingController();

  // State
  DateTime? _dateOfBirth;
  DateTime? _anniversary;
  DateTime? _membershipFrom;
  DateTime? _membershipTo;
  String _maritalStatus = 'single';
  String _gender = 'male';
  File? _photo;
  bool _isLoading = false;
  bool _showTerms = false;
  
  // Signatures
  String? _memberSignature;
  String? _parentGuardianSignature;
  String? _counselorSignature;
  String? _frontDeskSignature;
  
  // Package Includes
  bool _packageGymActivity = false;
  bool _packageCrossFit = false;
  bool _packageKickBoxing = false;
  bool _packageSpeedLadder = false;
  
  // Interested In
  bool _interestedPT = false;
  bool _interestedMassage = false;
  bool _interestedNutricafe = false;
  bool _interestedSwimming = false;
  bool _interestedAerialYoga = false;
  
  // Terms
  bool _termsAccepted = false;
  bool _disclaimerAccepted = false;

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _photo = File(image.path);
      });
    }
  }

  Future<void> _pickDate(String field) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: NeonTheme.neonBlue,
              surface: NeonTheme.bgCard,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        switch (field) {
          case 'dob':
            _dateOfBirth = picked;
            break;
          case 'anniversary':
            _anniversary = picked;
            break;
          case 'membershipFrom':
            _membershipFrom = picked;
            break;
          case 'membershipTo':
            _membershipTo = picked;
            break;
        }
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select Date';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String _generateMembershipId() {
    final prefix = 'XL';
    final year = DateTime.now().year.toString().substring(2);
    final random = (DateTime.now().millisecondsSinceEpoch % 10000).toString().padLeft(4, '0');
    return '$prefix$year$random';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields'), backgroundColor: Colors.red),
      );
      return;
    }

    if (!_termsAccepted || !_disclaimerAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept terms and disclaimer'), backgroundColor: Colors.orange),
      );
      return;
    }
    
    // Validate required signatures
    if (_memberSignature == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Member signature is required'), backgroundColor: Colors.orange),
      );
      return;
    }
    
    if (_frontDeskSignature == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Front desk officer signature is required'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final membershipId = _generateMembershipId();
      final nameParts = _fullNameController.text.split(' ');
      
      final payload = {
        'membership_id': membershipId,
        'first_name': nameParts.first,
        'last_name': nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '',
        'full_name': _fullNameController.text,
        'email': _emailController.text,
        'phone': _mobileController.text.isNotEmpty ? _mobileController.text : _phoneController.text,
        'address': _addressController.text,
        'pin_code': _pinCodeController.text,
        'date_of_birth': _dateOfBirth?.toIso8601String(),
        'gender': _gender,
        'marital_status': _maritalStatus,
        'anniversary': _anniversary?.toIso8601String(),
        'occupation': _occupationController.text,
        'instagram_id': _instaIdController.text,
        'emergency_contact_name': _emergencyNameController.text,
        'emergency_contact_phone': _emergencyContact1Controller.text,
        'emergency_contact_relation': _emergencyRelation1Controller.text,
        'physician_name': _physicianNameController.text,
        'physician_phone': _physicianPhoneController.text,
        'membership_start': _membershipFrom?.toIso8601String(),
        'membership_end': _membershipTo?.toIso8601String(),
        'package_includes': {
          'gym_activity': _packageGymActivity,
          'crossfit_spinning': _packageCrossFit,
          'kickboxing': _packageKickBoxing,
          'speed_ladder': _packageSpeedLadder,
        },
        'interested_in': {
          'personal_training': _interestedPT,
          'massage_steam': _interestedMassage,
          'nutricafe': _interestedNutricafe,
          'swimming': _interestedSwimming,
          'aerial_yoga': _interestedAerialYoga,
        },
        'references': [
          {'name': _reference1NameController.text, 'contact': _reference1ContactController.text},
          {'name': _reference2NameController.text, 'contact': _reference2ContactController.text},
        ],
        'terms_accepted': _termsAccepted,
        'disclaimer_accepted': _disclaimerAccepted,
        'consent_accepted': _termsAccepted, // Mobile uses terms accepted as consent
        'declaration_accepted': _disclaimerAccepted, // Mobile uses disclaimer as declaration
        'status': 'active',
        
        // Medical History (empty defaults for mobile - can be filled later)
        'medical_history': {
          'exercised_before': null,
          'purpose_of_joining': null,
          'par_q': {
            'heart_condition': false,
            'chest_pain_activity': false,
            'chest_pain_past_month': false,
            'dizziness': false,
            'bone_joint_problem': false,
          },
          'health_history': {
            'heart_problems': false,
            'blood_pressure': false,
            'diabetes': false,
            'chronic_illness': false,
            'recent_surgery': false,
            'pregnancy': false,
            'thyroid': false,
            'pcod': false,
            'cholesterol': false,
            'hernia': false,
            'cancer': false,
            'corona': false,
          },
          'vaccination': {
            'first': false,
            'second': false,
            'booster': false,
          },
          'habits': null,
          'other_medical_conditions': null,
        },
        
        // Service-Specific Consents (based on interested_in selections)
        'service_consents': {
          'massage': {
            'accepted': _interestedMassage && _termsAccepted,
            'excluded_areas': null,
          },
          'personal_training': {
            'accepted': _interestedPT && _termsAccepted,
            'daily_training': false,
          },
          'swimming': {
            'accepted': _interestedSwimming && _termsAccepted,
            'skin_allergy': false,
          },
          'nutricafe': {
            'accepted': _interestedNutricafe && _termsAccepted,
          },
        },
        
        // Additional Details (empty defaults for mobile)
        'additional_details': {
          'service_details': null,
          'fees': {
            'amount': null,
            'paid_date': null,
          },
          'course': {
            'details': null,
            'receipt_number': null,
          },
          'balance': {
            'amount': null,
            'date': null,
          },
          'parent_guardian': {
            'name': null,
            'signature': _parentGuardianSignature != null ? await signatureToBase64(_parentGuardianSignature) : null,
          },
          'counselor': {
            'name': null,
            'signature': _counselorSignature != null ? await signatureToBase64(_counselorSignature) : null,
          },
          'front_desk_officer': {
            'name': null,
            'signature': _frontDeskSignature != null ? await signatureToBase64(_frontDeskSignature) : null,
          },
          'member_signature': _memberSignature != null ? await signatureToBase64(_memberSignature) : null,
        },
        
        // Store complete form data
        'registration_form_data': {
          'full_name': _fullNameController.text,
          'email': _emailController.text,
          'phone': _mobileController.text.isNotEmpty ? _mobileController.text : _phoneController.text,
          'address': _addressController.text,
          'pin_code': _pinCodeController.text,
          'date_of_birth': _dateOfBirth?.toIso8601String(),
          'gender': _gender,
          'marital_status': _maritalStatus,
          'membership_id': membershipId,
        },
        
        // Initialize new member checklist
        'new_member_checklist': [
          {'id': 'bc', 'label': 'BC (Body Composition)', 'completed': false},
          {'id': 'nutrition', 'label': 'Nutrition Counselling', 'completed': false},
          {'id': 'workout_card', 'label': 'Workout Card', 'completed': false},
          {'id': 'diet_plan', 'label': 'Diet Plan', 'completed': false},
        ],
        'join_date': _membershipFrom?.toIso8601String().split('T')[0] ?? DateTime.now().toIso8601String().split('T')[0],
        'registration_source': 'mobile',
      };

      await api.membersApi.create(payload);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Member registered successfully! ID: $membershipId'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
              decoration: BoxDecoration(
                color: NeonTheme.bgPrimary,
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: NeonTheme.neonGreen.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      Icons.app_registration_rounded,
                      color: NeonTheme.neonGreen,
                      size: 28.sp,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'MEMBERSHIP REGISTRATION',
                          style: NeonTheme.headlineSmall.copyWith(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w900,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Fill in the membership form',
                          style: NeonTheme.bodySmall.copyWith(
                            fontSize: 12.sp,
                            color: NeonTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, color: NeonTheme.neonGreen),
                  ),
                ],
              ),
            ),

            // Form
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  controller: _scrollController,
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                  children: [
                    // Form Header with Logo
                    _buildFormHeader(),
                    SizedBox(height: 20.h),

                    // Personal Information
                    _buildSectionCard(
                      title: 'Personal Information',
                      icon: Icons.person_rounded,
                      color: NeonTheme.neonBlue,
                      children: [
                        _buildTextField(
                          controller: _fullNameController,
                          label: 'Name in full',
                          hint: 'Enter full name',
                          required: true,
                          prefixIcon: Icons.person_outline_rounded,
                        ),
                        SizedBox(height: 12.h),
                        _buildTextField(
                          controller: _addressController,
                          label: 'Address',
                          hint: 'Enter complete address',
                          required: true,
                          maxLines: 2,
                          prefixIcon: Icons.location_on_outlined,
                        ),
                        SizedBox(height: 12.h),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _pinCodeController,
                                label: 'Pin Code',
                                hint: '416416',
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _buildTextField(
                                controller: _mobileController,
                                label: 'Mobile',
                                hint: 'Mobile number',
                                required: true,
                                keyboardType: TextInputType.phone,
                                prefixIcon: Icons.phone_android_rounded,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _phoneController,
                                label: 'Phone',
                                hint: 'Landline',
                                keyboardType: TextInputType.phone,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _buildTextField(
                                controller: _emailController,
                                label: 'Email',
                                hint: 'Email address',
                                keyboardType: TextInputType.emailAddress,
                                prefixIcon: Icons.email_outlined,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDateField(
                                label: 'Date of Birth',
                                value: _dateOfBirth,
                                onTap: () => _pickDate('dob'),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _buildTextField(
                                controller: _occupationController,
                                label: 'Occupation',
                                hint: 'Occupation',
                                prefixIcon: Icons.work_outline_rounded,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        _buildTextField(
                          controller: _instaIdController,
                          label: 'Instagram ID',
                          hint: '@username',
                          prefixIcon: Icons.camera_alt_outlined,
                        ),
                        SizedBox(height: 16.h),
                        _buildGenderSelector(),
                        SizedBox(height: 12.h),
                        _buildMaritalStatusSelector(),
                        if (_maritalStatus == 'married') ...[
                          SizedBox(height: 12.h),
                          _buildDateField(
                            label: 'Anniversary',
                            value: _anniversary,
                            onTap: () => _pickDate('anniversary'),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Photo Section
                    _buildPhotoSection(),
                    SizedBox(height: 16.h),

                    // Membership Duration
                    _buildSectionCard(
                      title: 'Membership Duration',
                      icon: Icons.calendar_month_rounded,
                      color: Colors.orange,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildDateField(
                                label: 'From',
                                value: _membershipFrom,
                                onTap: () => _pickDate('membershipFrom'),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              child: Text('to', style: TextStyle(fontSize: 14.sp, color: Colors.white, fontWeight: FontWeight.w500)),
                            ),
                            Expanded(
                              child: _buildDateField(
                                label: 'To',
                                value: _membershipTo,
                                onTap: () => _pickDate('membershipTo'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Emergency Contact
                    _buildSectionCard(
                      title: 'Emergency Contact',
                      icon: Icons.emergency_rounded,
                      color: Colors.red,
                      children: [
                        _buildTextField(
                          controller: _emergencyNameController,
                          label: 'Contact Name',
                          hint: 'Emergency contact name',
                          prefixIcon: Icons.person_outline_rounded,
                        ),
                        SizedBox(height: 12.h),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: _buildTextField(
                                controller: _emergencyContact1Controller,
                                label: 'Contact No.',
                                hint: 'Phone number',
                                keyboardType: TextInputType.phone,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _buildTextField(
                                controller: _emergencyRelation1Controller,
                                label: 'Relation',
                                hint: 'Relation',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Physician Details
                    _buildSectionCard(
                      title: "Physician's Details",
                      icon: Icons.medical_services_rounded,
                      color: Colors.green,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildTextField(
                                controller: _physicianNameController,
                                label: "Physician's Name",
                                hint: 'Doctor name',
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _buildTextField(
                                controller: _physicianPhoneController,
                                label: 'Phone No.',
                                hint: 'Phone number',
                                keyboardType: TextInputType.phone,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Package & Interests
                    _buildPackageInterestsSection(),
                    SizedBox(height: 16.h),

                    // References
                    _buildSectionCard(
                      title: 'Two References',
                      icon: Icons.people_rounded,
                      color: NeonTheme.neonBlue,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: _buildTextField(
                                controller: _reference1NameController,
                                label: '1. Name',
                                hint: 'Reference name',
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _buildTextField(
                                controller: _reference1ContactController,
                                label: 'Contact',
                                hint: 'Phone',
                                keyboardType: TextInputType.phone,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12.h),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: _buildTextField(
                                controller: _reference2NameController,
                                label: '2. Name',
                                hint: 'Reference name',
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _buildTextField(
                                controller: _reference2ContactController,
                                label: 'Contact',
                                hint: 'Phone',
                                keyboardType: TextInputType.phone,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),

                    // Terms & Conditions
                    _buildTermsSection(),
                    SizedBox(height: 24.h),

                    // Submit Button
                    _buildSubmitButton(),
                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormHeader() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: NeonTheme.bgCardLight, width: 1),
      ),
      child: Column(
        children: [
          // Title
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [NeonTheme.neonBlue, NeonTheme.neonBlue.withOpacity(0.8)],
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              'MEMBERSHIP FORM',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16.sp,
                letterSpacing: 1.2,
              ),
            ),
          ),
          SizedBox(height: 16.h),
          
          // Logo and Address
          Row(
            children: [
              // Logo
              Container(
                width: 70.w,
                height: 70.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                    return Container(
                      decoration: BoxDecoration(
                        color: NeonTheme.neonBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.fitness_center_rounded,
                        size: 36.sp,
                        color: NeonTheme.neonBlue,
                      ),
                    );
                  },
                ),
              ),
              SizedBox(width: 16.w),
              
              // Address
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TheXL Gym',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Kisan Chowk, Market Yard,\nSouth Shivaji Nagar 2,\nSangli 416 416',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: NeonTheme.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'thexlgym@gmail.com',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: NeonTheme.neonBlue,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: NeonTheme.bgCardLight, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(16.r),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20.sp, color: color),
                SizedBox(width: 10.w),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.sp,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          // Content
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    bool required = false,
    int maxLines = 1,
    TextInputType? keyboardType,
    IconData? prefixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: NeonTheme.textSecondary,
              ),
            ),
            if (required)
              Text(
                ' *',
                style: TextStyle(color: Colors.red, fontSize: 12.sp),
              ),
          ],
        ),
        SizedBox(height: 6.h),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500, color: NeonTheme.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: NeonTheme.textSecondary, fontSize: 13.sp),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, size: 20.sp, color: NeonTheme.textSecondary)
                : null,
            filled: true,
            fillColor: Colors.white.withOpacity(0.95),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: NeonTheme.neonBlue, width: 1.5),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          ),
          validator: required
              ? (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Required';
                  }
                  return null;
                }
              : null,
        ),
      ],
    );
  }

  Widget _buildDateField({
    required String label,
    DateTime? value,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: NeonTheme.textSecondary,
          ),
        ),
        SizedBox(height: 6.h),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.transparent),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today_rounded, size: 18.sp, color: NeonTheme.textSecondary),
                SizedBox(width: 10.w),
                Text(
                  _formatDate(value),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: value != null ? NeonTheme.textPrimary : NeonTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gender',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: NeonTheme.textSecondary,
          ),
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            _buildRadioOption('male', 'Male', _gender, (value) => setState(() => _gender = value!)),
            SizedBox(width: 24.w),
            _buildRadioOption('female', 'Female', _gender, (value) => setState(() => _gender = value!)),
          ],
        ),
      ],
    );
  }

  Widget _buildMaritalStatusSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Marital Status',
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: NeonTheme.textSecondary,
          ),
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            _buildRadioOption('married', 'Married', _maritalStatus, (value) => setState(() => _maritalStatus = value!)),
            SizedBox(width: 24.w),
            _buildRadioOption('single', 'Unmarried', _maritalStatus, (value) => setState(() => _maritalStatus = value!)),
          ],
        ),
      ],
    );
  }

  Widget _buildRadioOption(String value, String label, String groupValue, ValueChanged<String?> onChanged) {
    final isSelected = groupValue == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Row(
        children: [
          Container(
            width: 20.w,
            height: 20.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? NeonTheme.neonBlue : NeonTheme.textSecondary,
                width: 2,
              ),
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 10.w,
                      height: 10.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: NeonTheme.neonBlue,
                      ),
                    ),
                  )
                : null,
          ),
          SizedBox(width: 8.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected ? Colors.white : NeonTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoSection() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: NeonTheme.bgCard,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: NeonTheme.bgCardLight,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 80.w,
              height: 100.h,
              decoration: BoxDecoration(
                color: NeonTheme.bgCardLight,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: NeonTheme.bgCardLight, width: 1),
              ),
              child: _photo != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12.r),
                      child: Image.file(_photo!, fit: BoxFit.cover),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt_rounded, size: 28.sp, color: Colors.grey.shade400),
                        SizedBox(height: 4.h),
                        Text(
                          'PHOTO',
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Member Photo',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.sp,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Tap to capture or upload photo',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: NeonTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildPackageInterestsSection() {
    return Container(
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: NeonTheme.bgCardLight, width: 1),
      ),
      child: Column(
        children: [
          // Package Includes
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: NeonTheme.neonBlue.withOpacity(0.15),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(16.r),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.fitness_center_rounded, size: 20.sp, color: NeonTheme.neonBlue),
                    SizedBox(width: 10.w),
                    Text(
                      'Package Includes',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.sp,
                        color: NeonTheme.neonBlue,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                _buildCheckbox('Gym Activity', _packageGymActivity, (v) => setState(() => _packageGymActivity = v!)),
                _buildCheckbox('Cross fit, Spinning (SPIVI), Zumba', _packageCrossFit, (v) => setState(() => _packageCrossFit = v!)),
                _buildCheckbox('Kick boxing, kettle bell', _packageKickBoxing, (v) => setState(() => _packageKickBoxing = v!)),
                _buildCheckbox('Speed ladder Training, Power Yoga, Aerobics', _packageSpeedLadder, (v) => setState(() => _packageSpeedLadder = v!)),
              ],
            ),
          ),
          
          // Interested In
          Container(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.star_rounded, size: 20.sp, color: Colors.purple),
                    SizedBox(width: 10.w),
                    Text(
                      'Interested In',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.sp,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                _buildCheckbox('Personal Training', _interestedPT, (v) => setState(() => _interestedPT = v!)),
                _buildCheckbox('Massage and Steam', _interestedMassage, (v) => setState(() => _interestedMassage = v!)),
                _buildCheckbox('Nutricafe', _interestedNutricafe, (v) => setState(() => _interestedNutricafe = v!)),
                _buildCheckbox('Swimming', _interestedSwimming, (v) => setState(() => _interestedSwimming = v!)),
                _buildCheckbox('Aerial Yoga, Trampoline, Bosu Ball', _interestedAerialYoga, (v) => setState(() => _interestedAerialYoga = v!)),
              ],
            ),
          ),
          
          // Note
          Container(
            margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: Colors.amber.shade200),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 18.sp, color: Colors.amber.shade700),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    '*Other than gym Activity all exercises are group exercise & batch wise, so member need to book appointment prior.',
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.amber.shade800,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckbox(String label, bool value, ValueChanged<bool?> onChanged) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 6.h),
        child: Row(
          children: [
            Container(
              width: 22.w,
              height: 22.w,
              decoration: BoxDecoration(
                color: value ? NeonTheme.neonBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(
                  color: value ? NeonTheme.neonBlue : NeonTheme.textSecondary,
                  width: 1.5,
                ),
              ),
              child: value
                  ? Icon(Icons.check_rounded, size: 16.sp, color: Colors.black)
                  : null,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: value ? FontWeight.w600 : FontWeight.w400,
                  color: value ? Colors.white : NeonTheme.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTermsSection() {
    return Container(
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: NeonTheme.bgCardLight, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(16.r),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.description_rounded, size: 20.sp, color: Colors.indigo),
                    SizedBox(width: 10.w),
                    Text(
                      'Terms & Conditions',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.sp,
                        color: Colors.indigo,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () => setState(() => _showTerms = !_showTerms),
                  child: Text(
                    _showTerms ? 'Hide' : 'View',
                    style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          
          // Terms Content (Collapsible)
          if (_showTerms)
            Container(
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(12.w),
              height: 300.h,
              decoration: BoxDecoration(
                color: NeonTheme.bgCardLight,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: NeonTheme.bgCardLight),
              ),
              child: SingleChildScrollView(
                child: Text(
                  '''GENERAL TERMS AND CONDITIONS FOR ADMISSION IN THE CLUB:

1. Rights of Admission Reserved.
2. The XL gym is open to members of all communities irrespective of their caste or creed.
3. All fees will be received strictly in advance at the time of admission.
4. G.S.T. will be charged as applicable.
5. Fees once paid will not be refunded under any circumstances/ Force majeure, termination.
6. Members shall use the equipment/facilities with due care and caution and keep the same in its proper place after use. Any loses or damage to the equipment resulting from careless handling will have to compensate the losses to the concerned member/s.
7. Members are not allowed to exchange their mobile no's with staff, if anyone exchanged responsibility is their own management will be not responsible of future consequences.
8. Equipment's installed at the XL gym are of high quality and are manufactured & supplied by agencies from outside India. Therefore, servicing & maintenance duration may be affected due to supply of spares/customs clearance etc.
9. Members shall avail the facilities at their own risk and liability and the XL gym will not be liable for any loss or damage arising from the same.
10. All the ancillary non-paid services being used by a member is at his/her own risk.
11. Valuables/electronic gadgets/belongings brought and given by the members to keep in the locker for safe custody will be accepted strictly at the concerned members' risk.
12. Medical checkups are advisable from time to time - a no objection certificate from your physician is mandatory at the time of joining.
13. During the program, regular medical check-ups are recommended at member's own cost.
14. Members enrolling by not disclosing a history of previous illness/ ailments/ operations do so at their own risk.
15. Any ailment occurring during the period of membership has to be reported to the XL gym immediately.
16. Extension of the program is not permissible if the member is absent, except for medical condition with proper documentation.
17. Names of members in arrears of fees will be struck off from the register.
18. If any member is enrolling for three time continuously, after 3rd membership he will not be considered as an old member.
19. Members can claim any data/C.C.T.V. footage from the XL gym after making legal compliance.
20. The XL gym has the right to enforce rules and regulations from time to time.
21. Space available for usage may be increased/decreased as per circumstances.
22. Time available for usage/training can be increased/decreased as per circumstances.
23. If any member commits breach of any terms the club shall have the right to terminate the membership without refunding paid fees.
24. Dress Code: Ladies: Slacks/Tights and T-shirts. Gents: Track suits/Shorts and T-shirts.
25. Outside footwear will not be allowed in the gym.
26. Members are requested to carry their own towel and drinking water.
27. Results of various training programs vary from person to person and are not guaranteed.
28. Admission fees of a member will be valid only for 3 months after the expiry of membership.
29. If any accidental injury or death occurs club will not be responsible nor liable to pay any compensation.
30. No extra facilities will be provided to any specific member/s other than enrolled.
31. During power cut or load shedding, the XL gym is not bound to provide alternative source of power.
32. Members should maintain complete silence in the Gym premises.
33. If any member wants to transfer their membership, transfer charges of RS 2899/- apply.
34. Use of mobile phone inside Gym hall is strictly prohibited.
35. Members carrying out their own workout pattern do so at their own risk.
36. The XL gym can contact members for any kind of promotion/offer/scheme even after membership ceases.
37. In event of any dispute Sangli court shall have exclusive jurisdiction.
38. The XL gym will take photos and videos without individual consent for promotion purpose.
39. Members shall be bound to take personal data within one month after membership expires.
40. Membership is valid only after signing disclaimer form/s.
41. The XL gym information(data) is on digital format so if any loss of information occurs due to technical problem; the club won't be responsible.
42. It is responsibility of the member to collect the proper physical payment receipt.
43. Music & T.V. rights reserved to administration.
44. The member will not provoke any staff to give him services for which he has not paid.
45. Members are not allowed to bring any person who is not a member on the gym floor.
46. Members are not allowed to bring any child or animal/bird etc. in the club.''',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: NeonTheme.textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          
          // Disclaimer Section
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w),
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_rounded, size: 18.sp, color: Colors.red.shade700),
                    SizedBox(width: 8.w),
                    Text(
                      'DISCLAIMER',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.sp,
                        color: Colors.red.shade700,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  'I fully understand and acknowledge that (a) exercising includes activities which may be strenuous and are subjective to risk of serious injury, disability, and death; (b) these risks may result not only from my actions, inactions, or negligence, but also the actions of others, or conditions or equipment used; and (c) there may be other risks not known to me. I assume all foregoing risks and accept personal responsibility for the damages following such injury, disability, or death. I release and waive of any claim whatsoever against The XL Gym or any of their agents or employees.\n\nI hereby represent I am in good physical condition and have no disability, impairment or ailment preventing me from engaging in active or passive exercise.',
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: Colors.red.shade900,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          
          // Checkboxes
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                _buildTermsCheckbox(
                  'I have carefully read and accept all terms and conditions',
                  _termsAccepted,
                  (v) => setState(() => _termsAccepted = v!),
                ),
                SizedBox(height: 8.h),
                _buildTermsCheckbox(
                  'I accept and acknowledge all disclaimers mentioned above',
                  _disclaimerAccepted,
                  (v) => setState(() => _disclaimerAccepted = v!),
                ),
              ],
            ),
          ),
          
          // Signature Section
          Container(
            margin: EdgeInsets.all(16.w),
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: NeonTheme.bgCard,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: NeonTheme.bgCardLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Signatures',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 16.h),
                
                // Member Signature
                _buildSignatureField(
                  'Member Signature *',
                  _memberSignature,
                  (path) => setState(() => _memberSignature = path),
                ),
                SizedBox(height: 16.h),
                
                // Parent/Guardian Signature (Optional)
                _buildSignatureField(
                  'Parent/Guardian Signature (if applicable)',
                  _parentGuardianSignature,
                  (path) => setState(() => _parentGuardianSignature = path),
                  required: false,
                ),
                SizedBox(height: 16.h),
                
                // Counselor Signature (Optional)
                _buildSignatureField(
                  'Counselor Signature (if applicable)',
                  _counselorSignature,
                  (path) => setState(() => _counselorSignature = path),
                  required: false,
                ),
                SizedBox(height: 16.h),
                
                // Front Desk Officer Signature
                _buildSignatureField(
                  'Front Desk Officer Signature *',
                  _frontDeskSignature,
                  (path) => setState(() => _frontDeskSignature = path),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSignatureField(String label, String? signaturePath, Function(String?) onChanged, {bool required = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            if (required)
              Text(
                ' *',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: Colors.red,
                ),
              ),
          ],
        ),
        SizedBox(height: 8.h),
        SignaturePad(
          width: MediaQuery.of(context).size.width - 64.w,
          height: 150.h,
          backgroundColor: Colors.white,
          penColor: Colors.black,
          strokeWidth: 2.0,
          initialSignaturePath: signaturePath,
          onSignatureChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildTermsCheckbox(String label, bool value, ValueChanged<bool?> onChanged) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: value ? NeonTheme.neonBlue.withOpacity(0.15) : NeonTheme.bgCardLight,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: value ? NeonTheme.neonBlue : NeonTheme.bgCardLight,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 22.w,
              height: 22.w,
              decoration: BoxDecoration(
                color: value ? NeonTheme.neonBlue : Colors.transparent,
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(
                  color: value ? NeonTheme.neonBlue : NeonTheme.textSecondary,
                  width: 1.5,
                ),
              ),
              child: value
                  ? Icon(Icons.check_rounded, size: 16.sp, color: Colors.black)
                  : null,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: value ? FontWeight.w600 : FontWeight.w400,
                  color: value ? Colors.white : NeonTheme.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    final isEnabled = _termsAccepted && _disclaimerAccepted;
    
    return GestureDetector(
      onTap: isEnabled && !_isLoading ? _submit : null,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          gradient: isEnabled
              ? LinearGradient(
                  colors: [NeonTheme.neonBlue, NeonTheme.neonBlue.withOpacity(0.8)],
                )
              : null,
          color: isEnabled ? null : NeonTheme.bgCardLight,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isLoading)
              SizedBox(
                width: 20.w,
                height: 20.w,
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            else
              Icon(
                Icons.person_add_rounded,
                color: isEnabled ? Colors.white : Colors.grey,
                size: 22.sp,
              ),
            SizedBox(width: 12.w),
            Text(
              _isLoading ? 'Registering...' : 'Register Member',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: isEnabled ? Colors.white : Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _addressController.dispose();
    _pinCodeController.dispose();
    _phoneController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _occupationController.dispose();
    _instaIdController.dispose();
    _emergencyNameController.dispose();
    _emergencyContact1Controller.dispose();
    _emergencyRelation1Controller.dispose();
    _emergencyContact2Controller.dispose();
    _emergencyRelation2Controller.dispose();
    _physicianNameController.dispose();
    _physicianPhoneController.dispose();
    _reference1NameController.dispose();
    _reference1ContactController.dispose();
    _reference2NameController.dispose();
    _reference2ContactController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
