import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
// Removed lucide_icons - using Material Icons instead
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';
import '../../../../core/routing/app_routes.dart';

class MyMembershipPage extends StatefulWidget {
  const MyMembershipPage({super.key});

  @override
  State<MyMembershipPage> createState() => _MyMembershipPageState();
}

class _MyMembershipPageState extends State<MyMembershipPage> {
  final RxMap<String, dynamic> _membership = <String, dynamic>{}.obs;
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
      
      // Fetch freeze history if available
      try {
        // This endpoint may need to be created
        _freezeHistory.value = [];
      } catch (e) {
        _freezeHistory.value = [];
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch membership: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'My Membership',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: [
          IconButton(
            onPressed: _fetchMembership,
            icon: Icon(Icons.refresh_rounded, size: 24.sp),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryBlue),
            ),
          );
        }

        final membershipType = _membership['membershipType'] ?? _membership['membership_type'] ?? 'Basic';
        final status = _membership['status'] ?? _membership['membership_status'] ?? 'Active';
        final startDate = _membership['joinDate'] ?? _membership['join_date'] ?? _membership['created_at'];
        final expiryDate = _membership['membership_expiry'] ?? _membership['expiry_date'];
        final locationName = _membership['locationName'] ?? _membership['location_name'] ?? 'N/A';

        // Calculate days remaining
        int? daysRemaining;
        if (expiryDate != null) {
          try {
            final expiry = DateTime.parse(expiryDate.toString());
            final now = DateTime.now();
            daysRemaining = expiry.difference(now).inDays;
          } catch (e) {
            // Invalid date
          }
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Membership Card
              GlassCard.strong(
                padding: EdgeInsets.all(24.w),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                  ),
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    children: [
                      Text(
                        membershipType.toUpperCase(),
                        style: AppTheme.titleLarge.copyWith(
                          fontWeight: FontWeight.w900,
                          fontSize: 24.sp,
                          color: AppTheme.pureWhite,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'MEMBERSHIP',
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.pureWhite.withValues(alpha: 0.9),
                          letterSpacing: 2,
                        ),
                      ),
                      SizedBox(height: 20.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Status',
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.pureWhite.withValues(alpha: 0.8),
                                ),
                              ),
                              Text(
                                status.toUpperCase(),
                                style: AppTheme.titleMedium.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.pureWhite,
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
                                  style: AppTheme.bodySmall.copyWith(
                                    color: AppTheme.pureWhite.withValues(alpha: 0.8),
                                  ),
                                ),
                                Text(
                                  '$daysRemaining',
                                  style: AppTheme.titleMedium.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.pureWhite,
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
              SizedBox(height: 20.h),

              // Membership Details
              Text(
                'Membership Details',
                style: AppTheme.titleLarge.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 20.sp,
                ),
              ),
              SizedBox(height: 16.h),
              GlassCard.strong(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  children: [
                    _buildInfoRow(Icons.calendar_today_rounded, 'Start Date', startDate != null ? DateFormat('MMM dd, yyyy').format(DateTime.parse(startDate.toString())) : 'N/A'),
                    _buildInfoRow(Icons.calendar_today_rounded, 'Expiry Date', expiryDate != null ? DateFormat('MMM dd, yyyy').format(DateTime.parse(expiryDate.toString())) : 'N/A'),
                    _buildInfoRow(Icons.location_on_rounded, 'Location', locationName),
                  ],
                ),
              ),
              SizedBox(height: 20.h),

              // Actions
              Text(
                'Actions',
                style: AppTheme.titleLarge.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 20.sp,
                ),
              ),
              SizedBox(height: 16.h),
              GlassCard.strong(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  children: [
                    GlassButton(
                      onPressed: () => Get.toNamed(AppRoutes.adminMembershipFreeze),
                      label: 'Request Membership Freeze',
                      icon: Icons.pause_rounded,
                      variant: GlassButtonVariant.secondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        children: [
          Icon(icon, size: 20.sp, color: AppTheme.primaryBlue),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray),
                ),
                Text(
                  value,
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

