import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';

class BookingDetailPage extends StatefulWidget {
  const BookingDetailPage({super.key});

  @override
  State<BookingDetailPage> createState() => _BookingDetailPageState();
}

class _BookingDetailPageState extends State<BookingDetailPage> {
  final RxMap<String, dynamic> _booking = <String, dynamic>{}.obs;
  final RxBool _isLoading = true.obs;
  final RxBool _isCancelling = false.obs;

  @override
  void initState() {
    super.initState();
    final args = Get.arguments;
    if (args != null) {
      if (args is Map) {
        _booking.value = Map<String, dynamic>.from(args);
      } else if (args is String) {
        _fetchBookingDetails(args);
        return;
      }
      _fetchBookingDetails(_booking['id']?.toString());
    } else {
      _isLoading.value = false;
    }
  }

  Future<void> _fetchBookingDetails(String? bookingId) async {
    if (bookingId == null) {
      _isLoading.value = false;
      return;
    }
    try {
      final response = await api.bookingsApi.getById(bookingId);
      _booking.value = response;
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch booking details: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _cancelBooking() async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        title: Text('Cancel Booking', style: NeonTheme.titleLarge.copyWith(fontWeight: FontWeight.w800)),
        content: Text('Are you sure you want to cancel this booking?', style: NeonTheme.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('No', style: TextStyle(color: NeonTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text('Yes, Cancel', style: TextStyle(color: NeonTheme.error)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    _isCancelling.value = true;
    try {
      final bookingId = _booking['id'];
      await api.bookingsApi.update(bookingId.toString(), {'status': 'cancelled'});
      
      Get.snackbar('Success', 'Booking cancelled successfully',
        snackPosition: SnackPosition.TOP,
        backgroundColor: NeonTheme.neonGreen,
        colorText: Colors.white,
      );
      
      Get.back();
    } catch (e) {
      Get.snackbar('Error', 'Failed to cancel booking: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: NeonTheme.error,
        colorText: Colors.white,
      );
    } finally {
      _isCancelling.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: NeonTheme.bgCard,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: NeonTheme.textPrimary, size: 20.sp),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Booking Details',
          style: NeonTheme.titleLarge.copyWith(
            fontSize: 18.sp,
            fontWeight: FontWeight.w900,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => Get.snackbar('Info', 'Share booking feature coming soon'),
            icon: Icon(Icons.share_rounded, color: NeonTheme.neonGreen, size: 24.sp),
          ),
        ],
      ),
      body: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: NeonTheme.neonGreen),
          );
        }

        final serviceType = _booking['service_type'] ?? _booking['type'] ?? 'Service';
        final status = (_booking['status'] ?? 'pending').toString().toLowerCase();
        final bookingDate = _booking['booking_date'] ?? _booking['date'] ?? _booking['created_at'];
        final bookingTime = _booking['booking_time'] ?? _booking['time'] ?? _booking['start_time'];
        final trainerName = _booking['trainer_name'] ?? _booking['trainer'] ?? 'N/A';
        final location = _booking['location'] ?? _booking['location_name'] ?? 'N/A';
        final notes = _booking['notes'] ?? _booking['description'] ?? '';
        final amount = _booking['amount'] ?? _booking['price'] ?? 0.0;
        final bookingId = _booking['id'] ?? 'N/A';

        Color statusColor = NeonTheme.neonGreen;
        String statusText = 'CONFIRMED';
        if (status == 'pending') {
          statusColor = NeonTheme.neonYellow;
          statusText = 'PENDING';
        } else if (status == 'cancelled') {
          statusColor = NeonTheme.error;
          statusText = 'CANCELLED';
        } else if (status == 'completed') {
          statusColor = NeonTheme.neonBlue;
          statusText = 'COMPLETED';
        }

        return CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header with Image
            SliverAppBar(
              expandedHeight: 200.h,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/man-training-gym-side-view.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(color: NeonTheme.bgCard);
                      },
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.7),
                            Colors.black.withOpacity(0.9),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(20.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            serviceType,
                            style: NeonTheme.headlineMedium.copyWith(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(100.r),
                              border: Border.all(color: statusColor, width: 1),
                            ),
                            child: Text(
                              statusText,
                              style: NeonTheme.labelMedium.copyWith(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w800,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Booking Information
                    Text(
                      'Booking Information',
                      style: NeonTheme.headlineSmall.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: NeonTheme.modernCard(),
                      child: Column(
                        children: [
                          _buildInfoRow(Icons.confirmation_number_rounded, 'Booking ID', bookingId.toString().length > 8 ? bookingId.toString().substring(0, 8).toUpperCase() : bookingId.toString().toUpperCase(), NeonTheme.neonPurple),
                          const Divider(height: 1, color: Colors.white10),
                          _buildInfoRow(Icons.calendar_today_rounded, 'Date', _formatDate(bookingDate?.toString() ?? ''), NeonTheme.neonBlue),
                          if (bookingTime != null) ...[
                            const Divider(height: 1, color: Colors.white10),
                            _buildInfoRow(Icons.access_time_rounded, 'Time', _formatTime(bookingTime.toString()), NeonTheme.neonOrange),
                          ],
                          const Divider(height: 1, color: Colors.white10),
                          _buildInfoRow(Icons.person_rounded, 'Trainer', trainerName, NeonTheme.neonPink),
                          const Divider(height: 1, color: Colors.white10),
                          _buildInfoRow(Icons.location_on_rounded, 'Location', location, NeonTheme.neonGreen),
                          if (amount > 0) ...[
                            const Divider(height: 1, color: Colors.white10),
                            _buildInfoRow(Icons.payment_rounded, 'Amount', '₹${(amount as num).toStringAsFixed(2)}', NeonTheme.neonYellow),
                          ],
                        ],
                      ),
                    ),

                    if (notes.isNotEmpty) ...[
                      SizedBox(height: 24.h),
                      Text(
                        'Notes',
                        style: NeonTheme.headlineSmall.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Container(
                        padding: EdgeInsets.all(20.w),
                        decoration: NeonTheme.modernCard(),
                        child: Text(
                          notes,
                          style: NeonTheme.bodyMedium.copyWith(
                            fontSize: 14.sp,
                            color: NeonTheme.textSecondary,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],

                    SizedBox(height: 32.h),

                    // Actions
                    if (status == 'pending' || status == 'confirmed')
                      Obx(() => SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isCancelling.value ? null : _cancelBooking,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: NeonTheme.error,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                          ),
                          child: _isCancelling.value
                              ? SizedBox(
                                  height: 24.h,
                                  width: 24.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.cancel_rounded, size: 24.sp),
                                    SizedBox(width: 12.w),
                                    Text(
                                      'Cancel Booking',
                                      style: NeonTheme.titleMedium.copyWith(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      )),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, Color color) {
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

  String _formatDate(String dateString) {
    if (dateString.isEmpty) return 'N/A';
    try {
      return DateFormat('EEEE, MMM dd, yyyy').format(DateTime.parse(dateString));
    } catch (e) {
      return dateString;
    }
  }

  String _formatTime(String timeString) {
    if (timeString.isEmpty) return 'N/A';
    try {
      if (timeString.contains(':')) {
        final parts = timeString.split(':');
        if (parts.length >= 2) {
          final hour = int.tryParse(parts[0]) ?? 0;
          final minute = int.tryParse(parts[1]) ?? 0;
          final time = TimeOfDay(hour: hour, minute: minute);
          return time.format(context);
        }
      }
      return timeString;
    } catch (e) {
      return timeString;
    }
  }
}
