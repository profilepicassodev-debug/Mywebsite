import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class TherapistProfilesPage extends StatefulWidget {
  const TherapistProfilesPage({super.key});

  @override
  State<TherapistProfilesPage> createState() => _TherapistProfilesPageState();
}

class _TherapistProfilesPageState extends State<TherapistProfilesPage> {
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _therapists = [];
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _specializationController = TextEditingController();
  final _experienceController = TextEditingController();
  final _morningStartController = TextEditingController(text: '07:00');
  final _morningEndController = TextEditingController(text: '12:00');
  final _eveningStartController = TextEditingController(text: '17:00');
  final _eveningEndController = TextEditingController(text: '21:00');

  @override
  void initState() {
    super.initState();
    _fetchTherapists();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _specializationController.dispose();
    _experienceController.dispose();
    _morningStartController.dispose();
    _morningEndController.dispose();
    _eveningStartController.dispose();
    _eveningEndController.dispose();
    super.dispose();
  }

  Future<void> _fetchTherapists() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching therapists...');
      // Backend: GET /pt_manager/massage_therapists
      final response = await api.ApiService().get('/pt_manager/massage_therapists');
      final data = api.ApiService().handleResponse(response);
      print('✅ Therapists response: ${data.runtimeType}');
      
      List<Map<String, dynamic>> therapistsList = [];
      if (data is List) {
        therapistsList = (data as List).map<Map<String, dynamic>>((e) => e as Map<String, dynamic>).toList();
      } else if (data is Map) {
        final dataMap = data as Map<String, dynamic>;
        final listData = dataMap['data'];
        if (listData is List) {
          therapistsList = (listData as List).map<Map<String, dynamic>>((e) => e as Map<String, dynamic>).toList();
        }
      }
      
      print('✅ Found ${therapistsList.length} therapists');
      setState(() {
        _therapists = therapistsList;
        _loading = false;
      });
    } catch (e) {
      print('❌ Error fetching therapists: $e');
      Get.snackbar('Error', 'Failed to fetch therapists: ${e.toString()}');
      setState(() => _loading = false);
    }
  }

  Future<void> _createTherapist() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await api.ApiService().post(
        // Backend: POST /pt_manager/massage_therapists
        '/pt_manager/massage_therapists',
        body: {
          'name': _nameController.text,
          'phone': _phoneController.text,
          'email': _emailController.text,
          'specialization': _specializationController.text,
          'experience': _experienceController.text,
          'shift_timings': {
            'morning': {'start': _morningStartController.text, 'end': _morningEndController.text},
            'evening': {'start': _eveningStartController.text, 'end': _eveningEndController.text},
          },
        },
      );

      Get.snackbar('Success', 'Therapist added successfully!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
      setState(() {
        _showForm = false;
        _nameController.clear();
        _phoneController.clear();
        _emailController.clear();
        _specializationController.clear();
        _experienceController.clear();
        _morningStartController.text = '07:00';
        _morningEndController.text = '12:00';
        _eveningStartController.text = '17:00';
        _eveningEndController.text = '21:00';
      });
      _fetchTherapists();
    } catch (e) {
      Get.snackbar('Error', 'Failed to add therapist: ${e.toString()}');
    }
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: NeonTheme.textSecondary),
          prefixIcon: Icon(icon, color: NeonTheme.textSecondary),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.r),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white.withOpacity(0.95),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonPink,
        child: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.white),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPink))
            : RefreshIndicator(
                onRefresh: _fetchTherapists,
                color: NeonTheme.neonPink,
                backgroundColor: NeonTheme.bgCard,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Aesthetic Header - Full Width (Member Design System Style)
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.neonPink.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.medical_services_rounded,
                                color: NeonTheme.neonPink,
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
                                    'THERAPIST PROFILES',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage therapist profiles',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Add Therapist Form
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonPink,
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Add Therapist', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                                  SizedBox(height: 20.h),
                                  _buildFormField(
                                    controller: _nameController,
                                    label: 'Name *',
                                    icon: Icons.person_rounded,
                                    validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                                  ),
                                  _buildFormField(
                                    controller: _phoneController,
                                    label: 'Phone *',
                                    icon: Icons.phone_rounded,
                                    keyboardType: TextInputType.phone,
                                    validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                                  ),
                                  _buildFormField(
                                    controller: _emailController,
                                    label: 'Email',
                                    icon: Icons.email_rounded,
                                    keyboardType: TextInputType.emailAddress,
                                  ),
                                  _buildFormField(
                                    controller: _specializationController,
                                    label: 'Specialization',
                                    icon: Icons.medical_services_rounded,
                                  ),
                                  _buildFormField(
                                    controller: _experienceController,
                                    label: 'Experience',
                                    icon: Icons.work_rounded,
                                    keyboardType: TextInputType.number,
                                  ),
                                  SizedBox(height: 8.h),
                                  Text('Shift Timings', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700, color: Colors.white)),
                                  SizedBox(height: 12.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildFormField(
                                          controller: _morningStartController,
                                          label: 'Morning Start',
                                          icon: Icons.wb_sunny_rounded,
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      Expanded(
                                        child: _buildFormField(
                                          controller: _morningEndController,
                                          label: 'Morning End',
                                          icon: Icons.wb_sunny_rounded,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildFormField(
                                          controller: _eveningStartController,
                                          label: 'Evening Start',
                                          icon: Icons.nightlight_rounded,
                                        ),
                                      ),
                                      SizedBox(width: 8.w),
                                      Expanded(
                                        child: _buildFormField(
                                          controller: _eveningEndController,
                                          label: 'Evening End',
                                          icon: Icons.nightlight_rounded,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 20.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: _createTherapist,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: NeonTheme.neonPink,
                                            foregroundColor: Colors.white,
                                            padding: EdgeInsets.symmetric(vertical: 14.h),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                          ),
                                          child: Text('Add Therapist', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                      SizedBox(width: 12.w),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () => setState(() => _showForm = false),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: NeonTheme.bgCardLight,
                                            foregroundColor: Colors.white,
                                            padding: EdgeInsets.symmetric(vertical: 14.h),
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                          ),
                                          child: Text('Cancel', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                        ),
                      ),
                    ),
                    // Therapists Section Header
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: Text(
                          'THERAPISTS',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Therapists List
                    ...(_therapists.isEmpty
                        ? [
                            SliverFillRemaining(
                              child: Center(
                                child: Padding(
                                  padding: EdgeInsets.all(40.w),
                                  child: PremiumCard(
                                    padding: EdgeInsets.all(40.w),
                                    borderRadius: 20.0,
                                    accentColor: NeonTheme.neonPink,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.medical_services_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                        SizedBox(height: 20.h),
                                        Text(
                                          'No therapists found',
                                          style: TextStyle(
                                            fontSize: 18.sp,
                                            fontWeight: FontWeight.w700,
                                            color: NeonTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ]
                        : [
                            SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final therapist = _therapists[index];
                                  final name = therapist['name'] ?? 'Unknown';
                                  final specialization = therapist['specialization'] ?? 'N/A';
                                  final phone = therapist['phone'] ?? '';
                                  final subtitle = specialization + (phone.isNotEmpty ? ' • $phone' : '');
                                  
                                  return Padding(
                                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                    child: PremiumListCard(
                                      title: name,
                                      subtitle: subtitle,
                                      leadingIcon: Icons.medical_services_rounded,
                                      accentColor: NeonTheme.neonPink,
                                      padding: EdgeInsets.all(20.w),
                                    ),
                                  );
                                },
                                childCount: _therapists.length,
                              ),
                            ),
                          ]),
                    // Bottom padding for FAB
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)),
                  ],
                ),
              ),
            ),
    );
  }
}
