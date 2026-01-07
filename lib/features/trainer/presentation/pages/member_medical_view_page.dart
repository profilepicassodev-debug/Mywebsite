import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/widgets/premium_card.dart';

class MemberMedicalViewPage extends StatefulWidget {
  final String? memberId;
  
  const MemberMedicalViewPage({super.key, this.memberId});

  @override
  State<MemberMedicalViewPage> createState() => _MemberMedicalViewPageState();
}

class _MemberMedicalViewPageState extends State<MemberMedicalViewPage> {
  bool _loading = true;
  Map<String, dynamic>? _memberData;
  
  @override
  void initState() {
    super.initState();
    if (widget.memberId != null) {
      _fetchMemberData();
    } else {
      setState(() => _loading = false);
    }
  }
  
  Future<void> _fetchMemberData() async {
    setState(() => _loading = true);
    try {
      final data = await api.trainerApi.getMemberMedicalInfo(widget.memberId!);
      setState(() {
        _memberData = data;
      });
    } catch (e) {
      print('❌ Error fetching member medical data: $e');
      Get.snackbar('Error', 'Failed to load member medical information', backgroundColor: NeonTheme.error, colorText: Colors.white);
    } finally {
      setState(() => _loading = false);
    }
  }
  
  String _getAllergies() {
    if (_memberData == null) return 'No data available';
    final allergies = _memberData!['allergies'] ?? _memberData!['medical_history']?['allergies'];
    if (allergies is List) {
      return allergies.join(', ');
    } else if (allergies is String) {
      return allergies;
    }
    return 'None recorded';
  }
  
  String _getInjuries() {
    if (_memberData == null) return 'No data available';
    final injuries = _memberData!['injuries'] ?? _memberData!['medical_history']?['injuries'] ?? _memberData!['medical_conditions'];
    if (injuries is List) {
      return injuries.join(', ');
    } else if (injuries is String) {
      return injuries;
    }
    return 'None recorded';
  }
  
  String _getMedicalNotes() {
    if (_memberData == null) return 'No data available';
    return _memberData!['medical_notes'] ?? 
           _memberData!['medical_history']?['notes'] ?? 
           _memberData!['notes'] ?? 
           'No medical notes available';
  }
  
  String _getMedicalConditions() {
    if (_memberData == null) return 'No data available';
    final conditions = _memberData!['medical_conditions'] ?? _memberData!['has_medical_condition'];
    if (conditions is List) {
      return conditions.join(', ');
    } else if (conditions is String) {
      return conditions;
    } else if (conditions == true) {
      return 'Has medical conditions (details not specified)';
    }
    return 'None recorded';
  }
  
  String _getMedications() {
    if (_memberData == null) return 'No data available';
    final medications = _memberData!['medications'] ?? _memberData!['medical_history']?['medications'];
    if (medications is List) {
      return medications.join(', ');
    } else if (medications is String) {
      return medications;
    }
    return 'None recorded';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        title: Text(
          'Member Medical Details',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue))
          : RefreshIndicator(
              onRefresh: widget.memberId != null ? _fetchMemberData : () async {},
              color: NeonTheme.neonBlue,
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 80.h),
                children: [
                  if (widget.memberId == null)
                    PremiumCard(
                      child: Padding(
                        padding: EdgeInsets.all(16.w),
                        child: Column(
                          children: [
                            Icon(Icons.info_outline_rounded, color: NeonTheme.neonBlue, size: 48.sp),
                            SizedBox(height: 16.h),
                            Text(
                              'Select a member to view medical information',
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: Colors.white70,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    PremiumCard(
                      child: ListTile(
                        leading: Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.neonRed.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Icon(Icons.warning_rounded, color: NeonTheme.neonRed, size: 24.sp),
                        ),
                        title: Text(
                          'Allergies',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                            color: Colors.white,
                          ),
                        ),
                        subtitle: Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Text(
                            _getAllergies(),
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    PremiumCard(
                      child: ListTile(
                        leading: Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.neonOrange.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Icon(Icons.healing_rounded, color: NeonTheme.neonOrange, size: 24.sp),
                        ),
                        title: Text(
                          'Injuries',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                            color: Colors.white,
                          ),
                        ),
                        subtitle: Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Text(
                            _getInjuries(),
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    PremiumCard(
                      child: ListTile(
                        leading: Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.neonYellow.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Icon(Icons.medication_rounded, color: NeonTheme.neonYellow, size: 24.sp),
                        ),
                        title: Text(
                          'Medications',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                            color: Colors.white,
                          ),
                        ),
                        subtitle: Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Text(
                            _getMedications(),
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    PremiumCard(
                      child: ListTile(
                        leading: Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.neonPurple.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Icon(Icons.medical_information_rounded, color: NeonTheme.neonPurple, size: 24.sp),
                        ),
                        title: Text(
                          'Medical Conditions',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                            color: Colors.white,
                          ),
                        ),
                        subtitle: Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Text(
                            _getMedicalConditions(),
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    PremiumCard(
                      child: ListTile(
                        leading: Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.neonBlue.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Icon(Icons.note_rounded, color: NeonTheme.neonBlue, size: 24.sp),
                        ),
                        title: Text(
                          'Medical Notes',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                            color: Colors.white,
                          ),
                        ),
                        subtitle: Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: Text(
                            _getMedicalNotes(),
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}


