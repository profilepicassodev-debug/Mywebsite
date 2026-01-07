import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final RxBool _isLoading = false.obs;
  final RxBool _isSaving = false.obs;

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _dateOfBirthController;
  late TextEditingController _addressController;
  late TextEditingController _emergencyContactController;
  late TextEditingController _emergencyPhoneController;

  String? _selectedGender;
  DateTime? _selectedDateOfBirth;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final authController = Get.find<AuthController>();
    final user = authController.currentUser;
    
    _nameController = TextEditingController(text: user?.name ?? '');
    _emailController = TextEditingController(text: user?.email ?? '');
    _phoneController = TextEditingController(text: '');
    _dateOfBirthController = TextEditingController(text: '');
    _addressController = TextEditingController(text: '');
    _emergencyContactController = TextEditingController(text: '');
    _emergencyPhoneController = TextEditingController(text: '');
    
    _fetchMemberDetails();
  }

  Future<void> _fetchMemberDetails() async {
    _isLoading.value = true;
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      
      if (memberId == null) return;

      final memberData = await api.membersApi.getById(memberId);
      
      _phoneController.text = memberData['phone'] ?? memberData['phone_number'] ?? '';
      _addressController.text = memberData['address'] ?? '';
      _emergencyContactController.text = memberData['emergency_contact_name'] ?? '';
      _emergencyPhoneController.text = memberData['emergency_contact_phone'] ?? '';
      _selectedGender = memberData['gender'] ?? '';
      
      if (memberData['date_of_birth'] != null) {
        try {
          _selectedDateOfBirth = DateTime.parse(memberData['date_of_birth'].toString());
          _dateOfBirthController.text = DateFormat('MMM dd, yyyy').format(_selectedDateOfBirth!);
        } catch (e) {
          // Invalid date
        }
      }
    } catch (e) {
      print('Error fetching member details: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _selectDateOfBirth() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateOfBirth ?? DateTime.now().subtract(const Duration(days: 365 * 25)),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: NeonTheme.neonGreen,
              onPrimary: Colors.white,
              onSurface: Colors.white,
              surface: NeonTheme.bgCard,
            ),
            dialogBackgroundColor: NeonTheme.bgCard,
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null && picked != _selectedDateOfBirth) {
      setState(() {
        _selectedDateOfBirth = picked;
        _dateOfBirthController.text = DateFormat('MMM dd, yyyy').format(picked);
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    _isSaving.value = true;
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      
      if (memberId == null) {
        Get.snackbar('Error', 'Member ID not found');
        return;
      }

      final updateData = {
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'gender': _selectedGender,
        'date_of_birth': _selectedDateOfBirth?.toIso8601String(),
        'emergency_contact_name': _emergencyContactController.text.trim(),
        'emergency_contact_phone': _emergencyPhoneController.text.trim(),
      };

      await api.membersApi.update(memberId, updateData);
      
      Get.snackbar(
        'Success',
        'Profile updated successfully',
        snackPosition: SnackPosition.TOP,
        backgroundColor: NeonTheme.neonGreen,
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle_rounded, color: Colors.white),
        duration: const Duration(seconds: 2),
      );
      
      Get.back();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: NeonTheme.error,
        colorText: Colors.white,
      );
    } finally {
      _isSaving.value = false;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dateOfBirthController.dispose();
    _addressController.dispose();
    _emergencyContactController.dispose();
    _emergencyPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: NeonTheme.neonGreen),
          );
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Aesthetic Header - Full Width
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      NeonTheme.neonBlue.withOpacity(0.3),
                      NeonTheme.neonPurple.withOpacity(0.3),
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios_new, color: NeonTheme.textPrimary, size: 20.sp),
                      onPressed: () => Get.back(),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: NeonTheme.neonBlue.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Icon(
                        Icons.edit_rounded,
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
                            'EDIT PROFILE',
                            style: NeonTheme.headlineSmall.copyWith(
                              fontSize: 20.sp,
                              fontWeight: FontWeight.w900,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Update your personal information',
                            style: NeonTheme.bodySmall.copyWith(
                              fontSize: 12.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Obx(() => _isSaving.value
                        ? Padding(
                            padding: EdgeInsets.all(16.w),
                            child: SizedBox(
                              width: 24.w,
                              height: 24.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                              ),
                            ),
                          )
                        : TextButton(
                            onPressed: _saveProfile,
                            child: Text(
                              'Save',
                              style: NeonTheme.titleMedium.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w800,
                                color: NeonTheme.neonGreen,
                              ),
                            ),
                          )),
                  ],
                ),
              ),
            ),
            
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile Picture Section
                      Center(
                        child: Stack(
                          children: [
                            Container(
                              width: 120.w,
                              height: 120.w,
                              decoration: BoxDecoration(
                                color: NeonTheme.bgCard,
                                shape: BoxShape.circle,
                                border: Border.all(color: NeonTheme.neonGreen, width: 3),
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/images/man-training-gym.jpg',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(Icons.person_rounded, size: 60.sp, color: NeonTheme.neonGreen);
                                  },
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: EdgeInsets.all(8.w),
                                decoration: BoxDecoration(
                                  color: NeonTheme.neonGreen,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: NeonTheme.bgPrimary, width: 2),
                                ),
                                child: Icon(Icons.camera_alt_rounded, color: Colors.white, size: 20.sp),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Center(
                        child: TextButton(
                          onPressed: () {
                            Get.snackbar('Info', 'Photo upload coming soon');
                          },
                          child: Text(
                            'Change Photo',
                            style: NeonTheme.labelMedium.copyWith(
                              fontSize: 14.sp,
                              color: NeonTheme.neonGreen,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      
                      SizedBox(height: 32.h),
                      
                      // Personal Information
                      Text(
                        'Personal Information',
                        style: NeonTheme.headlineSmall.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      _buildTextField(_nameController, 'Full Name', Icons.person_rounded, validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      }),
                      SizedBox(height: 16.h),
                      _buildTextField(_emailController, 'Email', Icons.email_rounded, enabled: false),
                      SizedBox(height: 16.h),
                      _buildTextField(_phoneController, 'Phone Number', Icons.phone_rounded, keyboardType: TextInputType.phone),
                      SizedBox(height: 16.h),
                      _buildDateField(),
                      SizedBox(height: 16.h),
                      _buildGenderDropdown(),
                      SizedBox(height: 16.h),
                      _buildTextField(_addressController, 'Address', Icons.location_on_rounded, maxLines: 3),
                      
                      SizedBox(height: 32.h),
                      
                      // Emergency Contact
                      Text(
                        'Emergency Contact',
                        style: NeonTheme.headlineSmall.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      _buildTextField(_emergencyContactController, 'Contact Name', Icons.person_outline_rounded),
                      SizedBox(height: 16.h),
                      _buildTextField(_emergencyPhoneController, 'Contact Phone', Icons.phone_rounded, keyboardType: TextInputType.phone),
                      
                      SizedBox(height: 32.h),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool enabled = true, TextInputType? keyboardType, int maxLines = 1, String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: NeonTheme.textSecondary),
        prefixIcon: Icon(icon, color: enabled ? NeonTheme.neonGreen : NeonTheme.textTertiary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: NeonTheme.bgCardLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: NeonTheme.bgCardLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: NeonTheme.bgCardLight),
        ),
        filled: true,
        fillColor: enabled ? NeonTheme.bgCard : NeonTheme.bgCardLight,
      ),
    );
  }

  Widget _buildDateField() {
    return TextFormField(
      controller: _dateOfBirthController,
      readOnly: true,
      onTap: _selectDateOfBirth,
      style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textPrimary),
      decoration: InputDecoration(
        labelText: 'Date of Birth',
        labelStyle: TextStyle(color: NeonTheme.textSecondary),
        prefixIcon: Icon(Icons.calendar_today_rounded, color: NeonTheme.neonGreen),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: NeonTheme.bgCardLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: NeonTheme.bgCardLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2),
        ),
        filled: true,
        fillColor: NeonTheme.bgCard,
        suffixIcon: Icon(Icons.arrow_drop_down_rounded, color: NeonTheme.textSecondary),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedGender,
      style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textPrimary),
      decoration: InputDecoration(
        labelText: 'Gender',
        labelStyle: TextStyle(color: NeonTheme.textSecondary),
        prefixIcon: Icon(Icons.person_outline_rounded, color: NeonTheme.neonGreen),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: NeonTheme.bgCardLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: NeonTheme.bgCardLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2),
        ),
        filled: true,
        fillColor: NeonTheme.bgCard,
      ),
      dropdownColor: NeonTheme.bgCard,
      items: ['Male', 'Female', 'Other'].map((String gender) {
        return DropdownMenuItem<String>(
          value: gender.toLowerCase(),
          child: Text(gender, style: TextStyle(color: NeonTheme.textPrimary)),
        );
      }).toList(),
      onChanged: (String? newValue) {
        setState(() {
          _selectedGender = newValue;
        });
      },
    );
  }
}
