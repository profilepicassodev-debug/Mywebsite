import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/providers/auth_controller.dart';
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/widgets/service_card.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> with SingleTickerProviderStateMixin {
  final RxList<dynamic> _bookings = <dynamic>[].obs;
  final RxList<dynamic> _availableServices = <dynamic>[].obs;
  final RxList<dynamic> _availableSlots = <dynamic>[].obs;
  final RxList<dynamic> _availableStaff = <dynamic>[].obs; // Trainers/Therapists
  final RxBool _isLoading = true.obs;
  final RxBool _isLoadingSlots = false.obs;
  final RxBool _isLoadingStaff = false.obs;
  final RxString _selectedService = ''.obs;
  final RxString _selectedTherapistId = ''.obs; // Selected therapist/trainer ID
  final Rx<DateTime> _selectedDate = DateTime.now().obs;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  late TabController _tabController;
  int _currentTabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _currentTabIndex = _tabController.index;
      });
    });
    _fetchBookings();
    _fetchAvailableServices();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _fetchBookings() async {
    _isLoading.value = true;
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      
      if (memberId == null) {
        Get.snackbar('Error', 'Member ID not found');
        _isLoading.value = false;
        return;
      }

      final response = await api.bookingsApi.getAll(
        params: {
          'member_id': memberId,
          'date_from': DateFormat('yyyy-MM-dd').format(DateTime.now().subtract(const Duration(days: 30))),
          'date_to': DateFormat('yyyy-MM-dd').format(DateTime.now().add(const Duration(days: 30))),
        },
      );
      
      List<dynamic> bookingsList = [];
      if (response is List) {
        bookingsList = response.map((e) => e as Map<String, dynamic>).toList();
      } else if (response is Map) {
        final responseMap = response as Map<String, dynamic>;
        final data = responseMap['data'];
        if (data != null && data is List) {
          bookingsList = data.map((e) => e as Map<String, dynamic>).toList();
        }
      }
      
      // Sort by date (upcoming first)
      bookingsList.sort((a, b) {
        final dateA = a['booking_date'] ?? a['date'] ?? a['created_at'];
        final dateB = b['booking_date'] ?? b['date'] ?? b['created_at'];
        if (dateA == null || dateB == null) return 0;
        try {
          return DateTime.parse(dateA.toString()).compareTo(DateTime.parse(dateB.toString()));
        } catch (e) {
          return 0;
        }
      });
      
      _bookings.value = bookingsList;
    } catch (e) {
      _bookings.value = [];
      Get.snackbar('Error', 'Failed to fetch bookings: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> _fetchAvailableServices() async {
    try {
      final authController = Get.find<AuthController>();
      final locationId = authController.currentUser?.locationId;
      
      debugPrint('🔵 Fetching available services for location: $locationId');
      
      final services = await api.bookingsApi.getAvailableServices(locationId: locationId);
      
      debugPrint('🔵 Services API response type: ${services.runtimeType}');
      debugPrint('🔵 Services API response: $services');
      
      List<dynamic> servicesList = [];
      if (services is List) {
        servicesList = services as List<dynamic>;
      } else if (services is Map) {
        final Map<dynamic, dynamic> servicesMap = services as Map<dynamic, dynamic>;
        final data = servicesMap['data'];
        if (data != null && data is List) {
          servicesList = data as List<dynamic>;
        } else if (servicesMap['services'] is List) {
          servicesList = servicesMap['services'] as List<dynamic>;
        } else if (servicesMap['service_types'] is List) {
          servicesList = servicesMap['service_types'] as List<dynamic>;
        }
      }
      
      debugPrint('🔵 Processed services list: ${servicesList.length} services');
      
      // If services list is empty, try to create default services from common types
      if (servicesList.isEmpty) {
        debugPrint('⚠️ No services available from API, creating default services');
        servicesList = [
          {'service_type': 'personal_training', 'name': 'Personal Training', 'display_name': 'Personal Training'},
          {'service_type': 'massage', 'name': 'Massage', 'display_name': 'Massage Therapy'},
          {'service_type': 'physiotherapy', 'name': 'Physiotherapy', 'display_name': 'Physiotherapy'},
          {'service_type': 'swimming', 'name': 'Swimming', 'display_name': 'Swimming Pool'},
          {'service_type': 'spa', 'name': 'Spa', 'display_name': 'Spa Services'},
        ];
        debugPrint('🔵 Created ${servicesList.length} default services');
      }
      
      _availableServices.value = servicesList;
    } catch (e, stackTrace) {
      debugPrint('❌ Error fetching services: $e');
      debugPrint('❌ Stack trace: $stackTrace');
      _availableServices.value = [];
      // Only show error if it's not a silent failure
      if (e.toString().contains('Exception') || e.toString().contains('Error')) {
        Get.snackbar(
          'Error',
          'Failed to load services: ${e.toString()}',
          backgroundColor: NeonTheme.error.withOpacity(0.9),
          colorText: Colors.white,
        );
      }
    }
  }

  Future<void> _fetchAvailableStaff() async {
    if (_selectedService.value.isEmpty) {
      _availableStaff.value = [];
      return;
    }
    
    _isLoadingStaff.value = true;
    try {
      final authController = Get.find<AuthController>();
      final locationId = authController.currentUser?.locationId;
      
      // Fetch all staff and filter by service type relevance
      final staff = await api.staffApi.getAll(
        params: locationId != null ? {'location_id': locationId} : null,
      );
      
      List<dynamic> staffList = [];
      if (staff is List) {
        staffList = staff as List<dynamic>;
      } else if (staff is Map) {
        final data = (staff as Map)['data'];
        if (data is List) {
          staffList = data as List<dynamic>;
        }
      }
      
      // Filter staff based on service type
      final serviceLower = _selectedService.value.toLowerCase();
      if (serviceLower.contains('massage') || serviceLower.contains('physiotherapy') || serviceLower.contains('physio')) {
        // For massage/physio, get therapists
        staffList = staffList.where((s) {
          final role = (s['role'] ?? '').toString().toLowerCase();
          return role.contains('therapist') || 
                 role.contains('massage') || 
                 role.contains('physio') ||
                 role.contains('trainer');
        }).toList();
      } else if (serviceLower.contains('training') || serviceLower.contains('personal')) {
        // For personal training, get trainers
        staffList = staffList.where((s) {
          final role = (s['role'] ?? '').toString().toLowerCase();
          return role.contains('trainer') || 
                 role.contains('pt') ||
                 role.contains('fitness');
        }).toList();
      } else {
        // For other services (swimming, spa, nutrition), include all relevant staff
        staffList = staffList.where((s) {
          final role = (s['role'] ?? '').toString().toLowerCase();
          return role.contains('trainer') || 
                 role.contains('therapist') ||
                 role.contains('instructor') ||
                 role.contains('coach');
        }).toList();
      }
      
      // Also check if slots have therapist_ids assigned
      final slotsWithTherapists = _availableSlots
          .where((slot) => slot['therapist_id'] != null || slot['trainer_id'] != null)
          .map((slot) => slot['therapist_id'] ?? slot['trainer_id'])
          .toSet();
      
      // Filter staff to only include those with slots (if slots are loaded)
      if (_availableSlots.isNotEmpty && slotsWithTherapists.isNotEmpty) {
        staffList = staffList.where((s) {
          final staffId = (s['id'] ?? s['_id'] ?? '').toString();
          return slotsWithTherapists.contains(staffId);
        }).toList();
      }
      
      // Add "Not assigned" option at the beginning
      _availableStaff.value = [
        {'id': '', 'name': 'Not assigned', 'full_name': 'Not assigned'},
        ...staffList,
      ];
    } catch (e) {
      _availableStaff.value = [
        {'id': '', 'name': 'Not assigned', 'full_name': 'Not assigned'},
      ];
      debugPrint('Error fetching staff: $e');
    } finally {
      _isLoadingStaff.value = false;
    }
  }

  Future<void> _fetchSlots() async {
    if (_selectedService.value.isEmpty) {
      _availableSlots.value = [];
      return;
    }
    
    _isLoadingSlots.value = true;
    try {
      // Generate slots automatically from 8 AM to 9 PM (hourly slots)
      // Each slot is 60 minutes duration
      final slotsList = <Map<String, dynamic>>[];
      
      // Generate slots from 8:00 to 21:00 (9 PM)
      for (int hour = 8; hour <= 21; hour++) {
        final startTime = '${hour.toString().padLeft(2, '0')}:00';
        final endTime = '${(hour + 1).toString().padLeft(2, '0')}:00';
        
        slotsList.add({
          'start_time': startTime,
          'end_time': endTime,
          'duration_minutes': 60,
          'is_available': true,
          'available_count': 999, // Unlimited availability
          'max_capacity': 999,
          'service_type': _selectedService.value,
        });
      }
      
      _availableSlots.value = slotsList;
      debugPrint('🟢 Generated ${slotsList.length} time slots from 8 AM to 9 PM');
    } catch (e) {
      _availableSlots.value = [];
      debugPrint('❌ Error generating slots: $e');
    } finally {
      _isLoadingSlots.value = false;
    }
  }

  Future<void> _bookSlot(Map<String, dynamic> slot) async {
    // First, show booking details and ask for confirmation
    final confirmed = await _showBookingConfirmationDialog(slot);
    if (confirmed != true) return;
    
    // Then, show notes dialog
    final notes = await _showNotesDialog();
    if (notes == null) return;
    
    // Show loading indicator
    Get.dialog(
      Center(
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: NeonTheme.bgCard,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: NeonTheme.neonGreen),
              SizedBox(height: 16.h),
              Text(
                'Creating booking...',
                style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textPrimary),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
    
    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      final locationId = authController.currentUser?.locationId ?? '';
      
      if (memberId == null) {
        Get.back(); // Close loading dialog
        Get.snackbar('Error', 'Member ID not found',
          backgroundColor: NeonTheme.error.withOpacity(0.9),
          colorText: Colors.white,
        );
        return;
      }

      // Default duration is 60 minutes, use slot's duration if available
      int durationMinutes = slot['duration_minutes'] ?? 60;
      if (durationMinutes == 0 || durationMinutes == null) {
        durationMinutes = 60; // Default to 60 minutes
      }
      
      // Calculate end_time from start_time and duration
      String calculatedEndTime = slot['end_time'] ?? '';
      if (calculatedEndTime.isEmpty && slot['start_time'] != null) {
        calculatedEndTime = _calculateEndTime(slot['start_time'].toString(), durationMinutes);
      }

      // Use selected therapist if chosen, otherwise use slot's therapist
      final therapistId = _selectedTherapistId.value.isNotEmpty
          ? _selectedTherapistId.value
          : (slot['therapist_id'] ?? slot['trainer_id']);
      
      final bookingData = {
        'member_id': memberId,
        'location_id': locationId,
        'service_type': _selectedService.value,
        'booking_date': DateFormat('yyyy-MM-dd').format(_selectedDate.value),
        'start_time': slot['start_time'],
        'end_time': calculatedEndTime,
        'therapist_id': therapistId.isNotEmpty ? therapistId : null,
        'duration_minutes': durationMinutes, // Default 60 minutes
        'notes': notes.isNotEmpty ? notes : null,
        'status': 'confirmed',
      };
      
      // Remove null or empty string values
      bookingData.removeWhere((key, value) => value == null || (value is String && value.isEmpty));

      final bookingResult = await api.bookingsApi.create(bookingData);
      
      Get.back(); // Close loading dialog
      
      // Show success notification with booking details
      final bookingId = bookingResult['id'] ?? bookingResult['booking_id'] ?? 'N/A';
      final serviceType = _selectedService.value.toUpperCase();
      final date = DateFormat('MMM dd, yyyy').format(_selectedDate.value);
      final time = '${slot['start_time']} - ${slot['end_time']}';
      
      Get.snackbar(
        '✅ Booking Confirmed!',
        'Your $serviceType booking for $date at $time has been confirmed.\nBooking ID: ${bookingId.toString().substring(0, 8).toUpperCase()}',
        backgroundColor: NeonTheme.neonGreen.withOpacity(0.95),
        colorText: Colors.black,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 5),
        margin: EdgeInsets.all(16.w),
        borderRadius: 12.r,
        icon: Icon(
          Icons.check_circle_rounded,
          color: Colors.black,
          size: 28.sp,
        ),
        isDismissible: true,
        dismissDirection: DismissDirection.horizontal,
        forwardAnimationCurve: Curves.easeOutBack,
        reverseAnimationCurve: Curves.easeInBack,
      );
      
      // Refresh data
      await _fetchBookings();
      await _fetchSlots();
      
      // Switch to My Bookings tab after a short delay
      Future.delayed(const Duration(milliseconds: 500), () {
        _tabController.animateTo(1);
      });
    } catch (e) {
      Get.back(); // Close loading dialog
      Get.snackbar(
        '❌ Booking Failed',
        'Failed to create booking: ${e.toString()}',
        backgroundColor: NeonTheme.error.withOpacity(0.9),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 4),
        icon: Icon(Icons.error_rounded, color: Colors.white, size: 24.sp),
      );
    }
  }

  Future<bool?> _showBookingConfirmationDialog(Map<String, dynamic> slot) async {
    final serviceType = _selectedService.value.toUpperCase();
    final date = DateFormat('EEEE, MMM dd, yyyy').format(_selectedDate.value);
    final time = '${slot['start_time']} - ${slot['end_time']}';
    final therapistName = slot['therapist_name'] ?? 'Available';
    final duration = slot['duration_minutes'] ?? 60;
    final price = slot['price'];
    
    return await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Row(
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
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                'Confirm Booking',
                style: NeonTheme.headlineSmall.copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w900,
                  color: NeonTheme.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Please confirm your booking details:',
                style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
              ),
              SizedBox(height: 20.h),
              _buildConfirmationRow(Icons.category_rounded, 'Service', serviceType, NeonTheme.neonBlue),
              SizedBox(height: 12.h),
              _buildConfirmationRow(Icons.calendar_month_rounded, 'Date', date, NeonTheme.neonPurple),
              SizedBox(height: 12.h),
              _buildConfirmationRow(Icons.access_time_rounded, 'Time', time, NeonTheme.neonOrange),
              SizedBox(height: 12.h),
              _buildConfirmationRow(Icons.person_rounded, 'Therapist', therapistName, NeonTheme.neonGreen),
              SizedBox(height: 12.h),
              _buildConfirmationRow(Icons.timer_rounded, 'Duration', '$duration minutes', NeonTheme.neonPink),
              if (price != null) ...[
                SizedBox(height: 12.h),
                _buildConfirmationRow(Icons.currency_rupee_rounded, 'Price', '₹${price.toStringAsFixed(0)}', NeonTheme.neonYellow),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'Cancel',
              style: NeonTheme.labelMedium.copyWith(
                color: NeonTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: NeonTheme.neonGreen,
              foregroundColor: Colors.black,
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            icon: Icon(Icons.check_circle_rounded, size: 20.sp),
            label: Text(
              'Book Now',
              style: NeonTheme.labelMedium.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.w800,
                fontSize: 14.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(icon, color: color, size: 18.sp),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: NeonTheme.bodySmall.copyWith(
                  color: NeonTheme.textSecondary,
                  fontSize: 11.sp,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: NeonTheme.bodyMedium.copyWith(
                  color: NeonTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<String?> _showNotesDialog() async {
    _notesController.clear();
    return await Get.dialog<String>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Row(
          children: [
            Icon(Icons.note_add_rounded, color: NeonTheme.neonBlue, size: 24.sp),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                'Add Notes (Optional)',
                style: NeonTheme.headlineSmall.copyWith(color: NeonTheme.textPrimary),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Any special requests or notes for your booking?',
              style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
            ),
            SizedBox(height: 16.h),
            TextField(
              controller: _notesController,
              style: NeonTheme.bodyMedium,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'e.g., Specific requirements, health concerns, etc.',
                hintStyle: NeonTheme.bodySmall.copyWith(color: NeonTheme.textTertiary),
                filled: true,
                fillColor: NeonTheme.bgPrimary,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: NeonTheme.bgCardLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: NeonTheme.bgCardLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: NeonTheme.neonGreen, width: 2),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: ''),
            child: Text(
              'Skip',
              style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: _notesController.text.trim().isEmpty ? '' : _notesController.text.trim()),
            style: ElevatedButton.styleFrom(
              backgroundColor: NeonTheme.neonGreen,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
            ),
            child: Text(
              'Continue',
              style: NeonTheme.labelMedium.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _calculateEndTime(String startTime, int durationMinutes) {
    try {
      final parts = startTime.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        final start = DateTime(2000, 1, 1, hour, minute);
        final end = start.add(Duration(minutes: durationMinutes));
        return '${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}';
      }
    } catch (e) {
      print('Error calculating end time: $e');
    }
    // Default: add 1 hour
    try {
      final parts = startTime.split(':');
      if (parts.length >= 2) {
        final hour = (int.parse(parts[0]) + 1) % 24;
        return '${hour.toString().padLeft(2, '0')}:${parts[1]}';
      }
    } catch (e) {}
    return startTime;
  }

  List<dynamic> get _filteredBookings {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) return _bookings.toList();
    
    return _bookings.where((booking) {
      final serviceType = (booking['service_type'] ?? '').toString().toLowerCase();
      final therapistName = (booking['therapist_name'] ?? booking['therapist'] ?? '').toString().toLowerCase();
      final status = (booking['status'] ?? '').toString().toLowerCase();
      final bookingId = (booking['id'] ?? '').toString().toLowerCase();
      return serviceType.contains(query) || 
             therapistName.contains(query) || 
             status.contains(query) ||
             bookingId.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            
            // Tab Bar
            _buildTabBar(),
            
            SizedBox(height: 16.h),
            
            // Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildBookSlotTab(),
                  _buildMyBookingsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _currentTabIndex == 1
          ? FloatingActionButton.extended(
              onPressed: () => _tabController.animateTo(0),
              backgroundColor: NeonTheme.neonGreen,
              icon: Icon(Icons.add_rounded, color: Colors.black),
              label: Text(
                'New Booking',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildHeader() {
    return Container(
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
              Icons.calendar_today_rounded,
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
                  'MY BOOKINGS',
                  style: NeonTheme.headlineSmall.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w900,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Book and manage your appointments',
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
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          // Book Slot Tab - 50% width with proper spacing
          Expanded(
            child: GestureDetector(
              onTap: () => _tabController.animateTo(0),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 12.w),
                margin: EdgeInsets.only(right: 4.w),
                decoration: BoxDecoration(
                  gradient: _currentTabIndex == 0
                      ? LinearGradient(
                          colors: [NeonTheme.neonBlue, NeonTheme.neonGreen],
                        )
                      : null,
                  color: _currentTabIndex == 0 ? null : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Center(
                  child: Text(
                    'Book Slot',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: _currentTabIndex == 0
                          ? Colors.black
                          : NeonTheme.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
          // My Bookings Tab - 50% width with proper spacing
          Expanded(
            child: GestureDetector(
              onTap: () => _tabController.animateTo(1),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 12.w),
                margin: EdgeInsets.only(left: 4.w),
                decoration: BoxDecoration(
                  gradient: _currentTabIndex == 1
                      ? LinearGradient(
                          colors: [NeonTheme.neonBlue, NeonTheme.neonGreen],
                        )
                      : null,
                  color: _currentTabIndex == 1 ? null : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Center(
                  child: Obx(() => Text(
                    'My Bookings (${_bookings.length})',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: _currentTabIndex == 1
                          ? Colors.black
                          : NeonTheme.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  )),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookSlotTab() {
    return RefreshIndicator(
      onRefresh: () async {
        await _fetchAvailableServices();
        await _fetchSlots();
      },
      color: NeonTheme.neonGreen,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Create New Booking Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Scroll to top and ensure service selection is visible
                  _selectedService.value = '';
                  _selectedTherapistId.value = '';
                  _availableSlots.value = [];
                },
                icon: Icon(Icons.add_circle_outline_rounded, size: 22.sp, color: Colors.black),
                label: Text(
                  'Create New Booking',
                  style: NeonTheme.titleLarge.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: NeonTheme.neonGreen,
                  foregroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 24.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  elevation: 2,
                ),
              ),
            ),
            SizedBox(height: 24.h),
            // Service Selection
            Text(
              'Select Service',
              style: NeonTheme.titleLarge.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 12.h),
            Obx(() {
              // Show loading state initially - check if services are being fetched
              if (_availableServices.isEmpty) {
                // After a delay, show empty state instead of infinite loading
                return FutureBuilder<bool>(
                  future: Future.delayed(const Duration(seconds: 3), () => true),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      // After 3 seconds, show empty state
                      return _buildEmptyCard(
                        'No services available at the moment.\nPlease contact support or try refreshing.',
                        Icons.category_rounded,
                      );
                    }
                    // Show loading for first 3 seconds
                    return Container(
                      padding: EdgeInsets.all(40.w),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: NeonTheme.neonGreen),
                            SizedBox(height: 16.h),
                            Text(
                              'Loading services...',
                              style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'If this takes too long, please check your connection',
                              style: NeonTheme.bodySmall.copyWith(
                                color: NeonTheme.textSecondary.withOpacity(0.7),
                                fontSize: 11.sp,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }
              
              // Debug: Print services count
              debugPrint('🟢 Rendering ${_availableServices.length} service cards');
              
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 12.h,
                  childAspectRatio: 1.5,
                ),
                itemCount: _availableServices.length,
                itemBuilder: (context, index) {
                  final service = _availableServices[index];
                  final serviceType = (service['service_type'] ?? service['name'] ?? service['service'] ?? '').toString();
                  final serviceName = (service['display_name'] ?? service['name'] ?? serviceType).toString();
                  final isSelected = _selectedService.value == serviceType;
                  final imageUrl = service['image_url'] ?? service['image'] ?? service['imageUrl'];
                  
                  debugPrint('🟢 Building service card: $serviceName ($serviceType)');
                  
                  return ServiceCard(
                    serviceType: serviceType,
                    displayName: serviceName,
                    isSelected: isSelected,
                    imageUrl: imageUrl,
                    onTap: () {
                      debugPrint('🟢 Service selected: $serviceType');
                      _selectedService.value = serviceType;
                      _selectedTherapistId.value = ''; // Reset therapist selection
                      _fetchSlots();
                      _fetchAvailableStaff();
                    },
                  );
                },
              );
            }),
            
            SizedBox(height: 24.h),
            
            // Date Selection
            Text(
              'Select Date',
              style: NeonTheme.titleLarge.copyWith(
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 12.h),
            GestureDetector(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate.value,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 90)),
                  builder: (context, child) {
                    return Theme(
                      data: ThemeData.dark().copyWith(
                        colorScheme: ColorScheme.dark(
                          primary: NeonTheme.neonGreen,
                          onPrimary: Colors.black,
                          surface: NeonTheme.bgCard,
                          onSurface: NeonTheme.textPrimary,
                        ),
                      ),
                      child: child!,
                    );
                  },
                );
                if (date != null && date != _selectedDate.value) {
                  _selectedDate.value = date;
                  if (_selectedService.value.isNotEmpty) {
                    _fetchSlots();
                    _fetchAvailableStaff();
                  }
                }
              },
              child: Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: NeonTheme.bgCard,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: NeonTheme.bgCardLight),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: BoxDecoration(
                        color: NeonTheme.neonGreen.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(Icons.calendar_month_rounded, color: NeonTheme.neonGreen, size: 20.sp),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Obx(() => Text(
                        DateFormat('EEEE, MMM dd, yyyy').format(_selectedDate.value),
                        style: NeonTheme.titleMedium.copyWith(fontWeight: FontWeight.w700),
                      )),
                    ),
                    Icon(Icons.chevron_right_rounded, color: NeonTheme.textSecondary),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 24.h),
            
            // Select Therapist/Trainer (optional, only if service selected and staff available)
            Obx(() {
              if (_selectedService.value.isEmpty || _availableStaff.isEmpty) {
                return const SizedBox.shrink();
              }
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Therapist/Trainer (Optional)',
                    style: NeonTheme.titleLarge.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: NeonTheme.bgCardLight),
                    ),
                    child: Obx(() => DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedTherapistId.value.isEmpty ? null : _selectedTherapistId.value,
                        hint: Text(
                          'Select a therapist/trainer (optional)',
                          style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                        ),
                        isExpanded: true,
                        icon: Icon(Icons.arrow_drop_down_rounded, color: NeonTheme.neonBlue, size: 28.sp),
                        dropdownColor: NeonTheme.bgCard,
                        style: NeonTheme.bodyMedium,
                        items: _availableStaff.map((staff) {
                          final staffId = (staff['id'] ?? staff['_id'] ?? '').toString();
                          final staffName = staff['name'] ?? staff['full_name'] ?? 'Unknown';
                          return DropdownMenuItem<String>(
                            value: staffId.isEmpty ? null : staffId,
                            child: Text(
                              staffName,
                              style: NeonTheme.bodyMedium,
                            ),
                          );
                        }).toList(),
                        onChanged: (String? value) {
                          _selectedTherapistId.value = value ?? '';
                          if (_selectedService.value.isNotEmpty) {
                            _fetchSlots(); // Refresh slots when therapist changes
                          }
                        },
                      ),
                    )),
                  ),
                  SizedBox(height: 24.h),
                ],
              );
            }),
            
            // Available Slots
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Available Slots',
                  style: NeonTheme.titleLarge.copyWith(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                // Custom Time Slot Button
                Obx(() {
                  if (_selectedService.value.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return GestureDetector(
                    onTap: () => _showCustomTimeSlotDialog(),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [NeonTheme.neonBlue, NeonTheme.neonGreen],
                        ),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_rounded, color: Colors.black, size: 18.sp),
                          SizedBox(width: 6.w),
                          Text(
                            'Custom Time',
                            style: NeonTheme.labelMedium.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
            SizedBox(height: 12.h),
            Obx(() {
              if (_isLoadingSlots.value) {
                return Container(
                  padding: EdgeInsets.all(40.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: NeonTheme.neonGreen),
                      SizedBox(height: 16.h),
                      Text(
                        'Loading available slots...',
                        style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
                      ),
                    ],
                  ),
                );
              }
              
              if (_selectedService.value.isEmpty) {
                return _buildEmptyCard(
                  'Please select a service to view available time slots',
                  Icons.touch_app_rounded,
                );
              }
              
              if (_availableSlots.isEmpty && !_isLoadingSlots.value) {
                // This shouldn't happen now as we generate slots, but keep as fallback
                return _buildEmptyCard(
                  'Generating time slots...',
                  Icons.access_time_rounded,
                );
              }
              
              // Debug: Print slots count
              debugPrint('🟢 Rendering ${_availableSlots.length} slots');
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_availableSlots.length} slot${_availableSlots.length > 1 ? 's' : ''} available',
                    style: NeonTheme.bodySmall.copyWith(
                      color: NeonTheme.textSecondary,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  ..._availableSlots.map((slot) {
                    debugPrint('🟢 Building slot card: ${slot['start_time']} - ${slot['end_time']}');
                    return _buildSlotCard(slot as Map<String, dynamic>);
                  }).toList(),
                ],
              );
            }),
            
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }

  Widget _buildMyBookingsTab() {
    return RefreshIndicator(
      onRefresh: _fetchBookings,
      color: NeonTheme.neonGreen,
      child: Obx(() {
        if (_isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: NeonTheme.neonGreen),
          );
        }
        
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            children: [
              // Search Bar
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: NeonTheme.bgCard,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: NeonTheme.bgCardLight),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, color: NeonTheme.textSecondary, size: 20.sp),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        style: NeonTheme.bodyMedium,
                        decoration: InputDecoration(
                          hintText: 'Search bookings...',
                          hintStyle: NeonTheme.bodySmall.copyWith(color: NeonTheme.textSecondary),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    if (_searchController.text.isNotEmpty)
                      IconButton(
                        icon: Icon(Icons.clear_rounded, color: NeonTheme.textSecondary, size: 20.sp),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      ),
                  ],
                ),
              ),
              
              SizedBox(height: 16.h),
              
              // Bookings List
              Builder(builder: (context) {
                final bookings = _filteredBookings;
                
                if (bookings.isEmpty) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 60.h),
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(24.w),
                          decoration: BoxDecoration(
                            color: NeonTheme.bgCard,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.event_note_rounded, size: 48.sp, color: NeonTheme.textTertiary),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'No bookings found',
                          style: NeonTheme.titleMedium.copyWith(color: NeonTheme.textSecondary),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Book your first appointment',
                          style: NeonTheme.bodySmall.copyWith(color: NeonTheme.textTertiary),
                        ),
                      ],
                    ),
                  );
                }
                
                return Column(
                  children: bookings.map((booking) {
                    return _buildBookingCard(booking as Map<String, dynamic>);
                  }).toList(),
                );
              }),
              
              SizedBox(height: 80.h),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _showCustomTimeSlotDialog() async {
    if (_selectedService.value.isEmpty) {
      Get.snackbar(
        'Select Service First',
        'Please select a service before choosing a custom time slot.',
        backgroundColor: NeonTheme.neonYellow.withOpacity(0.9),
        colorText: Colors.black,
      );
      return;
    }

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now().replacing(
        hour: (TimeOfDay.now().hour + 1) % 24,
        minute: 0,
      ),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: NeonTheme.neonGreen,
              onPrimary: Colors.black,
              surface: NeonTheme.bgCard,
              onSurface: NeonTheme.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime != null) {
      // Format time as HH:mm:ss
      final startTime = '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}:00';
      final endTime = _calculateEndTime(startTime, 60); // Default 60 minutes
      
      // Create a custom slot object
      final customSlot = {
        'start_time': startTime,
        'end_time': endTime,
        'duration_minutes': 60,
        'therapist_id': _selectedTherapistId.value.isNotEmpty ? _selectedTherapistId.value : null,
        'therapist_name': _availableStaff.firstWhereOrNull((s) => (s['id'] ?? s['_id'] ?? '').toString() == _selectedTherapistId.value)?['name'] ?? 'Not assigned',
        'is_available': true,
        'available_count': 1,
        'max_capacity': 1,
        'is_custom': true, // Flag to indicate this is a custom slot
      };

      // No need to check availability - allow direct booking
      // Show confirmation and proceed to book
      final confirmed = await _showBookingConfirmationDialog(customSlot);
      if (confirmed != true) return;
      
      final notes = await _showNotesDialog();
      if (notes == null) return;
      
      // Book the custom slot
      await _bookCustomSlot(customSlot, notes);
    }
  }

  Future<void> _bookCustomSlot(Map<String, dynamic> slot, String notes) async {
    // Show loading indicator
    Get.dialog(
      Center(
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: NeonTheme.bgCard,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: NeonTheme.neonGreen),
              SizedBox(height: 16.h),
              Text(
                'Creating booking...',
                style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textPrimary),
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );

    try {
      final authController = Get.find<AuthController>();
      final memberId = authController.currentUser?.id;
      final locationId = authController.currentUser?.locationId ?? '';

      if (memberId == null) {
        Get.back(); // Close loading dialog
        Get.snackbar('Error', 'Member ID not found',
          backgroundColor: NeonTheme.error.withOpacity(0.9),
          colorText: Colors.white,
        );
        return;
      }

      final bookingData = {
        'member_id': memberId,
        'location_id': locationId,
        'service_type': _selectedService.value,
        'booking_date': DateFormat('yyyy-MM-dd').format(_selectedDate.value),
        'start_time': slot['start_time'],
        'end_time': slot['end_time'],
        'therapist_id': _selectedTherapistId.value.isNotEmpty ? _selectedTherapistId.value : null,
        'duration_minutes': 60, // Default 60 minutes for custom slots
        'notes': notes.isNotEmpty ? notes : null,
        'status': 'confirmed',
      };

      // Remove null or empty string values
      bookingData.removeWhere((key, value) => value == null || (value is String && value.isEmpty));

      final bookingResult = await api.bookingsApi.create(bookingData);

      Get.back(); // Close loading dialog

      // Show success notification
      final bookingId = bookingResult['id'] ?? bookingResult['booking_id'] ?? 'N/A';
      final serviceType = _selectedService.value.toUpperCase();
      final date = DateFormat('MMM dd, yyyy').format(_selectedDate.value);
      final time = '${slot['start_time']} - ${slot['end_time']}';

      Get.snackbar(
        '✅ Booking Confirmed!',
        'Your $serviceType booking for $date at $time has been confirmed.\nBooking ID: ${bookingId.toString().substring(0, 8).toUpperCase()}',
        backgroundColor: NeonTheme.neonGreen.withOpacity(0.95),
        colorText: Colors.black,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 5),
        margin: EdgeInsets.all(16.w),
        borderRadius: 12.r,
        icon: Icon(
          Icons.check_circle_rounded,
          color: Colors.black,
          size: 28.sp,
        ),
      );

      // Refresh data
      await _fetchBookings();
      await _fetchSlots();

      // Switch to My Bookings tab
      Future.delayed(const Duration(milliseconds: 500), () {
        _tabController.animateTo(1);
      });
    } catch (e) {
      Get.back(); // Close loading dialog
      Get.snackbar(
        '❌ Booking Failed',
        'Failed to create booking: ${e.toString()}',
        backgroundColor: NeonTheme.error.withOpacity(0.9),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 4),
        icon: Icon(Icons.error_rounded, color: Colors.white, size: 24.sp),
      );
    }
  }

  Widget _buildEmptyCard(String message, IconData icon) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(32.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: NeonTheme.bgCardLight),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40.sp, color: NeonTheme.textTertiary),
          SizedBox(height: 12.h),
          Text(
            message,
            style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSlotCard(Map<String, dynamic> slot) {
    final startTime = slot['start_time'] ?? '';
    final endTime = slot['end_time'] ?? '';
    final therapistName = slot['therapist_name'] ?? slot['therapist'] ?? slot['trainer_name'] ?? 'Available';
    final therapistId = slot['therapist_id'] ?? slot['trainer_id'];
    
    // Calculate duration from start_time and end_time if duration_minutes is not provided
    int duration = slot['duration_minutes'] ?? 60;
    if (startTime.isNotEmpty && endTime.isNotEmpty && (slot['duration_minutes'] == null || slot['duration_minutes'] == 0)) {
      try {
        final startParts = startTime.split(':');
        final endParts = endTime.split(':');
        if (startParts.length >= 2 && endParts.length >= 2) {
          final startHour = int.parse(startParts[0]);
          final startMin = int.parse(startParts[1]);
          final endHour = int.parse(endParts[0]);
          final endMin = int.parse(endParts[1]);
          
          final start = DateTime(2000, 1, 1, startHour, startMin);
          var end = DateTime(2000, 1, 1, endHour, endMin);
          
          // Handle next day scenario (e.g., 23:00 to 01:00)
          if (end.isBefore(start) || end.isAtSameMomentAs(start)) {
            end = end.add(const Duration(days: 1));
          }
          
          duration = end.difference(start).inMinutes;
        }
      } catch (e) {
        duration = 60; // Default to 60 minutes
      }
    }
    
    final price = slot['price'];
    // All slots are available - no restrictions
    final isAvailable = true;
    
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: NeonTheme.bgCardLight),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: NeonTheme.neonBlue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(Icons.access_time_rounded, color: NeonTheme.neonBlue, size: 24.sp),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$startTime - $endTime',
                      style: NeonTheme.titleMedium.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(Icons.person_outline_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                        SizedBox(width: 4.w),
                        Text(
                          therapistName,
                          style: NeonTheme.bodySmall.copyWith(color: NeonTheme.textSecondary),
                        ),
                        SizedBox(width: 12.w),
                        Icon(Icons.timer_outlined, size: 14.sp, color: NeonTheme.textSecondary),
                        SizedBox(width: 4.w),
                        Text(
                          '$duration min',
                          style: NeonTheme.bodySmall.copyWith(color: NeonTheme.textSecondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (price != null)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: NeonTheme.neonGreen.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        '₹${price.toStringAsFixed(0)}',
                        style: NeonTheme.labelMedium.copyWith(
                          color: NeonTheme.neonGreen,
                          fontWeight: FontWeight.w700,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _bookSlot(slot),
              style: ElevatedButton.styleFrom(
                backgroundColor: NeonTheme.neonGreen,
                foregroundColor: Colors.black,
                padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 20.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 2,
              ),
              icon: Icon(
                Icons.book_online_rounded,
                size: 20.sp,
                color: Colors.black,
              ),
              label: Text(
                'Book This Slot',
                style: NeonTheme.labelMedium.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                  fontSize: 15.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final bookingDate = booking['booking_date'] ?? booking['date'] ?? booking['created_at'];
    final startTime = booking['start_time'] ?? '';
    final endTime = booking['end_time'] ?? '';
    final serviceType = booking['service_type'] ?? 'Service';
    final therapistName = booking['therapist_name'] ?? 'N/A';
    final status = (booking['status'] ?? 'confirmed').toString().toLowerCase();
    final notes = booking['notes'];
    
    DateTime? date;
    if (bookingDate != null) {
      try {
        date = DateTime.parse(bookingDate.toString());
      } catch (e) {
        // Invalid date
      }
    }
    
    Color statusColor = NeonTheme.neonGreen;
    IconData statusIcon = Icons.check_circle_rounded;
    if (status == 'cancelled') {
      statusColor = NeonTheme.error;
      statusIcon = Icons.cancel_rounded;
    } else if (status == 'pending') {
      statusColor = NeonTheme.neonYellow;
      statusIcon = Icons.pending_rounded;
    }
    
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(statusIcon, color: statusColor, size: 20.sp),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      serviceType.toString().toUpperCase(),
                      style: NeonTheme.titleMedium.copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (date != null)
                      Text(
                        DateFormat('EEEE, MMM dd').format(date),
                        style: NeonTheme.bodySmall.copyWith(color: NeonTheme.textSecondary),
                      ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: NeonTheme.labelSmall.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.sp,
                  ),
                ),
              ),
            ],
          ),
          
          SizedBox(height: 16.h),
          
          // Details Row
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.access_time_rounded, size: 16.sp, color: NeonTheme.textSecondary),
                    SizedBox(width: 6.w),
                    Text(
                      '$startTime - $endTime',
                      style: NeonTheme.bodySmall.copyWith(color: NeonTheme.textPrimary),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.person_outline_rounded, size: 16.sp, color: NeonTheme.textSecondary),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        therapistName,
                        style: NeonTheme.bodySmall.copyWith(color: NeonTheme.textPrimary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          if (notes != null && notes.toString().isNotEmpty) ...[
            SizedBox(height: 12.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: NeonTheme.bgPrimary,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                notes.toString(),
                style: NeonTheme.bodySmall.copyWith(
                  color: NeonTheme.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
          
          if (status != 'cancelled') ...[
            SizedBox(height: 16.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _cancelBooking(booking),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: NeonTheme.error.withOpacity(0.5)),
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                child: Text(
                  'Cancel Booking',
                  style: NeonTheme.labelMedium.copyWith(
                    color: NeonTheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _cancelBooking(Map<String, dynamic> booking) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: NeonTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text(
          'Cancel Booking?',
          style: NeonTheme.headlineSmall.copyWith(color: NeonTheme.textPrimary),
        ),
        content: Text(
          'Are you sure you want to cancel this booking?',
          style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('No', style: NeonTheme.bodyMedium.copyWith(color: NeonTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: NeonTheme.error,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
            ),
            child: Text(
              'Yes, Cancel',
              style: NeonTheme.labelMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      try {
        await api.bookingsApi.cancel(booking['id'] ?? '');
        Get.snackbar(
          'Cancelled',
          'Booking has been cancelled',
          backgroundColor: NeonTheme.error.withOpacity(0.9),
          colorText: Colors.white,
        );
        _fetchBookings();
      } catch (e) {
        Get.snackbar('Error', 'Failed to cancel booking: $e');
      }
    }
  }
}
