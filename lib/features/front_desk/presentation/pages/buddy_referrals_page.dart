import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class BuddyReferralsPage extends StatefulWidget {
  const BuddyReferralsPage({super.key});

  @override
  State<BuddyReferralsPage> createState() => _BuddyReferralsPageState();
}

class _BuddyReferralsPageState extends State<BuddyReferralsPage> {
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _referrals = [];
  final _formKey = GlobalKey<FormState>();
  final _memberIdController = TextEditingController();
  final _referralNameController = TextEditingController();
  final _referralPhoneController = TextEditingController();
  final _preferredCallTimeController = TextEditingController();
  DateTime? _admissionDate;

  @override
  void initState() {
    super.initState();
    _fetchReferrals();
  }

  @override
  void dispose() {
    _memberIdController.dispose();
    _referralNameController.dispose();
    _referralPhoneController.dispose();
    _preferredCallTimeController.dispose();
    super.dispose();
  }

  Future<void> _fetchReferrals() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching buddy referrals...');
      final response = await api.ApiService().get('/front-desk/buddy-referrals');
      final data = api.ApiService().handleResponse(response);
      print('✅ Buddy referrals response: ${data.runtimeType}');
      
      List<Map<String, dynamic>> referralsList = [];
      if (data is List) {
        referralsList = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
      } else if (data is Map) {
        final dataMap = data as Map<String, dynamic>;
        final listData = dataMap['data'];
        if (listData is List) {
          referralsList = List<Map<String, dynamic>>.from((listData as List).map((e) => e as Map<String, dynamic>));
        }
      }
      
      print('✅ Parsed ${referralsList.length} referrals');
      setState(() {
        _referrals = referralsList;
      });
    } catch (e) {
      print('❌ Error fetching referrals: $e');
      Get.snackbar('Error', 'Failed to fetch referrals: ${e.toString()}');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _createReferral() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await api.ApiService().post(
        '/front-desk/buddy-referrals',
        body: {
          'member_id': _memberIdController.text,
          'referral_name': _referralNameController.text,
          'referral_phone': _referralPhoneController.text,
          'preferred_call_time': _preferredCallTimeController.text,
          'admission_date': _admissionDate?.toIso8601String().split('T')[0],
        },
      );
      Get.snackbar('Success', 'Referral created successfully!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
      setState(() {
        _showForm = false;
        _memberIdController.clear();
        _referralNameController.clear();
        _referralPhoneController.clear();
        _preferredCallTimeController.clear();
        _admissionDate = null;
      });
      _fetchReferrals();
    } catch (e) {
      Get.snackbar('Error', 'Failed to create referral: ${e.toString()}');
    }
  }

  Future<void> _callReferral(String referralId) async {
    try {
      await api.ApiService().post('/front-desk/buddy-referrals/$referralId/call');
      Get.snackbar('Success', 'Referral call recorded!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
      _fetchReferrals();
    } catch (e) {
      Get.snackbar('Error', 'Failed to record call: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Close Form' : 'New Referral',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonGreen))
            : RefreshIndicator(
                onRefresh: _fetchReferrals,
                color: NeonTheme.neonGreen,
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
                                color: NeonTheme.neonGreen.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.group_add_rounded,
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
                                    'BUDDY REFERRALS',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Manage member referrals',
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
                    // Create Form
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Container(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonGreen,
                            enableGlow: true,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Add Buddy Referral', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                              SizedBox(height: 20.h),
                              _buildFormField(
                                controller: _memberIdController,
                                label: 'Member ID',
                                icon: Icons.person_rounded,
                                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                              ),
                              SizedBox(height: 16.h),
                              _buildFormField(
                                controller: _referralNameController,
                                label: 'Referral Name',
                                icon: Icons.person_add_rounded,
                                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                              ),
                              SizedBox(height: 16.h),
                              _buildFormField(
                                controller: _referralPhoneController,
                                label: 'Referral Phone',
                                icon: Icons.phone_rounded,
                                keyboardType: TextInputType.phone,
                                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                              ),
                              SizedBox(height: 16.h),
                              _buildFormField(
                                controller: _preferredCallTimeController,
                                label: 'Preferred Call Time',
                                icon: Icons.access_time_rounded,
                              ),
                              SizedBox(height: 16.h),
                              GestureDetector(
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now(),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now().add(const Duration(days: 365)),
                                    builder: (context, child) {
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          colorScheme: ColorScheme.dark(
                                            primary: NeonTheme.neonGreen,
                                            surface: NeonTheme.bgCard,
                                          ),
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );
                                  if (date != null) {
                                    setState(() => _admissionDate = date);
                                  }
                                },
                                child: Container(
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.95),
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.calendar_today_rounded, color: NeonTheme.textSecondary),
                                      SizedBox(width: 12.w),
                                      Text(
                                        _admissionDate != null
                                            ? DateFormat('MMM dd, yyyy').format(_admissionDate!)
                                            : 'Select Admission Date',
                                        style: TextStyle(
                                          color: _admissionDate != null ? NeonTheme.textPrimary : NeonTheme.textSecondary,
                                          fontSize: 15.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 20.h),
                              ElevatedButton(
                                onPressed: _createReferral,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: NeonTheme.neonGreen,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(vertical: 14.h),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                  minimumSize: Size(double.infinity, 0),
                                ),
                                child: Text('Create Referral', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                      ),
                        ),
                      ),
                    // Referrals List
                    _referrals.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonGreen,
                                  child: Column(
                                    children: [
                                      Icon(Icons.people_outline_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No referrals found',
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
                          )
                        : SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                return Padding(
                                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                  child: _buildReferralCard(_referrals[index]),
                                );
                              },
                              childCount: _referrals.length,
                            ),
                          ),
                    // Bottom padding for FAB
                    SliverToBoxAdapter(child: SizedBox(height: 80.h)),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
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

  Widget _buildReferralCard(Map<String, dynamic> referral) {
    final referralName = referral['referral_name'] ?? referral['name'] ?? 'Unknown';
    final referralPhone = referral['referral_phone'] ?? referral['phone'] ?? 'N/A';
    final memberId = referral['member_id'] ?? '';
    final preferredTime = referral['preferred_call_time'] ?? '';
    final admissionDate = referral['admission_date'] != null
        ? DateTime.tryParse(referral['admission_date'].toString())
        : null;
    final called = referral['called'] ?? false;
    final referralId = (referral['id'] ?? referral['_id'] ?? '').toString();

    // Get initials for avatar
    final initials = referralName.isNotEmpty
        ? referralName.split(' ').map((n) => n.isNotEmpty ? n[0].toUpperCase() : '').take(2).join()
        : '?';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: called ? NeonTheme.neonGreen.withOpacity(0.2) : NeonTheme.neonBlue.withOpacity(0.2), width: 1),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  color: NeonTheme.neonGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(28.r),
                  border: Border.all(color: NeonTheme.neonGreen.withOpacity(0.3), width: 2),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: NeonTheme.neonGreen,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(referralName, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 6.h),
                    Row(
                      children: [
                        Icon(Icons.phone_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                        SizedBox(width: 4.w),
                        Text(referralPhone, style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
                      ],
                    ),
                    if (preferredTime.toString().isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(Icons.access_time_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                          SizedBox(width: 4.w),
                          Text(preferredTime, style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (called)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: NeonTheme.neonGreen.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle_rounded, size: 14.sp, color: NeonTheme.neonGreen),
                      SizedBox(width: 4.w),
                      Text('Called', style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: NeonTheme.neonGreen)),
                    ],
                  ),
                ),
            ],
          ),
          if (admissionDate != null) ...[
            SizedBox(height: 12.h),
            Container(height: 1, color: NeonTheme.bgCardLight),
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(Icons.calendar_today_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                SizedBox(width: 4.w),
                Text(
                  'Admission: ${DateFormat('MMM dd, yyyy').format(admissionDate)}',
                  style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                ),
              ],
            ),
          ],
          if (!called) ...[
            SizedBox(height: 12.h),
            ElevatedButton(
              onPressed: () => _callReferral(referralId),
              style: ElevatedButton.styleFrom(
                backgroundColor: NeonTheme.neonBlue,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 10.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                minimumSize: Size(double.infinity, 0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.phone_rounded, size: 18.sp),
                  SizedBox(width: 8.w),
                  Text('Mark as Called', style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
