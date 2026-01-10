import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';
import 'package:get/get.dart';

class OfficialEnquiryFormPage extends StatefulWidget {
  const OfficialEnquiryFormPage({super.key});

  @override
  State<OfficialEnquiryFormPage> createState() => _OfficialEnquiryFormPageState();
}

class _OfficialEnquiryFormPageState extends State<OfficialEnquiryFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  // Controllers - Personal Info
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _middleNameController = TextEditingController();
  final TextEditingController _surnameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _occupationController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _bmiController = TextEditingController();
  
  // Controllers - Workout History
  final TextEditingController _monthsNotWorkedOutController = TextEditingController();
  final TextEditingController _currentClubNameController = TextEditingController();
  final TextEditingController _otherFitnessGoalController = TextEditingController();
  
  // Controllers - Source
  final TextEditingController _telemarketingController = TextEditingController();
  final TextEditingController _referredByMemberController = TextEditingController();
  final TextEditingController _referredByStaffController = TextEditingController();
  final TextEditingController _otherSourceController = TextEditingController();
  
  // Controllers - Medical
  final TextEditingController _medicationsController = TextEditingController();
  final TextEditingController _ailmentsController = TextEditingController();
  final TextEditingController _attendantNameController = TextEditingController();

  // State
  DateTime? _dateOfBirth;
  String _maritalStatus = 'single';
  String _gender = 'male';
  String _workoutFrequency = 'no_workout';
  String _currentMemberStatus = 'no';
  bool _isLoading = false;
  bool _consentGiven = false;

  // Fitness Goals
  Map<String, bool> _fitnessGoals = {
    'gainMuscle': false,
    'toneUp': false,
    'improveFitness': false,
    'loseWeight': false,
  };

  // Source
  Map<String, bool> _source = {
    'newspaper': false,
    'hoarding': false,
    'online': false,
    'googleSearch': false,
    'telemarketing': false,
    'referredByMember': false,
    'referredByStaff': false,
    'other': false,
  };

  void _calculateBMI() {
    final height = double.tryParse(_heightController.text);
    final weight = double.tryParse(_weightController.text);
    if (height != null && weight != null && height > 0) {
      final heightM = height / 100;
      final bmi = weight / (heightM * heightM);
      _bmiController.text = bmi.toStringAsFixed(1);
    }
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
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
      setState(() => _dateOfBirth = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields'), backgroundColor: Colors.red),
      );
      return;
    }

    if (!_consentGiven) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the consent to proceed'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final fullName = '${_firstNameController.text} ${_middleNameController.text} ${_surnameController.text}'.trim();
      
      final payload = {
        'name': fullName,
        'first_name': _firstNameController.text,
        'middle_name': _middleNameController.text,
        'surname': _surnameController.text,
        'email': _emailController.text,
        'phone': _contactController.text,
        'address': _addressController.text,
        'pin_code': _pinCodeController.text,
        'date_of_birth': _dateOfBirth?.toIso8601String(),
        'occupation': _occupationController.text,
        'gender': _gender,
        'marital_status': _maritalStatus,
        'height': double.tryParse(_heightController.text),
        'weight': double.tryParse(_weightController.text),
        'bmi': double.tryParse(_bmiController.text),
        'workout_frequency': _workoutFrequency,
        'months_not_worked_out': int.tryParse(_monthsNotWorkedOutController.text),
        'current_member_status': _currentMemberStatus,
        'current_club_name': _currentClubNameController.text,
        'fitness_goals': _fitnessGoals,
        'other_fitness_goal': _otherFitnessGoalController.text,
        'enquiry_source': _source,
        'telemarketing_details': _telemarketingController.text,
        'referred_by_member': _referredByMemberController.text,
        'referred_by_staff': _referredByStaffController.text,
        'other_source_details': _otherSourceController.text,
        'medications': _medicationsController.text,
        'ailments': _ailmentsController.text,
        'consent_given': _consentGiven,
        'attendant_name': _attendantNameController.text,
        'type': 'walkin',
        'enquiry_type': 'walkin',
        'status': 'new',
        'source': 'in_person',
        'priority': 'medium',
      };

      await api.enquiriesApi.create(payload);
      
      if (mounted) {
        Get.snackbar('Success', 'Enquiry submitted successfully!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        Get.snackbar('Error', 'Failed to submit enquiry: ${e.toString()}');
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
            _buildHeader(),
            
            // Form
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  controller: _scrollController,
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                  children: [
                    _buildFormHeader(),
                    SizedBox(height: 20.h),
                    _buildPersonalInfoSection(),
                    SizedBox(height: 16.h),
                    _buildWorkoutHistorySection(),
                    SizedBox(height: 16.h),
                    _buildFitnessGoalsSection(),
                    SizedBox(height: 16.h),
                    _buildSourceSection(),
                    SizedBox(height: 16.h),
                    _buildMedicalInfoSection(),
                    SizedBox(height: 16.h),
                    _buildConsentSection(),
                    SizedBox(height: 24.h),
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

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgPrimary,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: NeonTheme.neonBlue.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.description_rounded,
              color: NeonTheme.neonBlue,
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
                  'OFFICIAL ENQUIRY FORM',
                  style: NeonTheme.headlineSmall.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Complete the enquiry form',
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
            icon: Icon(Icons.close_rounded, color: NeonTheme.neonBlue),
          ),
        ],
      ),
    );
  }

  Widget _buildOldHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        border: Border(bottom: BorderSide(color: NeonTheme.bgCardLight, width: 1)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
            padding: EdgeInsets.zero,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Enquiry Form',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18.sp,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Official XL Gym Enquiry Form',
                  style: TextStyle(
                    color: NeonTheme.textSecondary,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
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
              'ENQUIRY FORM',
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
              Container(
                width: 60.w,
                height: 60.w,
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
                        size: 30.sp,
                        color: NeonTheme.neonBlue,
                      ),
                    );
                  },
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'The XL Gym',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Kisan Chowk, Market Yard,\nSangli 416 416',
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: NeonTheme.textSecondary,
                      ),
                    ),
                    Text(
                      'thexlgym@gmail.com',
                      style: TextStyle(
                        fontSize: 10.sp,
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
    VoidCallback? onEditingComplete,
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
              Text(' *', style: TextStyle(color: Colors.red, fontSize: 12.sp)),
          ],
        ),
        SizedBox(height: 6.h),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          onEditingComplete: onEditingComplete,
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
              ? (value) => (value == null || value.trim().isEmpty) ? 'Required' : null
              : null,
        ),
      ],
    );
  }

  Widget _buildPersonalInfoSection() {
    return _buildSectionCard(
      title: 'Personal Information',
      icon: Icons.person_rounded,
      color: NeonTheme.neonBlue,
      children: [
        Row(
          children: [
            Expanded(child: _buildTextField(controller: _firstNameController, label: 'First Name', required: true)),
            SizedBox(width: 8.w),
            Expanded(child: _buildTextField(controller: _middleNameController, label: 'Middle Name')),
            SizedBox(width: 8.w),
            Expanded(child: _buildTextField(controller: _surnameController, label: 'Surname', required: true)),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(flex: 3, child: _buildTextField(controller: _addressController, label: 'Address')),
            SizedBox(width: 8.w),
            Expanded(child: _buildTextField(controller: _pinCodeController, label: 'Pin', keyboardType: TextInputType.number)),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: _contactController, 
                label: 'Contact', 
                required: true,
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_rounded,
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _buildTextField(
                controller: _emailController, 
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_rounded,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Date of Birth', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary)),
                  SizedBox(height: 6.h),
                  GestureDetector(
                    onTap: _pickDate,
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
                            _dateOfBirth != null ? DateFormat('dd/MM/yyyy').format(_dateOfBirth!) : 'Select',
                            style: TextStyle(fontSize: 14.sp, color: _dateOfBirth != null ? NeonTheme.textPrimary : NeonTheme.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(child: _buildTextField(controller: _occupationController, label: 'Occupation')),
          ],
        ),
        SizedBox(height: 16.h),
        _buildGenderMaritalRow(),
        SizedBox(height: 12.h),
        _buildBMIRow(),
      ],
    );
  }

  Widget _buildGenderMaritalRow() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Marital Status', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary)),
              SizedBox(height: 8.h),
              Row(
                children: [
                  _buildRadio('Married', 'married', _maritalStatus, (v) => setState(() => _maritalStatus = v)),
                  SizedBox(width: 16.w),
                  _buildRadio('Unmarried', 'single', _maritalStatus, (v) => setState(() => _maritalStatus = v)),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Gender', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary)),
              SizedBox(height: 8.h),
              Row(
                children: [
                  _buildRadio('Male', 'male', _gender, (v) => setState(() => _gender = v)),
                  SizedBox(width: 16.w),
                  _buildRadio('Female', 'female', _gender, (v) => setState(() => _gender = v)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRadio(String label, String value, String groupValue, Function(String) onChanged) {
    final isSelected = groupValue == value;
    return GestureDetector(
      onTap: () => onChanged(value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18.w,
            height: 18.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: isSelected ? NeonTheme.neonBlue : NeonTheme.textSecondary, width: 2),
            ),
            child: isSelected
                ? Center(child: Container(width: 8.w, height: 8.w, decoration: BoxDecoration(shape: BoxShape.circle, color: NeonTheme.neonBlue)))
                : null,
          ),
          SizedBox(width: 6.w),
          Text(label, style: TextStyle(fontSize: 12.sp, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildBMIRow() {
    return Row(
      children: [
        Expanded(
          child: _buildTextField(
            controller: _heightController, 
            label: 'Height (cm)', 
            keyboardType: TextInputType.number,
            onEditingComplete: _calculateBMI,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: _buildTextField(
            controller: _weightController, 
            label: 'Weight (kg)', 
            keyboardType: TextInputType.number,
            onEditingComplete: _calculateBMI,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('BMI', style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary)),
              SizedBox(height: 6.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  _bmiController.text.isNotEmpty ? _bmiController.text : 'Auto',
                  style: TextStyle(fontSize: 14.sp, color: NeonTheme.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutHistorySection() {
    return _buildSectionCard(
      title: 'Workout History',
      icon: Icons.fitness_center_rounded,
      color: Colors.green,
      children: [
        Text('• How often do you workout?', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white)),
        SizedBox(height: 8.h),
        _buildRadio('1-3 days per week', 'one_to_three', _workoutFrequency, (v) => setState(() => _workoutFrequency = v)),
        SizedBox(height: 6.h),
        _buildRadio('More than 3 days per week', 'more_than_three', _workoutFrequency, (v) => setState(() => _workoutFrequency = v)),
        SizedBox(height: 6.h),
        Row(
          children: [
            _buildRadio('No workout from last', 'no_workout', _workoutFrequency, (v) => setState(() => _workoutFrequency = v)),
            SizedBox(width: 8.w),
            SizedBox(
              width: 60.w,
              child: TextFormField(
                controller: _monthsNotWorkedOutController,
                enabled: _workoutFrequency == 'no_workout',
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 12.sp),
                decoration: InputDecoration(
                  hintText: 'months',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Text('• Currently, are you a member of any health club?', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white)),
        SizedBox(height: 8.h),
        _buildRadio('No, but I plan to join soon', 'no', _currentMemberStatus, (v) => setState(() => _currentMemberStatus = v)),
        SizedBox(height: 6.h),
        Row(
          children: [
            _buildRadio('Yes, member of', 'yes', _currentMemberStatus, (v) => setState(() => _currentMemberStatus = v)),
            SizedBox(width: 8.w),
            Expanded(
              child: TextFormField(
                controller: _currentClubNameController,
                enabled: _currentMemberStatus == 'yes',
                style: TextStyle(fontSize: 12.sp),
                decoration: InputDecoration(
                  hintText: 'Club name',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFitnessGoalsSection() {
    return _buildSectionCard(
      title: 'Fitness Goals',
      icon: Icons.track_changes_rounded,
      color: Colors.purple,
      children: [
        Text('• What is your prime fitness goal?', style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white)),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 16.w,
          runSpacing: 8.h,
          children: [
            _buildCheckbox('Gain muscle', _fitnessGoals['gainMuscle']!, (v) => setState(() => _fitnessGoals['gainMuscle'] = v)),
            _buildCheckbox('Tone up', _fitnessGoals['toneUp']!, (v) => setState(() => _fitnessGoals['toneUp'] = v)),
            _buildCheckbox('Improve fitness', _fitnessGoals['improveFitness']!, (v) => setState(() => _fitnessGoals['improveFitness'] = v)),
            _buildCheckbox('Lose weight', _fitnessGoals['loseWeight']!, (v) => setState(() => _fitnessGoals['loseWeight'] = v)),
          ],
        ),
        SizedBox(height: 8.h),
        _buildTextField(controller: _otherFitnessGoalController, label: 'Any other fitness goal'),
      ],
    );
  }

  Widget _buildCheckbox(String label, bool value, Function(bool) onChanged) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20.w,
            height: 20.w,
            decoration: BoxDecoration(
              color: value ? NeonTheme.neonBlue : Colors.transparent,
              borderRadius: BorderRadius.circular(4.r),
              border: Border.all(color: value ? NeonTheme.neonBlue : NeonTheme.textSecondary, width: 1.5),
            ),
            child: value ? Icon(Icons.check_rounded, size: 14.sp, color: Colors.black) : null,
          ),
          SizedBox(width: 6.w),
          Text(label, style: TextStyle(fontSize: 12.sp, fontWeight: value ? FontWeight.w600 : FontWeight.w400, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildSourceSection() {
    return _buildSectionCard(
      title: 'How did you know about us?',
      icon: Icons.campaign_rounded,
      color: Colors.orange,
      children: [
        Wrap(
          spacing: 12.w,
          runSpacing: 8.h,
          children: [
            _buildCheckbox('Newspaper', _source['newspaper']!, (v) => setState(() => _source['newspaper'] = v)),
            _buildCheckbox('Hoarding', _source['hoarding']!, (v) => setState(() => _source['hoarding'] = v)),
            _buildCheckbox('Online', _source['online']!, (v) => setState(() => _source['online'] = v)),
            _buildCheckbox('Google', _source['googleSearch']!, (v) => setState(() => _source['googleSearch'] = v)),
          ],
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            _buildCheckbox('Tele-marketing', _source['telemarketing']!, (v) => setState(() => _source['telemarketing'] = v)),
            SizedBox(width: 8.w),
            Expanded(
              child: TextFormField(
                controller: _telemarketingController,
                enabled: _source['telemarketing']!,
                style: TextStyle(fontSize: 12.sp),
                decoration: InputDecoration(
                  hintText: 'Details',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            _buildCheckbox('Referred by Member', _source['referredByMember']!, (v) => setState(() => _source['referredByMember'] = v)),
            SizedBox(width: 8.w),
            Expanded(
              child: TextFormField(
                controller: _referredByMemberController,
                enabled: _source['referredByMember']!,
                style: TextStyle(fontSize: 12.sp),
                decoration: InputDecoration(
                  hintText: 'Member name',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            _buildCheckbox('Referred by Staff', _source['referredByStaff']!, (v) => setState(() => _source['referredByStaff'] = v)),
            SizedBox(width: 8.w),
            Expanded(
              child: TextFormField(
                controller: _referredByStaffController,
                enabled: _source['referredByStaff']!,
                style: TextStyle(fontSize: 12.sp),
                decoration: InputDecoration(
                  hintText: 'Staff name',
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMedicalInfoSection() {
    return _buildSectionCard(
      title: 'Medical Information',
      icon: Icons.medical_services_rounded,
      color: Colors.red,
      children: [
        _buildTextField(
          controller: _medicationsController, 
          label: 'Are you taking any medications or drugs?', 
          hint: 'List medication, dose and reason',
          maxLines: 2,
        ),
        SizedBox(height: 12.h),
        _buildTextField(
          controller: _ailmentsController, 
          label: 'Any other ailments?', 
          hint: 'Please specify',
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildConsentSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.neonBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: NeonTheme.neonBlue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'The aforesaid information is true and correct. I allow you to contact me by email, SMS, calls or through any other means for any promotion, offer, scheme and service.',
            style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary),
          ),
          SizedBox(height: 12.h),
          GestureDetector(
            onTap: () => setState(() => _consentGiven = !_consentGiven),
            child: Row(
              children: [
                Container(
                  width: 24.w,
                  height: 24.w,
                  decoration: BoxDecoration(
                    color: _consentGiven ? NeonTheme.neonBlue : Colors.transparent,
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(color: _consentGiven ? NeonTheme.neonBlue : NeonTheme.textSecondary, width: 2),
                  ),
                  child: _consentGiven ? Icon(Icons.check_rounded, size: 18.sp, color: Colors.black) : null,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'I agree to the above statement',
                    style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          _buildTextField(controller: _attendantNameController, label: "Attendant's Name"),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    final isEnabled = _consentGiven;
    
    return GestureDetector(
      onTap: isEnabled && !_isLoading ? _submit : null,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          gradient: isEnabled
              ? LinearGradient(colors: [NeonTheme.neonBlue, NeonTheme.neonBlue.withOpacity(0.8)])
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
                child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            else
              Icon(Icons.send_rounded, color: isEnabled ? Colors.white : Colors.grey, size: 22.sp),
            SizedBox(width: 12.w),
            Text(
              _isLoading ? 'Submitting...' : 'Submit Enquiry',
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
    _firstNameController.dispose();
    _middleNameController.dispose();
    _surnameController.dispose();
    _addressController.dispose();
    _pinCodeController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _occupationController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _bmiController.dispose();
    _monthsNotWorkedOutController.dispose();
    _currentClubNameController.dispose();
    _otherFitnessGoalController.dispose();
    _telemarketingController.dispose();
    _referredByMemberController.dispose();
    _referredByStaffController.dispose();
    _otherSourceController.dispose();
    _medicationsController.dispose();
    _ailmentsController.dispose();
    _attendantNameController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
