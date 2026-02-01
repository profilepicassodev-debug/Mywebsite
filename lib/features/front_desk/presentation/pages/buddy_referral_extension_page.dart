import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import 'package:intl/intl.dart';

class BuddyReferralExtensionPage extends StatefulWidget {
  const BuddyReferralExtensionPage({super.key});

  @override
  State<BuddyReferralExtensionPage> createState() => _BuddyReferralExtensionPageState();
}

class _BuddyReferralExtensionPageState extends State<BuddyReferralExtensionPage> {
  bool _loading = true;
  bool _showForm = false;
  List<Map<String, dynamic>> _referrals = [];
  final _formKey = GlobalKey<FormState>();
  final _referralIdController = TextEditingController();
  final _notesController = TextEditingController();
  String? _selectedReferralId;
  DateTime? _extensionDate;

  @override
  void initState() {
    super.initState();
    _fetchReferrals();
  }

  @override
  void dispose() {
    _referralIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _fetchReferrals() async {
    setState(() => _loading = true);
    try {
      print('📡 Fetching eligible buddy referrals...');
      final response = await api.ApiService().get('/front-desk/buddy-referrals');
      final data = api.ApiService().handleResponse(response);
      print('✅ Buddy referrals response: ${data.runtimeType}');
      
      List<Map<String, dynamic>> allReferrals = [];
      if (data is List) {
        allReferrals = List<Map<String, dynamic>>.from((data as List).map((e) => e as Map<String, dynamic>));
      } else if (data is Map) {
        final dataMap = data as Map<String, dynamic>;
        final listData = dataMap['data'];
        if (listData is List) {
          allReferrals = List<Map<String, dynamic>>.from((listData as List).map((e) => e as Map<String, dynamic>));
        }
      }
      
      // Filter eligible referrals (completed and not yet extended)
      final eligible = allReferrals.where((ref) =>
        (ref['status'] ?? '').toString().toLowerCase() == 'completed' && 
        (ref['extension_granted'] != true)
      ).toList();
      
      print('✅ Found ${eligible.length} eligible referrals');
      setState(() {
        _referrals = eligible;
      });
    } catch (e) {
      print('❌ Error fetching referrals: $e');
      Get.snackbar('Error', 'Failed to fetch referrals: ${e.toString()}');
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _grantExtension() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedReferralId == null) {
      Get.snackbar('Error', 'Please select a referral');
      return;
    }
    if (_extensionDate == null) {
      Get.snackbar('Error', 'Please select extension date');
      return;
    }

    try {
      await api.ApiService().post(
        // Backend: POST /front_desk/buddy_referral_extension
        '/front_desk/buddy_referral_extension',
        body: {
          // Best-effort mapping from referral record
          'referral_id': _selectedReferralId,
          'member_id': _referrals.firstWhere((r) => (r['id'] ?? '').toString() == _selectedReferralId, orElse: () => {})['member_id'],
          'extension_date': _extensionDate!.toIso8601String().split('T')[0],
          'notes': _notesController.text,
        },
      );
      Get.snackbar('Success', 'Extension granted successfully!', backgroundColor: NeonTheme.neonGreen, colorText: Colors.white);
      setState(() {
        _showForm = false;
        _selectedReferralId = null;
        _notesController.clear();
        _extensionDate = null;
      });
      _fetchReferrals();
    } catch (e) {
      Get.snackbar('Error', 'Failed to grant extension: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => setState(() => _showForm = !_showForm),
        backgroundColor: NeonTheme.neonPurple,
        icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.black),
        label: Text(
          _showForm ? 'Close Form' : 'Grant Extension',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple))
            : RefreshIndicator(
                onRefresh: _fetchReferrals,
                color: NeonTheme.neonPurple,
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
                                color: NeonTheme.neonPurple.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Icon(
                                Icons.extension_rounded,
                                color: NeonTheme.neonPurple,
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
                                    'BUDDY REFERRAL EXTENSION',
                                    style: NeonTheme.headlineSmall.copyWith(
                                      fontSize: 20.sp,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    'Grant referral extensions',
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
                    // Stats Card
                    SliverToBoxAdapter(
                      child: Container(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                        child: PremiumStatCard(
                          title: 'Eligible Referrals',
                          value: '${_referrals.length}',
                          icon: Icons.extension_rounded,
                          accentColor: NeonTheme.neonPurple,
                        ),
                      ),
                    ),
                    // Form
                    if (_showForm)
                      SliverToBoxAdapter(
                        child: Container(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(20.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonPurple,
                            enableGlow: true,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Grant Extension', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                              SizedBox(height: 20.h),
                              if (_referrals.isNotEmpty)
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.95),
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  child: DropdownButtonFormField<String>(
                                    value: _selectedReferralId,
                                    decoration: InputDecoration(
                                      labelText: 'Referral *',
                                      labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                      border: InputBorder.none,
                                      prefixIcon: Icon(Icons.person_add_rounded, color: NeonTheme.textSecondary),
                                    ),
                                    dropdownColor: Colors.white,
                                    style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                    items: _referrals.map((ref) {
                                      final referralName = ref['referral_name'] ?? 'Unknown';
                                      final memberName = ref['member_name'] ?? 'N/A';
                                      final referralId = (ref['id'] ?? ref['_id'] ?? '').toString();
                                      return DropdownMenuItem(
                                        value: referralId,
                                        child: Text('$referralName - $memberName'),
                                      );
                                    }).toList(),
                                    onChanged: (value) => setState(() => _selectedReferralId = value),
                                    validator: (value) => value == null ? 'Please select a referral' : null,
                                  ),
                                )
                              else
                                Container(
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: NeonTheme.bgCardLight,
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  child: Text(
                                    'No eligible referrals available',
                                    style: TextStyle(fontSize: 14.sp, color: NeonTheme.textSecondary),
                                  ),
                                ),
                              SizedBox(height: 16.h),
                              GestureDetector(
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now().add(const Duration(days: 30)),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now().add(const Duration(days: 365)),
                                    builder: (context, child) {
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          colorScheme: ColorScheme.dark(
                                            primary: NeonTheme.neonPurple,
                                            surface: NeonTheme.bgCard,
                                          ),
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );
                                  if (date != null) {
                                    setState(() => _extensionDate = date);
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
                                        _extensionDate != null
                                            ? DateFormat('yyyy-MM-dd').format(_extensionDate!)
                                            : 'Select Extension Date *',
                                        style: TextStyle(
                                          color: _extensionDate != null ? NeonTheme.textPrimary : NeonTheme.textSecondary,
                                          fontSize: 15.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 16.h),
                              _buildFormField(
                                controller: _notesController,
                                label: 'Notes',
                                icon: Icons.note_rounded,
                                maxLines: 3,
                              ),
                              SizedBox(height: 20.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _grantExtension,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: NeonTheme.neonPurple,
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(vertical: 14.h),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                      ),
                                      child: Text('Grant Extension', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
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
                    // Referrals List
                    _referrals.isEmpty
                        ? SliverFillRemaining(
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.all(40.w),
                                child: PremiumCard(
                                  padding: EdgeInsets.all(40.w),
                                  borderRadius: 20.0,
                                  accentColor: NeonTheme.neonPurple,
                                  child: Column(
                                    children: [
                                      Icon(Icons.extension_outlined, size: 80.sp, color: NeonTheme.textTertiary),
                                      SizedBox(height: 20.h),
                                      Text(
                                        'No eligible referrals found',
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
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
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
    final referralName = referral['referral_name'] ?? 'Unknown';
    final memberName = referral['member_name'] ?? 'N/A';
    final referralPhone = referral['referral_phone'] ?? 'N/A';
    final status = (referral['status'] ?? 'N/A').toString().toLowerCase();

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
        border: Border.all(color: NeonTheme.neonPurple.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56.w,
                height: 56.w,
                decoration: BoxDecoration(
                  color: NeonTheme.neonPurple.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(28.r),
                  border: Border.all(color: NeonTheme.neonPurple.withOpacity(0.3), width: 2),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: NeonTheme.neonPurple,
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
                    SizedBox(height: 4.h),
                    Text('Member: $memberName', style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Container(height: 1, color: NeonTheme.bgCardLight),
          SizedBox(height: 16.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Phone', style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600)),
                    SizedBox(height: 4.h),
                    Text(referralPhone, style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600, color: Colors.white)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Status', style: TextStyle(fontSize: 11.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600)),
                    SizedBox(height: 4.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: NeonTheme.neonGreen.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        status.toUpperCase(),
                        style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.bold, color: NeonTheme.neonGreen),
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
}
