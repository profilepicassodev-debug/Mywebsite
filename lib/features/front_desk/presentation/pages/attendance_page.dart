import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';
import '../../../../core/widgets/premium_card.dart';

class FrontDeskAttendancePage extends StatefulWidget {
  const FrontDeskAttendancePage({super.key});

  @override
  State<FrontDeskAttendancePage> createState() => _FrontDeskAttendancePageState();
}

class _FrontDeskAttendancePageState extends State<FrontDeskAttendancePage> {
  final RxList<dynamic> _attendance = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final Rx<DateTime> _selectedDate = DateTime.now().obs;

  @override
  void initState() {
    super.initState();
    _fetchAttendance();
  }

  Future<void> _fetchAttendance() async {
    _isLoading.value = true;
    try {
      print('📡 Fetching attendance for ${DateFormat('yyyy-MM-dd').format(_selectedDate.value)}...');
      final response = await api.frontDeskApi.getAttendance(
        params: {
          'date': DateFormat('yyyy-MM-dd').format(_selectedDate.value),
        },
      );
      print('✅ Attendance response: ${response.runtimeType}');
      
      if (response is List) {
        _attendance.value = response;
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          _attendance.value = data != null && data is List ? data : <dynamic>[];
        } catch (e) {
          print('❌ Error parsing attendance: $e');
          _attendance.value = <dynamic>[];
        }
      }
      print('✅ Parsed ${_attendance.length} attendance records');
    } catch (e) {
      print('❌ Error fetching attendance: $e');
      if (mounted) {
        Get.snackbar(
          'Warning',
          'Failed to fetch attendance. Please try again.',
          snackPosition: SnackPosition.TOP,
          backgroundColor: NeonTheme.warning.withOpacity(0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      }
      _attendance.value = <dynamic>[];
    } finally {
      _isLoading.value = false;
    }
  }

  String formatTime(dynamic time) {
    if (time == null) return 'N/A';
    try {
      return DateFormat('HH:mm').format(DateTime.parse(time.toString()));
    } catch (e) {
      return time.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NeonTheme.bgPrimary,
      body: SafeArea(
        child: Obx(() {
          if (_isLoading.value) {
            return Center(child: CircularProgressIndicator(color: NeonTheme.neonBlue));
          }

          return RefreshIndicator(
            onRefresh: _fetchAttendance,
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
                            Icons.check_circle_rounded,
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
                                'ATTENDANCE',
                                style: NeonTheme.headlineSmall.copyWith(
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.w900,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'View member check-ins',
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
                              lastDate: DateTime.now(),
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
                              _selectedDate.value = date;
                              _fetchAttendance();
                            }
                          },
                          icon: Icon(Icons.calendar_today_rounded, size: 24.sp, color: NeonTheme.neonBlue),
                        ),
                      ],
                    ),
                  ),
                ),
                // Date Display Card
                SliverToBoxAdapter(
                  child: Container(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                    child: PremiumCard(
                      padding: EdgeInsets.all(16.w),
                      borderRadius: 16.0,
                      accentColor: NeonTheme.neonBlue,
                      enableGlow: true,
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(10.w),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonBlue.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Icon(Icons.calendar_today_rounded, size: 20.sp, color: NeonTheme.neonBlue),
                          ),
                          SizedBox(width: 12.w),
                          Text(
                            DateFormat('MMM dd, yyyy').format(_selectedDate.value),
                            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                          Spacer(),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonGreen.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Obx(() => Text(
                              '${_attendance.length} check-ins',
                              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: NeonTheme.neonGreen),
                            )),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Attendance List
                Obx(() => _attendance.isEmpty
                    ? SliverToBoxAdapter(
                        child: Container(
                          padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
                          child: PremiumCard(
                            padding: EdgeInsets.all(40.w),
                            borderRadius: 20.0,
                            accentColor: NeonTheme.neonBlue,
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(Icons.people_outline_rounded, size: 80.sp, color: NeonTheme.textTertiary),
                                  SizedBox(height: 20.h),
                                  Text(
                                    'No attendance records found',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w700,
                                      color: NeonTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            return Padding(
                              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
                              child: _buildAttendanceCard(_attendance[index] as Map<String, dynamic>),
                            );
                          },
                          childCount: _attendance.length,
                        ),
                      )),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildAttendanceCard(Map<String, dynamic> record) {
    final memberName = record['member_name'] ?? record['name'] ?? 'Unknown';
    final checkIn = record['check_in'] ?? record['checkIn'];
    final checkOut = record['check_out'] ?? record['checkOut'];
    final isCheckedOut = checkOut != null;
    final statusColor = isCheckedOut ? NeonTheme.neonGreen : NeonTheme.neonOrange;
    final checkInTime = formatTime(checkIn);
    final checkOutTime = checkOut != null ? formatTime(checkOut) : 'In Gym';

    return PremiumListCard(
      title: memberName,
      subtitle: 'Check-in: $checkInTime',
      trailing: checkOutTime,
      leadingIcon: Icons.fingerprint_rounded,
      accentColor: statusColor,
      padding: EdgeInsets.all(20.w),
      customTrailing: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: statusColor.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Text(
          checkOutTime,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: statusColor,
          ),
        ),
      ),
    );
  }
}
