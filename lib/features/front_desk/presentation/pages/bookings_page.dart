import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class FrontDeskBookingsPage extends StatefulWidget {
  const FrontDeskBookingsPage({super.key});

  @override
  State<FrontDeskBookingsPage> createState() => _FrontDeskBookingsPageState();
}

class _FrontDeskBookingsPageState extends State<FrontDeskBookingsPage> {
  final RxList<dynamic> _bookings = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final RxBool _showForm = false.obs;
  final RxString _filter = 'all'.obs;
  final TextEditingController _memberIdController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeSlotController = TextEditingController();
  final RxString _serviceType = 'swimming'.obs;

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _fetchBookings();
  }

  @override
  void dispose() {
    _memberIdController.dispose();
    _dateController.dispose();
    _timeSlotController.dispose();
    super.dispose();
  }

  Future<void> _fetchBookings() async {
    _isLoading.value = true;
    try {
      print('📡 Fetching bookings (filter: ${_filter.value})...');
      final params = _filter.value == 'all' ? null : {'status': _filter.value};
      final response = await api.frontDeskApi.getBookings(params: params);
      print('✅ Bookings response: ${response.runtimeType}');
      
      if (response is List) {
        _bookings.value = response;
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          _bookings.value = data != null && data is List ? data : <dynamic>[];
        } catch (e) {
          print('❌ Error parsing bookings: $e');
          _bookings.value = <dynamic>[];
        }
      }
      print('✅ Parsed ${_bookings.length} bookings');
    } catch (e) {
      print('❌ Error fetching bookings: $e');
      Get.snackbar('Error', 'Failed to fetch bookings: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _createBooking() async {
    if (_memberIdController.text.isEmpty || _timeSlotController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill all required fields.');
      return;
    }

    try {
      final payload = {
        'member_id': _memberIdController.text,
        'service_type': _serviceType.value,
        'date': _dateController.text,
        'time_slot': _timeSlotController.text,
        'status': 'confirmed',
      };
      await api.frontDeskApi.createBooking(payload);
      Get.snackbar('Success', 'Booking created successfully!');
      _showForm.value = false;
      _clearForm();
      _fetchBookings();
    } catch (e) {
      Get.snackbar('Error', 'Failed to create booking: $e');
    }
  }

  void _clearForm() {
    _memberIdController.clear();
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _timeSlotController.clear();
    _serviceType.value = 'swimming';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showForm.value = !_showForm.value,
        backgroundColor: NeonTheme.neonGreen,
        icon: Icon(Icons.add_rounded, color: Colors.black),
        label: Text(
          'New Booking',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14.sp),
        ),
      ),
      body: SafeArea(
        child: Obx(() {
          if (_isLoading.value) {
            return Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue));
          }

          final confirmedBookings = _bookings.where((b) => (b['status'] ?? '').toString().toLowerCase() == 'confirmed').toList();
          final completedBookings = _bookings.where((b) => (b['status'] ?? '').toString().toLowerCase() == 'completed').toList();
          final cancelledBookings = _bookings.where((b) => (b['status'] ?? '').toString().toLowerCase() == 'cancelled').toList();

          return RefreshIndicator(
          onRefresh: _fetchBookings,
          color: NeonTheme.neonBlue,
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
                          color: NeonTheme.neonBlue.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.event_available_rounded,
                          color: NeonTheme.neonBlue,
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
                              'SLOT BOOKINGS',
                              style: NeonTheme.headlineSmall.copyWith(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.w900,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              'Manage service bookings',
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
              // Filter Tabs
              SliverToBoxAdapter(
                child: Container(
                  margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    children: [
                      Expanded(child: _buildFilterTab('all', 'All', _bookings.length)),
                      Expanded(child: _buildFilterTab('confirmed', 'Confirmed', confirmedBookings.length)),
                      Expanded(child: _buildFilterTab('completed', 'Completed', completedBookings.length)),
                      Expanded(child: _buildFilterTab('cancelled', 'Cancelled', cancelledBookings.length)),
                    ],
                  ),
                ),
              ),
              // Create Booking Form
              SliverToBoxAdapter(
                child: Obx(() => _showForm.value
                    ? Container(
                        margin: EdgeInsets.only(bottom: 16.h),
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          color: NeonTheme.bgCard,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(color: NeonTheme.bgCardLight, width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Create New Booking', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.white)),
                            SizedBox(height: 16.h),
                            _buildFormField(
                              controller: _memberIdController,
                              hintText: 'Member ID',
                              icon: Icons.person_rounded,
                            ),
                            SizedBox(height: 12.h),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: DropdownButtonFormField<String>(
                                value: _serviceType.value,
                                decoration: InputDecoration(
                                  labelText: 'Service Type',
                                  labelStyle: TextStyle(color: NeonTheme.textSecondary),
                                  border: InputBorder.none,
                                ),
                                dropdownColor: Colors.white,
                                style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
                                items: const [
                                  DropdownMenuItem(value: 'swimming', child: Text('Swimming')),
                                  DropdownMenuItem(value: 'massage', child: Text('Massage')),
                                  DropdownMenuItem(value: 'pt', child: Text('PT Session')),
                                  DropdownMenuItem(value: 'nutrition', child: Text('Nutrition')),
                                ],
                                onChanged: (value) => _serviceType.value = value ?? 'swimming',
                              ),
                            ),
                            SizedBox(height: 12.h),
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
                                          primary: NeonTheme.neonBlue,
                                          surface: NeonTheme.bgCard,
                                        ),
                                      ),
                                      child: child!,
                                    );
                                  },
                                );
                                if (date != null) {
                                  _dateController.text = DateFormat('yyyy-MM-dd').format(date);
                                }
                              },
                              child: AbsorbPointer(
                                child: _buildFormField(
                                  controller: _dateController,
                                  hintText: 'Date',
                                  icon: Icons.calendar_today_rounded,
                                ),
                              ),
                            ),
                            SizedBox(height: 12.h),
                            _buildFormField(
                              controller: _timeSlotController,
                              hintText: 'Time Slot (HH:mm)',
                              icon: Icons.access_time_rounded,
                            ),
                            SizedBox(height: 20.h),
                            ElevatedButton(
                              onPressed: _createBooking,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: NeonTheme.neonBlue,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                                minimumSize: Size(double.infinity, 0),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.check_rounded, size: 20.sp),
                                  SizedBox(width: 8.w),
                                  Text('Create Booking', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink()),
              ),
              // Bookings List
              Obx(() {
                final filteredBookings = _filter.value == 'all'
                    ? _bookings
                    : _filter.value == 'confirmed'
                        ? confirmedBookings
                        : _filter.value == 'completed'
                            ? completedBookings
                            : cancelledBookings;

                if (filteredBookings.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Container(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                      child: PremiumCard(
                        padding: EdgeInsets.all(40.w),
                        borderRadius: 20.0,
                        accentColor: NeonTheme.neonBlue,
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.event_busy_outlined, size: 64.sp, color: NeonTheme.textSecondary),
                              SizedBox(height: 16.h),
                              Text('No bookings found', style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      return Padding(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                        child: _buildBookingCard(filteredBookings[index] as Map<String, dynamic>),
                      );
                    },
                    childCount: filteredBookings.length,
                  ),
                );
              }),
              // Bottom padding for FAB
              SliverToBoxAdapter(child: SizedBox(height: 80.h)),
            ],
          ),
        )
        ;
        }),
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: TextFormField(
        controller: controller,
        style: TextStyle(color: NeonTheme.textPrimary, fontSize: 15.sp),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: NeonTheme.textSecondary),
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

  Widget _buildFilterTab(String filter, String label, int count) {
    return GestureDetector(
      onTap: () {
        _filter.value = filter;
        _fetchBookings();
      },
      child: Obx(() => Container(
            padding: EdgeInsets.symmetric(vertical: 14.h),
            decoration: BoxDecoration(
              color: _filter.value == filter ? NeonTheme.neonBlue : Colors.transparent,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: _filter.value == filter ? Colors.white : NeonTheme.textSecondary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: _filter.value == filter ? Colors.white : Colors.white,
                  ),
                ),
              ],
            ),
          )),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final serviceType = (booking['service_type'] ?? 'unknown').toString();
    final date = booking['date'] ?? booking['slot_date'] ?? 'N/A';
    final timeSlot = booking['time_slot'] ?? booking['start_time'] ?? 'N/A';
    final status = (booking['status'] ?? 'confirmed').toString().toLowerCase();
    final memberId = booking['member_id'] ?? booking['member']?['id'] ?? 'N/A';

    Color statusColor;
    IconData serviceIcon;
    Color serviceColor;

    switch (serviceType.toLowerCase()) {
      case 'swimming':
        serviceIcon = Icons.pool_rounded;
        serviceColor = NeonTheme.neonBlue;
        break;
      case 'massage':
        serviceIcon = Icons.spa_rounded;
        serviceColor = NeonTheme.neonPurple;
        break;
      case 'pt':
        serviceIcon = Icons.fitness_center_rounded;
        serviceColor = NeonTheme.neonOrange;
        break;
      case 'nutrition':
        serviceIcon = Icons.restaurant_menu_rounded;
        serviceColor = NeonTheme.neonGreen;
        break;
      default:
        serviceIcon = Icons.event_rounded;
        serviceColor = NeonTheme.textSecondary;
    }

    switch (status) {
      case 'confirmed':
        statusColor = NeonTheme.neonGreen;
        break;
      case 'completed':
        statusColor = NeonTheme.neonBlue;
        break;
      case 'cancelled':
        statusColor = NeonTheme.warning;
        break;
      default:
        statusColor = NeonTheme.textSecondary;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: serviceColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: serviceColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(serviceIcon, color: serviceColor, size: 28.sp),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    serviceType.toUpperCase(),
                    style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: 6.h),
                Expanded(
                  child: Text(
                    'Member: $memberId',
                    style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 12.sp, color: NeonTheme.textSecondary),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        '$date',
                        style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Icon(Icons.access_time_rounded, size: 12.sp, color: NeonTheme.textSecondary),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        '$timeSlot',
                        style: TextStyle(fontSize: 12.sp, color: NeonTheme.textSecondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child:                 Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
          ),
        ],
      ),
    );
  }
}
