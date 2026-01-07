import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class MyMembershipPage extends StatefulWidget {
  const MyMembershipPage({super.key});

  @override
  State<MyMembershipPage> createState() => _MyMembershipPageState();
}

class _MyMembershipPageState extends State<MyMembershipPage> {
  final RxMap<String, dynamic> _membership = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> _registrationData = <String, dynamic>{}.obs;
  final RxMap<String, dynamic> _documents = <String, dynamic>{}.obs;
  final RxList<dynamic> _freezeHistory = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;

  @override
  void initState() {
    super.initState();
    _fetchMembership();
  }

  Future<void> _fetchMembership() async {
    _isLoading.value = true;
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      
      if (memberId == null) {
        Get.snackbar('Error', 'Member ID not found');
        return;
      }

      final memberResponse = await api.membersApi.getById(memberId);
      _membership.value = memberResponse;
      
      // Extract registration form data
      if (memberResponse['registration_form_data'] != null) {
        _registrationData.value = memberResponse['registration_form_data'] is Map
            ? Map<String, dynamic>.from(memberResponse['registration_form_data'])
            : <String, dynamic>{};
      }
      
      // Extract documents data
      if (memberResponse['documents'] != null) {
        _documents.value = memberResponse['documents'] is Map
            ? Map<String, dynamic>.from(memberResponse['documents'])
            : <String, dynamic>{};
      }
      
      // Fetch freeze history
      try {
        final freezeResponse = await api.freezeApi.getAll(
          params: {'member_id': memberId},
        );
        List<dynamic> freezeList = [];
        if (freezeResponse is List) {
          freezeList = freezeResponse.map((e) => e as Map<String, dynamic>).toList();
        } else if (freezeResponse is Map) {
          final responseMap = freezeResponse as Map<String, dynamic>;
          final data = responseMap['data'];
          if (data != null && data is List) {
            freezeList = data.map((e) => e as Map<String, dynamic>).toList();
          }
        }
        _freezeHistory.value = freezeList;
      } catch (e) {
        _freezeHistory.value = [];
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch membership: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  // Helper method to get value from multiple possible keys
  dynamic _getValue(List<String> keys, [dynamic defaultValue]) {
    for (var key in keys) {
      if (_membership[key] != null) return _membership[key];
      if (_registrationData[key] != null) return _registrationData[key];
      if (_documents[key] != null) return _documents[key];
    }
    return defaultValue ?? 'N/A';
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

        // Extract membership data with fallbacks
        final membershipType = _getValue(['membership_plan', 'membershipType', 'plan_name'], 'Basic');
        final status = (_getValue(['membership_status', 'status'], 'Active')).toString().toLowerCase();
        final startDate = _getValue(['start_date', 'join_date', 'membership_start', 'created_at']);
        final expiryDate = _getValue(['end_date', 'membership_expiry', 'expiry_date', 'membership_end']);
        final locationName = _getValue(['location_name', 'locationName']);
        
        // Get member ID from various possible fields
        final memberId = _membership['membership_id'] ?? 
                        _membership['id'] ?? 
                        _registrationData['membership_id'] ?? 
                        'N/A';
        
        // Get location from location_id if location_name not available
        String location = locationName.toString();
        if (location == 'N/A' && _membership['location_id'] != null) {
          location = 'Location ID: ${_membership['location_id']}';
        }

        int? daysRemaining;
        if (expiryDate != null && expiryDate != 'N/A') {
          try {
            final expiry = DateTime.parse(expiryDate.toString());
            final now = DateTime.now();
            daysRemaining = expiry.difference(now).inDays;
          } catch (e) {
            // Invalid date
          }
        }

        Color statusColor = NeonTheme.neonGreen;
        if (status == 'expired' || status == 'inactive') {
          statusColor = NeonTheme.error;
        } else if (status == 'pending') {
          statusColor = NeonTheme.neonYellow;
        }

        return RefreshIndicator(
          onRefresh: _fetchMembership,
          color: NeonTheme.neonGreen,
          backgroundColor: NeonTheme.bgCard,
          child: CustomScrollView(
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
                        NeonTheme.neonYellow.withOpacity(0.3),
                        NeonTheme.neonOrange.withOpacity(0.3),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonYellow.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.card_membership_rounded,
                          color: NeonTheme.neonYellow,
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
                              'MY MEMBERSHIP',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'View your membership details',
                              style: NeonTheme.bodySmall.copyWith(
                                fontSize: 12.sp,
                                color: NeonTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _fetchMembership,
                        icon: Icon(Icons.refresh_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Membership Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 20.h),
                  child: Container(
                    padding: EdgeInsets.all(24.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          NeonTheme.neonBlue.withOpacity(0.8),
                          NeonTheme.neonPurple.withOpacity(0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: NeonTheme.neonBlue.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 2,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  membershipType.toString().toUpperCase(),
                                  style: NeonTheme.headlineMedium.copyWith(
                                    fontSize: 28.sp,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 1.5,
                                    height: 1.2,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  'MEMBERSHIP',
                                  style: NeonTheme.bodyMedium.copyWith(
                                    fontSize: 12.sp,
                                    color: Colors.white.withOpacity(0.9),
                                    letterSpacing: 2,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(100.r),
                                border: Border.all(color: statusColor, width: 1),
                              ),
                              child: Text(
                                status.toUpperCase(),
                                style: NeonTheme.labelMedium.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w800,
                                  color: statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 24.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Member ID',
                                  style: NeonTheme.bodySmall.copyWith(
                                    fontSize: 12.sp,
                                    color: Colors.white.withOpacity(0.8),
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  memberId.toString().length > 8 
                                      ? memberId.toString().substring(0, 8).toUpperCase()
                                      : memberId.toString().toUpperCase(),
                                  style: NeonTheme.titleMedium.copyWith(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            if (daysRemaining != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Days Remaining',
                                    style: NeonTheme.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    '$daysRemaining',
                                    style: NeonTheme.headlineMedium.copyWith(
                                      fontSize: 24.sp,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Membership Details
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Membership Details',
                        style: NeonTheme.headlineSmall.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      PremiumCard(
                        padding: EdgeInsets.all(20.w),
                        accentColor: NeonTheme.neonBlue,
                        borderRadius: 20,
                        child: Column(
                          children: [
                            _buildDetailRow(
                              Icons.calendar_today_rounded, 
                              'Start Date', 
                              startDate != null && startDate != 'N/A' 
                                  ? _formatDate(startDate.toString()) 
                                  : 'N/A', 
                              NeonTheme.neonBlue
                            ),
                            const Divider(height: 1, color: Colors.white10),
                            _buildDetailRow(
                              Icons.event_rounded, 
                              'Expiry Date', 
                              expiryDate != null && expiryDate != 'N/A' 
                                  ? _formatDate(expiryDate.toString()) 
                                  : 'N/A', 
                              NeonTheme.neonOrange
                            ),
                            const Divider(height: 1, color: Colors.white10),
                            _buildDetailRow(
                              Icons.location_on_rounded, 
                              'Location', 
                              location, 
                              NeonTheme.neonGreen
                            ),
                            if (_getValue(['payment_plan']) != 'N/A') ...[
                              const Divider(height: 1, color: Colors.white10),
                              _buildDetailRow(
                                Icons.payment_rounded, 
                                'Payment Plan', 
                                _getValue(['payment_plan']).toString().toUpperCase(), 
                                NeonTheme.neonPurple
                              ),
                            ],
                            if (_getValue(['amount']) != 'N/A' && _getValue(['amount']) != null) ...[
                              const Divider(height: 1, color: Colors.white10),
                              _buildDetailRow(
                                Icons.currency_rupee_rounded, 
                                'Amount', 
                                '₹${_getValue(['amount'])}', 
                                NeonTheme.neonYellow
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Personal Information (from registration form)
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Personal Information',
                        style: NeonTheme.headlineSmall.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      PremiumCard(
                        padding: EdgeInsets.all(20.w),
                        accentColor: NeonTheme.neonGreen,
                        borderRadius: 20,
                        child: Column(
                          children: [
                            if (_getValue(['full_name', 'first_name']) != 'N/A') ...[
                              _buildDetailRow(
                                Icons.person_rounded, 
                                'Full Name', 
                                _getValue(['full_name']) != 'N/A' 
                                    ? _getValue(['full_name']).toString()
                                    : '${_getValue(['first_name'])} ${_getValue(['last_name'])}', 
                                NeonTheme.neonGreen
                              ),
                              const Divider(height: 1, color: Colors.white10),
                            ],
                            if (_getValue(['email']) != 'N/A') ...[
                              _buildDetailRow(
                                Icons.email_rounded, 
                                'Email', 
                                _getValue(['email']).toString(), 
                                NeonTheme.neonBlue
                              ),
                              const Divider(height: 1, color: Colors.white10),
                            ],
                            if (_getValue(['phone', 'mobile']) != 'N/A') ...[
                              _buildDetailRow(
                                Icons.phone_rounded, 
                                'Phone', 
                                _getValue(['phone', 'mobile']).toString(), 
                                NeonTheme.neonOrange
                              ),
                              const Divider(height: 1, color: Colors.white10),
                            ],
                            if (_getValue(['date_of_birth']) != 'N/A') ...[
                              _buildDetailRow(
                                Icons.cake_rounded, 
                                'Date of Birth', 
                                _formatDate(_getValue(['date_of_birth']).toString()), 
                                NeonTheme.neonPurple
                              ),
                              const Divider(height: 1, color: Colors.white10),
                            ],
                            if (_getValue(['gender']) != 'N/A') ...[
                              _buildDetailRow(
                                Icons.wc_rounded, 
                                'Gender', 
                                _getValue(['gender']).toString().toUpperCase(), 
                                NeonTheme.neonPink
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Emergency Contact
              if (_getValue(['emergency_contact_name', 'emergency_contact']) != 'N/A' || 
                  _getValue(['emergency_contact_phone', 'emergency_phone']) != 'N/A')
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Emergency Contact',
                          style: NeonTheme.headlineSmall.copyWith(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        PremiumCard(
                          padding: EdgeInsets.all(20.w),
                          accentColor: NeonTheme.error,
                          borderRadius: 20,
                          child: Column(
                            children: [
                              if (_getValue(['emergency_contact_name', 'emergency_contact']) != 'N/A') ...[
                                _buildDetailRow(
                                  Icons.person_rounded, 
                                  'Contact Name', 
                                  _getValue(['emergency_contact_name', 'emergency_contact']).toString(), 
                                  NeonTheme.error
                                ),
                                const Divider(height: 1, color: Colors.white10),
                              ],
                              if (_getValue(['emergency_contact_phone', 'emergency_phone']) != 'N/A') ...[
                                _buildDetailRow(
                                  Icons.phone_rounded, 
                                  'Contact Phone', 
                                  _getValue(['emergency_contact_phone', 'emergency_phone']).toString(), 
                                  NeonTheme.error
                                ),
                                if (_getValue(['emergency_contact_relation', 'emergencyContactRelation']) != 'N/A') ...[
                                  const Divider(height: 1, color: Colors.white10),
                                  _buildDetailRow(
                                    Icons.family_restroom_rounded, 
                                    'Relation', 
                                    _getValue(['emergency_contact_relation', 'emergencyContactRelation']).toString(), 
                                    NeonTheme.error
                                  ),
                                ],
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Freeze History
              if (_freezeHistory.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Freeze History',
                          style: NeonTheme.headlineSmall.copyWith(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        ..._freezeHistory.map((freeze) => Padding(
                          padding: EdgeInsets.only(bottom: 12.h),
                          child: _buildFreezeCard(freeze),
                        )),
                      ],
                    ),
                  ),
                ),

              // Actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Actions',
                        style: NeonTheme.headlineSmall.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      _buildActionButton(
                        'Request Membership Freeze',
                        'Temporarily pause your membership',
                        Icons.pause_circle_outline_rounded,
                        NeonTheme.neonOrange,
                        () {
                          Get.snackbar('Info', 'Freeze request feature coming soon');
                        },
                      ),
                    ],
                  ),
                ),
              ),
              
              SliverToBoxAdapter(child: SizedBox(height: 20.h)),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, size: 20.sp, color: color),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: NeonTheme.bodySmall.copyWith(
                    fontSize: 12.sp,
                    color: NeonTheme.textSecondary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  value,
                  style: NeonTheme.titleMedium.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFreezeCard(dynamic freeze) {
    final startDate = freeze['start_date'] ?? freeze['freeze_start'];
    final endDate = freeze['end_date'] ?? freeze['freeze_end'];
    final status = (freeze['status'] ?? 'pending').toString().toLowerCase();
    final reason = freeze['reason'] ?? 'N/A';

    Color statusColor = NeonTheme.neonYellow;
    if (status == 'approved') {
      statusColor = NeonTheme.neonGreen;
    } else if (status == 'rejected') {
      statusColor = NeonTheme.error;
    }

    return PremiumCard(
      padding: EdgeInsets.all(16.w),
      accentColor: statusColor,
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Freeze Period',
                style: NeonTheme.titleMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(100.r),
                  border: Border.all(color: statusColor.withOpacity(0.5)),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: NeonTheme.labelSmall.copyWith(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          if (startDate != null && endDate != null)
            Text(
              '${_formatDate(startDate.toString())} - ${_formatDate(endDate.toString())}',
              style: NeonTheme.bodyMedium.copyWith(
                fontSize: 14.sp,
                color: NeonTheme.textSecondary,
              ),
            ),
          SizedBox(height: 8.h),
          Text(
            'Reason: $reason',
            style: NeonTheme.bodySmall.copyWith(
              fontSize: 12.sp,
              color: NeonTheme.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: PremiumCard(
        padding: EdgeInsets.all(20.w),
        accentColor: color,
        borderRadius: 16,
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(icon, color: color, size: 24.sp),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: NeonTheme.titleMedium.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: NeonTheme.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: NeonTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 16.sp, color: NeonTheme.textSecondary),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    if (dateString.isEmpty || dateString == 'N/A') return 'N/A';
    try {
      return DateFormat('MMM dd, yyyy').format(DateTime.parse(dateString));
    } catch (e) {
      return dateString;
    }
  }
}
