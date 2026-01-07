import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  final RxList<dynamic> _bookings = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final RxString _viewMode = 'calendar'.obs; // 'calendar' or 'list'
  final Rx<DateTime> _focusedDay = DateTime.now().obs;
  final Rx<DateTime> _selectedDay = DateTime.now().obs;
  final Rx<DateTime> _currentWeek = DateTime.now().obs;
  final RxString _selectedService = 'all'.obs;
  final TextEditingController _searchController = TextEditingController();

  final Map<DateTime, List<dynamic>> _bookingsByDate = {};

  @override
  void initState() {
    super.initState();
    _focusedDay.value = DateTime.now();
    _selectedDay.value = DateTime.now();
    _currentWeek.value = DateTime.now();
    _fetchBookings();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

      // Fetch bookings for the current week
      final startDate = _getStartOfWeek(_currentWeek.value);
      final endDate = _getEndOfWeek(_currentWeek.value);
      
      final response = await api.frontDeskApi.getBookings(
        params: {
          'member_id': memberId,
          'date_from': DateFormat('yyyy-MM-dd').format(startDate),
          'date_to': DateFormat('yyyy-MM-dd').format(endDate),
        },
      );
      
      List<dynamic> bookingsList = [];
      if (response is List) {
        bookingsList = (response as List).map((e) => e as Map<String, dynamic>).toList();
      } else if (response is Map) {
        final data = (response as Map<String, dynamic>)['data'];
        if (data != null && data is List) {
          bookingsList = (data as List).map((e) => e as Map<String, dynamic>).toList();
        }
      }
      
      // Group bookings by date
      _bookingsByDate.clear();
      for (var booking in bookingsList) {
        final dateStr = booking['booking_date'] ?? booking['date'] ?? booking['created_at'];
        if (dateStr != null) {
          try {
            final date = DateTime.parse(dateStr.toString());
            final dateOnly = DateTime(date.year, date.month, date.day);
            if (_bookingsByDate[dateOnly] == null) {
              _bookingsByDate[dateOnly] = [];
            }
            _bookingsByDate[dateOnly]!.add(booking);
          } catch (e) {
            // Skip invalid dates
          }
        }
      }
      
      _bookings.value = bookingsList;
    } catch (e) {
      _bookings.value = [];
      Get.snackbar('Error', 'Failed to fetch bookings: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  DateTime _getStartOfWeek(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  DateTime _getEndOfWeek(DateTime date) {
    return date.add(Duration(days: 7 - date.weekday));
  }

  List<dynamic> _getBookingsForDay(DateTime day) {
    final dateOnly = DateTime(day.year, day.month, day.day);
    return _bookingsByDate[dateOnly] ?? [];
  }

  List<dynamic> get _filteredBookings {
    var filtered = _bookings.toList();
    
    if (_selectedService.value != 'all') {
      filtered = filtered.where((b) => 
        (b['service_type'] ?? '').toString().toLowerCase() == _selectedService.value.toLowerCase()
      ).toList();
    }
    
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered.where((b) {
        final serviceType = (b['service_type'] ?? '').toString().toLowerCase();
        final therapistName = (b['therapist_name'] ?? '').toString().toLowerCase();
        return serviceType.contains(query) || therapistName.contains(query);
      }).toList();
    }
    
    return filtered;
  }

  List<String> get _serviceTypes {
    final services = <String>{'all'};
    for (var booking in _bookings) {
      final service = booking['service_type']?.toString();
      if (service != null && service.isNotEmpty) {
        services.add(service);
      }
    }
    return services.toList();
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

        return RefreshIndicator(
          onRefresh: _fetchBookings,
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
                        NeonTheme.neonBlue.withOpacity(0.3),
                        NeonTheme.neonPurple.withOpacity(0.3),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.neonGreen.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.calendar_today_rounded,
                          color: NeonTheme.neonGreen,
                          size: 28.sp,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MY BOOKINGS',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Manage your appointments',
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

              // Filters and Controls
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                  child: Column(
                    children: [
                      // Search and Filter Row
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.bgCard,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(color: Colors.white.withOpacity(0.1)),
                              ),
                              child: TextField(
                                controller: _searchController,
                                onChanged: (_) => setState(() {}),
                                style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textPrimary),
                                decoration: InputDecoration(
                                  hintText: 'Search bookings...',
                                  hintStyle: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                                  border: InputBorder.none,
                                  icon: Icon(Icons.search_rounded, color: NeonTheme.textSecondary, size: 24.sp),
                                  suffixIcon: _searchController.text.isNotEmpty
                                      ? IconButton(
                                          icon: Icon(Icons.clear_rounded, color: NeonTheme.textSecondary, size: 20.sp),
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() {});
                                          },
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.bgCard,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(color: Colors.white.withOpacity(0.1)),
                            ),
                            child: DropdownButton<String>(
                              value: _selectedService.value,
                              onChanged: (value) => _selectedService.value = value ?? 'all',
                              underline: const SizedBox(),
                              dropdownColor: NeonTheme.bgCard,
                              style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textPrimary),
                              items: _serviceTypes.map((service) {
                                return DropdownMenuItem(
                                  value: service,
                                  child: Text(service.toUpperCase()),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: 16.h),
                      
                      // View Mode Toggle and Week Navigation
                      Row(
                        children: [
                          // View Mode Toggle
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.all(4.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.bgCard,
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => _viewMode.value = 'calendar',
                                      child: Container(
                                        padding: EdgeInsets.symmetric(vertical: 10.h),
                                        decoration: BoxDecoration(
                                          color: _viewMode.value == 'calendar'
                                              ? NeonTheme.neonGreen
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(8.r),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.calendar_today_rounded,
                                              size: 18.sp,
                                              color: _viewMode.value == 'calendar'
                                                  ? Colors.black
                                                  : NeonTheme.textSecondary,
                                            ),
                                            SizedBox(width: 6.w),
                                            Text(
                                              'Calendar',
                                              style: NeonTheme.labelMedium.copyWith(
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w700,
                                                color: _viewMode.value == 'calendar'
                                                    ? Colors.black
                                                    : NeonTheme.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () => _viewMode.value = 'list',
                                      child: Container(
                                        padding: EdgeInsets.symmetric(vertical: 10.h),
                                        decoration: BoxDecoration(
                                          color: _viewMode.value == 'list'
                                              ? NeonTheme.neonGreen
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(8.r),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.list_rounded,
                                              size: 18.sp,
                                              color: _viewMode.value == 'list'
                                                  ? Colors.black
                                                  : NeonTheme.textSecondary,
                                            ),
                                            SizedBox(width: 6.w),
                                            Text(
                                              'List',
                                              style: NeonTheme.labelMedium.copyWith(
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w700,
                                                color: _viewMode.value == 'list'
                                                    ? Colors.black
                                                    : NeonTheme.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          SizedBox(width: 12.w),
                          
                          // Week Navigation
                          Row(
                            children: [
                              IconButton(
                                onPressed: () {
                                  _currentWeek.value = _currentWeek.value.subtract(const Duration(days: 7));
                                  _fetchBookings();
                                },
                                icon: Icon(Icons.chevron_left_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                              ),
                              GestureDetector(
                                onTap: () {
                                  _currentWeek.value = DateTime.now();
                                  _focusedDay.value = DateTime.now();
                                  _selectedDay.value = DateTime.now();
                                  _fetchBookings();
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                                  decoration: BoxDecoration(
                                    color: NeonTheme.bgCard,
                                    borderRadius: BorderRadius.circular(8.r),
                                  ),
                                  child: Text(
                                    'Today',
                                    style: NeonTheme.labelMedium.copyWith(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  _currentWeek.value = _currentWeek.value.add(const Duration(days: 7));
                                  _fetchBookings();
                                },
                                icon: Icon(Icons.chevron_right_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Week Calendar Grid View
              if (_viewMode.value == 'calendar')
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(20.w),
                    child: _buildWeekCalendarGrid(),
                  ),
                ),

              // List View
              if (_viewMode.value == 'list')
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final booking = _filteredBookings[index];
                      return Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
                        child: _buildBookingCard(booking),
                      );
                    },
                    childCount: _filteredBookings.length,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildWeekCalendarGrid() {
    final weekDays = List.generate(7, (index) {
      return _getStartOfWeek(_currentWeek.value).add(Duration(days: index));
    });

    // Generate time slots (6 AM to 10 PM, every 30 minutes)
    final timeSlots = <String>[];
    for (int hour = 6; hour <= 22; hour++) {
      for (int minute = 0; minute < 60; minute += 30) {
        timeSlots.add('${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}:00');
      }
    }

    return PremiumCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          // Week Header
          Container(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              color: NeonTheme.bgCardLight,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            ),
            child: Row(
              children: [
                SizedBox(width: 80.w),
                ...weekDays.map((day) {
                  final isToday = isSameDay(day, DateTime.now());
                  return Expanded(
                    child: Column(
                      children: [
                        Text(
                          DateFormat('EEE').format(day),
                          style: NeonTheme.bodySmall.copyWith(
                            fontSize: 11.sp,
                            color: NeonTheme.textSecondary,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Container(
                          width: 32.w,
                          height: 32.w,
                          decoration: BoxDecoration(
                            color: isToday ? NeonTheme.neonGreen : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              DateFormat('d').format(day),
                              style: NeonTheme.bodyMedium.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w700,
                                color: isToday ? Colors.black : NeonTheme.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          
          // Time Slots Grid
          Container(
            constraints: BoxConstraints(maxHeight: 600.h),
            child: SingleChildScrollView(
              child: Column(
                children: timeSlots.map((timeSlot) {
                  return Container(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.white.withOpacity(0.1),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        // Time Column
                        SizedBox(
                          width: 80.w,
                          child: Text(
                            timeSlot.substring(0, 5),
                            style: NeonTheme.bodySmall.copyWith(
                              fontSize: 11.sp,
                              color: NeonTheme.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        // Day Columns
                        ...weekDays.map((day) {
                          final dayBookings = _getBookingsForDay(day);
                          final slotBookings = dayBookings.where((b) {
                            final startTime = b['start_time'] ?? b['time'] ?? '';
                            return startTime.toString().startsWith(timeSlot.substring(0, 5));
                          }).toList();
                          
                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                _selectedDay.value = day;
                                if (slotBookings.isEmpty) {
                                  _showCreateBookingDialog(day, timeSlot);
                                } else {
                                  // Show existing bookings
                                  if (slotBookings.length == 1) {
                                    Get.toNamed(
                                      AppRoutes.memberBookingDetail,
                                      arguments: slotBookings.first['id'] ?? slotBookings.first,
                                    );
                                  }
                                }
                              },
                              child: Container(
                                margin: EdgeInsets.symmetric(horizontal: 2.w),
                                padding: EdgeInsets.all(4.w),
                                decoration: BoxDecoration(
                                  color: slotBookings.isNotEmpty
                                      ? NeonTheme.neonBlue.withOpacity(0.2)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8.r),
                                  border: Border.all(
                                    color: slotBookings.isNotEmpty
                                        ? NeonTheme.neonBlue
                                        : Colors.transparent,
                                    width: 1,
                                  ),
                                ),
                                child: slotBookings.isEmpty
                                    ? const SizedBox.shrink()
                                    : Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: slotBookings.take(2).map((booking) {
                                          return GestureDetector(
                                            onTap: () => Get.toNamed(
                                              AppRoutes.memberBookingDetail,
                                              arguments: booking['id'] ?? booking,
                                            ),
                                            child: Container(
                                              margin: EdgeInsets.only(bottom: 4.h),
                                              padding: EdgeInsets.all(6.w),
                                              decoration: BoxDecoration(
                                                color: NeonTheme.neonBlue.withOpacity(0.3),
                                                borderRadius: BorderRadius.circular(6.r),
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    booking['service_type'] ?? 'Service',
                                                    style: NeonTheme.labelSmall.copyWith(
                                                      fontSize: 9.sp,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  if (booking['therapist_name'] != null)
                                                    Text(
                                                      booking['therapist_name'],
                                                      style: NeonTheme.labelSmall.copyWith(
                                                        fontSize: 8.sp,
                                                        color: NeonTheme.textSecondary,
                                                      ),
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(dynamic booking) {
    final serviceType = booking['service_type'] ?? booking['type'] ?? 'Service';
    final date = booking['booking_date'] ?? booking['date'] ?? booking['created_at'];
    final startTime = booking['start_time'] ?? booking['time'] ?? '';
    final endTime = booking['end_time'] ?? '';
    final status = (booking['status'] ?? 'pending').toString().toLowerCase();
    final therapistName = booking['therapist_name'] ?? booking['trainer'] ?? 'N/A';
    final locationName = booking['location_name'] ?? booking['location'] ?? 'N/A';

    Color statusColor = NeonTheme.neonGreen;
    String statusText = 'CONFIRMED';
    IconData statusIcon = Icons.check_circle_rounded;
    
    if (status == 'completed') {
      statusColor = NeonTheme.neonBlue;
      statusText = 'COMPLETED';
    } else if (status == 'pending') {
      statusColor = NeonTheme.neonYellow;
      statusText = 'PENDING';
      statusIcon = Icons.access_time_rounded;
    } else if (status == 'cancelled') {
      statusColor = NeonTheme.error;
      statusText = 'CANCELLED';
      statusIcon = Icons.cancel_rounded;
    }

    String formattedDate = 'N/A';
    String formattedTime = startTime.toString();
    
    if (date != null) {
      try {
        final bookingDate = DateTime.parse(date.toString());
        formattedDate = DateFormat('MMM dd, yyyy').format(bookingDate);
        if (startTime.toString().isEmpty) {
          formattedTime = DateFormat('hh:mm a').format(bookingDate);
        } else {
          formattedTime = startTime.toString().substring(0, 5);
          if (endTime.toString().isNotEmpty) {
            formattedTime += ' - ${endTime.toString().substring(0, 5)}';
          }
        }
      } catch (e) {
        formattedDate = date.toString();
      }
    }

    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.memberBookingDetail, arguments: booking['id'] ?? booking),
      child: PremiumCard(
        padding: EdgeInsets.all(20.w),
        accentColor: statusColor,
        borderRadius: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        serviceType,
                        style: NeonTheme.headlineSmall.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(100.r),
                          border: Border.all(color: statusColor.withOpacity(0.5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 12.sp, color: statusColor),
                            SizedBox(width: 6.w),
                            Text(
                              statusText,
                              style: NeonTheme.labelSmall.copyWith(
                                fontSize: 10.sp,
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 60.w,
                  height: 60.w,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [statusColor, statusColor.withOpacity(0.7)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.calendar_today_rounded,
                    color: Colors.white,
                    size: 28.sp,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),
            _buildDetailRow(Icons.calendar_today_rounded, 'Date', formattedDate),
            SizedBox(height: 12.h),
            _buildDetailRow(Icons.access_time_rounded, 'Time', formattedTime),
            SizedBox(height: 12.h),
            _buildDetailRow(Icons.person_rounded, 'Therapist', therapistName),
            SizedBox(height: 12.h),
            _buildDetailRow(Icons.location_on_rounded, 'Location', locationName),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 18.sp, color: NeonTheme.textSecondary),
        SizedBox(width: 12.w),
        Text(
          '$label: ',
          style: NeonTheme.bodyMedium.copyWith(
            fontSize: 13.sp,
            color: NeonTheme.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: NeonTheme.bodyMedium.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Future<void> _showCreateBookingDialog(DateTime selectedDate, String timeSlot) async {
    final authController = Get.find<AuthController>();
    final memberId = authController.currentUser?.id;
    
    if (memberId == null) {
      Get.snackbar('Error', 'Member ID not found');
      return;
    }

    // Fetch available services
    List<dynamic> availableServices = [];
    try {
      availableServices = await api.bookingsApi.getAvailableServices();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load services: $e');
      return;
    }

    String? selectedService;
    String notes = '';

    await Get.dialog(
      Dialog(
        backgroundColor: NeonTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        child: Container(
          padding: EdgeInsets.all(24.w),
          constraints: BoxConstraints(maxWidth: 400.w),
          child: StatefulBuilder(
            builder: (context, setState) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Create Booking',
                  style: NeonTheme.headlineSmall.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  '${DateFormat('MMM dd, yyyy').format(selectedDate)} at ${timeSlot.substring(0, 5)}',
                  style: NeonTheme.bodyMedium.copyWith(
                    color: NeonTheme.textSecondary,
                  ),
                ),
                SizedBox(height: 24.h),
                DropdownButtonFormField<String>(
                  value: selectedService,
                  decoration: InputDecoration(
                    labelText: 'Service Type',
                    labelStyle: NeonTheme.bodySmall.copyWith(color: NeonTheme.textSecondary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: NeonTheme.textSecondary.withOpacity(0.3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: NeonTheme.textSecondary.withOpacity(0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: NeonTheme.neonGreen),
                    ),
                    filled: true,
                    fillColor: NeonTheme.bgCardLight,
                  ),
                  dropdownColor: NeonTheme.bgCard,
                  style: NeonTheme.bodyMedium,
                  items: availableServices.map((service) {
                    final serviceName = service['name'] ?? service['service_type'] ?? service.toString();
                    final serviceValue = service['service_type'] ?? service['id'] ?? service.toString();
                    return DropdownMenuItem<String>(
                      value: serviceValue.toString(),
                      child: Text(serviceName.toString()),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedService = value;
                    });
                  },
                ),
                SizedBox(height: 16.h),
                TextField(
                  onChanged: (value) => notes = value,
                  decoration: InputDecoration(
                    labelText: 'Notes (Optional)',
                    labelStyle: NeonTheme.bodySmall.copyWith(color: NeonTheme.textSecondary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: NeonTheme.textSecondary.withOpacity(0.3)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: NeonTheme.textSecondary.withOpacity(0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: NeonTheme.neonGreen),
                    ),
                    filled: true,
                    fillColor: NeonTheme.bgCardLight,
                  ),
                  style: NeonTheme.bodyMedium,
                  maxLines: 3,
                ),
                SizedBox(height: 24.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: Text(
                        'Cancel',
                        style: NeonTheme.labelMedium.copyWith(color: NeonTheme.textSecondary),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    ElevatedButton(
                      onPressed: selectedService == null
                          ? null
                          : () async {
                              try {
                                final bookingData = {
                                  'member_id': memberId,
                                  'service_type': selectedService,
                                  'booking_date': DateFormat('yyyy-MM-dd').format(selectedDate),
                                  'start_time': timeSlot,
                                  'status': 'pending',
                                  'booking_source': 'member_app',
                                  if (notes.isNotEmpty) 'notes': notes,
                                };

                                await api.bookingsApi.create(bookingData);
                                Get.back();
                                Get.snackbar(
                                  'Success',
                                  'Booking created successfully',
                                  snackPosition: SnackPosition.TOP,
                                  backgroundColor: NeonTheme.neonGreen,
                                  colorText: NeonTheme.textPrimary,
                                );
                                _fetchBookings();
                              } catch (e) {
                                Get.snackbar(
                                  'Error',
                                  'Failed to create booking: $e',
                                  snackPosition: SnackPosition.TOP,
                                  backgroundColor: NeonTheme.error,
                                  colorText: NeonTheme.textPrimary,
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: NeonTheme.neonGreen,
                        disabledBackgroundColor: NeonTheme.textTertiary,
                      ),
                      child: Text(
                        'Create',
                        style: NeonTheme.labelMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
