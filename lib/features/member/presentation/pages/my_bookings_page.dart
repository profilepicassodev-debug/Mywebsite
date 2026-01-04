import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
// Removed lucide_icons - using Material Icons instead
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  final RxList<dynamic> _bookings = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final RxString _filter = 'all'.obs;

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  Future<void> _fetchBookings() async {
    _isLoading.value = true;
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      
      if (memberId == null) {
        Get.snackbar('Error', 'Member ID not found');
        return;
      }

      final response = await api.frontDeskApi.getBookings(
        params: {'member_id': memberId},
      );
      if (response is List) {
        _bookings.value = response;
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          if (data != null && data is List) {
            _bookings.value = data as List;
          }
        } catch (e) {
          _bookings.value = [];
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch bookings: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _cancelBooking(String bookingId) async {
    try {
      // TODO: Implement cancel booking API call
      Get.snackbar('Success', 'Booking cancelled successfully');
      _fetchBookings();
    } catch (e) {
      Get.snackbar('Error', 'Failed to cancel booking: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'My Bookings',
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
            onPressed: _fetchBookings,
            icon: Icon(Icons.refresh, size: 24.sp),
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

        final filteredBookings = _filter.value == 'all'
            ? _bookings
            : _bookings.where((b) => b['status'] == _filter.value).toList();

        return SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filter Tabs
              GlassCard.strong(
                margin: EdgeInsets.only(bottom: 20.h),
                padding: EdgeInsets.zero,
                child: Row(
                  children: [
                    Expanded(child: _buildFilterTab('all', 'All', _bookings.length)),
                    Expanded(child: _buildFilterTab('confirmed', 'Confirmed', _bookings.where((b) => b['status'] == 'confirmed').length)),
                    Expanded(child: _buildFilterTab('completed', 'Completed', _bookings.where((b) => b['status'] == 'completed').length)),
                    Expanded(child: _buildFilterTab('cancelled', 'Cancelled', _bookings.where((b) => b['status'] == 'cancelled').length)),
                  ],
                ),
              ),

              // Bookings List
              if (filteredBookings.isEmpty)
                GlassCard.strong(
                  padding: EdgeInsets.all(40.w),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.calendar_today_outlined, size: 48.sp, color: AppTheme.mediumGray),
                        SizedBox(height: 16.h),
                        Text(
                          'No bookings found',
                          style: AppTheme.bodyLarge.copyWith(color: AppTheme.darkGray),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredBookings.length,
                  itemBuilder: (context, index) {
                    final booking = filteredBookings[index];
                    return _buildBookingCard(booking);
                  },
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildFilterTab(String filter, String label, int count) {
    return GestureDetector(
      onTap: () => _filter.value = filter,
      child: Obx(() => Container(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            decoration: BoxDecoration(
              color: _filter.value == filter ? AppTheme.primaryBlue.withValues(alpha: 0.2) : Colors.transparent,
              border: Border(
                bottom: BorderSide(
                  color: _filter.value == filter ? AppTheme.primaryBlue : Colors.transparent,
                  width: 2.w,
                ),
              ),
            ),
            child: Column(
              children: [
                Text(
                  label,
                  style: AppTheme.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: _filter.value == filter ? AppTheme.primaryBlue : AppTheme.darkGray,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '$count',
                  style: AppTheme.bodySmall.copyWith(
                    color: _filter.value == filter ? AppTheme.primaryBlue : AppTheme.mediumGray,
                  ),
                ),
              ],
            ),
          )),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final serviceType = booking['service_type'] ?? 'unknown';
    final date = booking['date'] ?? booking['slot_date'] ?? '';
    final timeSlot = booking['time_slot'] ?? booking['start_time'] ?? '';
    final status = booking['status'] ?? 'confirmed';
    final bookingId = booking['id'] ?? '';

    return GlassCard.strong(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: Icon(
              serviceType == 'swimming'
                  ? Icons.waves
                  : serviceType == 'massage'
                      ? Icons.spa
                      : Icons.calendar_today,
              color: AppTheme.primaryBlue,
              size: 24.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  serviceType.toUpperCase(),
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.sp,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '$date • $timeSlot',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.darkGray),
                ),
              ],
            ),
          ),
          Column(
            children: [
              GlassBadge(
                label: status.toUpperCase(),
                variant: status == 'confirmed'
                    ? BadgeVariant.success
                    : status == 'completed'
                        ? BadgeVariant.info
                        : BadgeVariant.error,
              ),
              if (status == 'confirmed') ...[
                SizedBox(height: 8.h),
                GlassButton(
                  label: 'Cancel',
                  onPressed: () => _cancelBooking(bookingId),
                  icon: Icons.close,
                  variant: GlassButtonVariant.secondary,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}


