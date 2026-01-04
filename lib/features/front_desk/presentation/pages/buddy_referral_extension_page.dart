import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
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
        '/front-desk/buddy-referrals/$_selectedReferralId/extension',
        body: {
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
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text('Buddy Referral Extension', style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(_showForm ? Icons.close_rounded : Icons.add_rounded, color: Colors.white),
            onPressed: () => setState(() => _showForm = !_showForm),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonPurple))
          : RefreshIndicator(
              onRefresh: _fetchReferrals,
              color: NeonTheme.neonPurple,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats Card
                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: NeonTheme.bgCard,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: NeonTheme.neonPurple.withOpacity(0.2), width: 1),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonPurple.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(Icons.extension_rounded, color: NeonTheme.neonPurple, size: 28.sp),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Eligible Referrals',
                                  style: TextStyle(fontSize: 14.sp, color: NeonTheme.textSecondary, fontWeight: FontWeight.w600),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  '${_referrals.length}',
                                  style: TextStyle(fontSize: 32.sp, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24.h),

                    // Form
                    if (_showForm)
                      Container(
                        padding: EdgeInsets.all(20.w),
                        margin: EdgeInsets.only(bottom: 16.h),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(color: NeonTheme.bgCardLight, width: 1),
                        ),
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

                    // Referrals List
                    Text('Eligible Referrals', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 12.h),
                    if (_referrals.isEmpty)
                      Container(
                        padding: EdgeInsets.all(40.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.extension_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                            SizedBox(height: 16.h),
                            Text('No eligible referrals found', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary)),
                          ],
                        ),
                      )
                    else
                      ...(_referrals.map((referral) => _buildReferralCard(referral)).toList()),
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
