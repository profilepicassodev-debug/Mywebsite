import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class MassageAppointmentSheetPage extends StatefulWidget {
  const MassageAppointmentSheetPage({super.key});

  @override
  State<MassageAppointmentSheetPage> createState() => _MassageAppointmentSheetPageState();
}

class _MassageAppointmentSheetPageState extends State<MassageAppointmentSheetPage> {
  final RxList<dynamic> _appointments = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final Rx<DateTime> _selectedDate = DateTime.now().obs;

  @override
  void initState() {
    super.initState();
    _fetchAppointments();
  }

  Future<void> _fetchAppointments() async {
    _isLoading.value = true;
    try {
      print('📡 Fetching massage appointments for ${DateFormat('yyyy-MM-dd').format(_selectedDate.value)}...');
      final response = await api.ptManagerApi.getAppointmentSlots(
        params: {
          'date': DateFormat('yyyy-MM-dd').format(_selectedDate.value),
        },
      );
      
      print('✅ Massage appointments response: ${response.runtimeType}');
      if (response is List) {
        _appointments.value = response;
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          _appointments.value = data != null && data is List ? data : <dynamic>[];
        } catch (e) {
          _appointments.value = <dynamic>[];
        }
      }
      print('✅ Found ${_appointments.length} appointments');
    } catch (e) {
      print('❌ Error fetching appointments: $e');
      Get.snackbar('Error', 'Failed to fetch appointments: ${e.toString()}');
    } finally {
      _isLoading.value = false;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return NeonTheme.neonGreen;
      case 'cancelled':
        return NeonTheme.neonRed;
      default:
        return NeonTheme.neonYellow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: Obx(() {
          if (_isLoading.value) {
            return Center(child: CircularProgressIndicator(color: NeonTheme.neonPink));
          }

          return RefreshIndicator(
            onRefresh: _fetchAppointments,
            color: NeonTheme.neonPink,
            backgroundColor: NeonTheme.bgCard,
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
                            color: NeonTheme.neonPink.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            Icons.spa_rounded,
                            color: NeonTheme.neonPink,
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
                                'MASSAGE APPOINTMENT SHEET',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                DateFormat('MMM dd, yyyy').format(_selectedDate.value),
                                style: NeonTheme.bodySmall.copyWith(
                                  fontSize: 12.sp,
                                  color: NeonTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () async {
                            final date = await showDatePicker(
                context: context,
                initialDate: _selectedDate.value,
                firstDate: DateTime(2020),
                lastDate: DateTime(2025),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: ColorScheme.dark(
                        primary: NeonTheme.neonPink,
                        surface: NeonTheme.bgCard,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (date != null) {
                _selectedDate.value = date;
                _fetchAppointments();
              }
            },
            icon: Icon(Icons.calendar_today_rounded, size: 24.sp, color: Colors.white),
            tooltip: 'Select Date',
          ),
          IconButton(
            onPressed: _fetchAppointments,
            icon: Icon(Icons.refresh_rounded, size: 24.sp, color: Colors.white),
            tooltip: 'Refresh',
          ),
                      ],
                    ),
                  ),
                ),
                // Appointments List
                ...(_appointments.isEmpty
                    ? [
                        SliverFillRemaining(
                          child: Padding(
                            padding: EdgeInsets.all(40.w),
                            child: Container(
                              padding: EdgeInsets.all(40.w),
                              decoration: BoxDecoration(
                                color: NeonTheme.bgCard,
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.event_busy_rounded, size: 48.sp, color: NeonTheme.textSecondary),
                                    SizedBox(height: 16.h),
                                    Text(
                                      'No appointments for this date',
                                      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: NeonTheme.textSecondary),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ]
                    : [
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final appointment = _appointments[index] as Map<String, dynamic>;
                              return Padding(
                                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                                child: _buildAppointmentCard(appointment),
                              );
                            },
                            childCount: _appointments.length,
                          ),
                        ),
                      ]
                    ),
              ],
            ),
          );
        }),
        ),
    );
  }

  Widget _buildAppointmentCard(Map<String, dynamic> appointment) {
    final timeSlot = appointment['time_slot'] ?? appointment['start_time'] ?? 'N/A';
    final therapistId = appointment['therapist_id'] ?? appointment['trainer_id'] ?? 'N/A';
    final memberId = appointment['member_id'] ?? 'N/A';
    final memberName = appointment['member_name'] ?? appointment['member']?['name'] ?? 'Member $memberId';
    final therapistName = appointment['therapist_name'] ?? appointment['therapist']?['name'] ?? 'Therapist $therapistId';
    final status = (appointment['status'] ?? 'scheduled').toString().toLowerCase();
    final notes = appointment['notes'] ?? '';
    final statusColor = _getStatusColor(status);

    // Get initials for avatar
    final initials = memberName.isNotEmpty
        ? memberName.split(' ').map((n) => n.isNotEmpty ? n[0].toUpperCase() : '').take(2).join()
        : '?';

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: statusColor.withOpacity(0.2), width: 1),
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
                  gradient: LinearGradient(
                    colors: [NeonTheme.neonPink, NeonTheme.neonPink.withOpacity(0.8)],
                  ),
                  borderRadius: BorderRadius.circular(28.r),
                  border: Border.all(color: NeonTheme.neonPink.withOpacity(0.3), width: 2),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      timeSlot,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Therapist: $therapistName',
                      style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Member: $memberName',
                      style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          if (notes.isNotEmpty) ...[
            SizedBox(height: 16.h),
            Container(height: 1, color: NeonTheme.bgCardLight),
            SizedBox(height: 12.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.note_rounded, size: 16.sp, color: NeonTheme.textSecondary),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    notes,
                    style: TextStyle(fontSize: 13.sp, color: NeonTheme.textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
