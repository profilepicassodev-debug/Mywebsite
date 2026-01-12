import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class PTManagerProfilePage extends StatefulWidget {
  const PTManagerProfilePage({super.key});

  @override
  State<PTManagerProfilePage> createState() => _PTManagerProfilePageState();
}

class _PTManagerProfilePageState extends State<PTManagerProfilePage> {
  final RxBool _isLoading = true.obs;
  final RxBool _isSaving = false.obs;
  final RxBool _isEditing = false.obs;
  
  final Map<String, dynamic> _profile = {
    'name': '',
    'email': '',
    'phone': '',
    'specialization': '',
    'experience': '',
    'certifications': '',
    'bio': '',
  };

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _specializationController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _certificationsController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _specializationController.dispose();
    _experienceController.dispose();
    _certificationsController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _fetchProfile() async {
    _isLoading.value = true;
    try {
      final response = await api.ptManagerApi.getProfile();
      final profileData = response is Map ? response : {};
      
      _profile['name'] = profileData['name'] ?? '';
      _profile['email'] = profileData['email'] ?? '';
      _profile['phone'] = profileData['phone'] ?? '';
      _profile['specialization'] = profileData['specialization'] ?? '';
      _profile['experience'] = profileData['experience'] ?? '';
      _profile['certifications'] = profileData['certifications'] ?? '';
      _profile['bio'] = profileData['bio'] ?? '';

      // Update controllers
      final authController = Get.find<AuthController>();
      final user = authController.currentUser;
      
      _nameController.text = _profile['name'] ?? user?.name ?? '';
      _emailController.text = _profile['email'] ?? user?.email ?? '';
      _phoneController.text = _profile['phone'] ?? '';
      _specializationController.text = _profile['specialization'] ?? '';
      _experienceController.text = _profile['experience'] ?? '';
      _certificationsController.text = _profile['certifications'] ?? '';
      _bioController.text = _profile['bio'] ?? '';
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch profile: ${e.toString()}');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _saveProfile() async {
    _isSaving.value = true;
    try {
      await api.ptManagerApi.updateProfile({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'specialization': _specializationController.text.trim(),
        'experience': _experienceController.text.trim(),
        'certifications': _certificationsController.text.trim(),
        'bio': _bioController.text.trim(),
      });
      
      Get.snackbar(
        'Success',
        'Profile updated successfully',
        backgroundColor: NeonTheme.neonGreen,
        colorText: Colors.black,
      );
      
      _isEditing.value = false;
      _fetchProfile();
    } catch (e) {
      Get.snackbar('Error', 'Failed to update profile: ${e.toString()}');
    } finally {
      _isSaving.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 24.sp),
          onPressed: () => Get.back(),
        ),
        title: Text('My Profile', style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.bold)),
        actions: [
          Obx(() => _isEditing.value
              ? TextButton(
                  onPressed: _isSaving.value ? null : () {
                    _isEditing.value = false;
                    _fetchProfile();
                  },
                  child: Text('Cancel', style: TextStyle(color: Colors.white, fontSize: 14.sp)),
                )
              : IconButton(
                  icon: Icon(Icons.edit_rounded, color: Colors.white, size: 22.sp),
                  onPressed: () => _isEditing.value = true,
                )),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          if (_isLoading.value) {
            return Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple));
          }

          return RefreshIndicator(
            onRefresh: _fetchProfile,
            color: NeonTheme.neonPurple,
            backgroundColor: NeonTheme.bgCard,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Profile Header
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.all(20.w),
                    child: PremiumCard(
                      padding: EdgeInsets.all(24.w),
                      borderRadius: 20.0,
                      accentColor: NeonTheme.neonPurple,
                      child: Column(
                        children: [
                          Container(
                            width: 100.w,
                            height: 100.w,
                            decoration: BoxDecoration(
                              color: NeonTheme.neonPurple.withOpacity(0.2),
                              shape: BoxShape.circle,
                              border: Border.all(color: NeonTheme.neonPurple, width: 3),
                            ),
                            child: Icon(Icons.person_rounded, size: 50.sp, color: NeonTheme.neonPurple),
                          ),
                          SizedBox(height: 16.h),
                          Obx(() => Text(
                            _nameController.text.isNotEmpty ? _nameController.text : 'PT Manager',
                            style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold, color: Colors.white),
                          )),
                          SizedBox(height: 4.h),
                          Obx(() => Text(
                            _specializationController.text.isNotEmpty ? _specializationController.text : 'PT Manager',
                            style: TextStyle(fontSize: 14.sp, color: NeonTheme.textSecondary),
                          )),
                        ],
                      ),
                    ),
                  ),
                ),
                // Profile Fields
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildField('Name', _nameController, enabled: _isEditing.value),
                      SizedBox(height: 12.h),
                      _buildField('Email', _emailController, enabled: _isEditing.value, keyboardType: TextInputType.emailAddress),
                      SizedBox(height: 12.h),
                      _buildField('Phone', _phoneController, enabled: _isEditing.value, keyboardType: TextInputType.phone),
                      SizedBox(height: 12.h),
                      _buildField('Specialization', _specializationController, enabled: _isEditing.value),
                      SizedBox(height: 12.h),
                      _buildField('Experience', _experienceController, enabled: _isEditing.value),
                      SizedBox(height: 12.h),
                      _buildField('Certifications', _certificationsController, enabled: _isEditing.value),
                      SizedBox(height: 12.h),
                      PremiumCard(
                        padding: EdgeInsets.all(16.w),
                        borderRadius: 15.0,
                        accentColor: NeonTheme.neonPurple,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bio',
                              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: NeonTheme.textSecondary),
                            ),
                            SizedBox(height: 8.h),
                            Obx(() => _isEditing.value
                                ? TextField(
                                    controller: _bioController,
                                    maxLines: 4,
                                    style: TextStyle(color: Colors.white, fontSize: 14.sp),
                                    decoration: InputDecoration(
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
                                        borderSide: BorderSide(color: NeonTheme.neonPurple, width: 2),
                                      ),
                                      filled: true,
                                      fillColor: NeonTheme.bgCardLight,
                                    ),
                                  )
                                : Text(
                                    _bioController.text.isNotEmpty ? _bioController.text : 'No bio available',
                                    style: TextStyle(fontSize: 14.sp, color: Colors.white),
                                  )),
                          ],
                        ),
                      ),
                      SizedBox(height: 24.h),
                      Obx(() => _isEditing.value
                          ? SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isSaving.value ? null : _saveProfile,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: NeonTheme.neonGreen,
                                  foregroundColor: Colors.black,
                                  padding: EdgeInsets.symmetric(vertical: 16.h),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                                ),
                                child: Text(
                                  _isSaving.value ? 'Saving...' : 'Save Changes',
                                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                                ),
                              ),
                            )
                          : SizedBox()),
                      SizedBox(height: 40.h),
                    ]),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, {bool enabled = false, TextInputType? keyboardType}) {
    return PremiumCard(
      padding: EdgeInsets.all(16.w),
      borderRadius: 15.0,
      accentColor: NeonTheme.neonPurple,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold, color: NeonTheme.textSecondary),
          ),
          SizedBox(height: 8.h),
          enabled
              ? TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  style: TextStyle(color: Colors.white, fontSize: 14.sp),
                  decoration: InputDecoration(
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
                      borderSide: BorderSide(color: NeonTheme.neonPurple, width: 2),
                    ),
                    filled: true,
                    fillColor: NeonTheme.bgCardLight,
                  ),
                )
              : Text(
                  controller.text.isNotEmpty ? controller.text : 'N/A',
                  style: TextStyle(fontSize: 14.sp, color: Colors.white, fontWeight: FontWeight.w500),
                ),
        ],
      ),
    );
  }
}
