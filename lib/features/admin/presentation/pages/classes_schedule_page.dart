import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart' as api;
import '../../../../core/theme/neon_theme.dart';

class ClassesSchedulePage extends StatefulWidget {
  const ClassesSchedulePage({super.key});

  @override
  State<ClassesSchedulePage> createState() => _ClassesSchedulePageState();
}

class _ClassesSchedulePageState extends State<ClassesSchedulePage> {
  final RxList<dynamic> _classes = <dynamic>[].obs;
  final RxBool _isLoading = true.obs;
  final Rx<DateTime> _focusedDay = DateTime.now().obs;
  final Rx<DateTime> _selectedDay = DateTime.now().obs;
  // final CalendarFormat _calendarFormat = CalendarFormat.month; // Removed - not using table_calendar

  @override
  void initState() {
    super.initState();
    _fetchClasses();
  }

  Future<void> _fetchClasses() async {
    _isLoading.value = true;
    try {
      final response = await api.classesApi.getAll();
      if (response is List) {
        _classes.value = response;
      } else {
        try {
          final mapResponse = response as Map;
          final data = mapResponse['data'];
          _classes.value = data != null && data is List ? data : <dynamic>[];
        } catch (e) {
          _classes.value = <dynamic>[];
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch classes: $e');
    } finally {
      _isLoading.value = false;
    }
  }

  Map<DateTime, List<dynamic>> _getClassEvents() {
    final Map<DateTime, List<dynamic>> events = {};
    for (var classItem in _classes) {
      final dateStr = classItem['date'] ?? '';
      if (dateStr.isNotEmpty) {
        try {
          final date = DateTime.parse(dateStr);
          final dateKey = DateTime(date.year, date.month, date.day);
          events[dateKey] = [...(events[dateKey] ?? []), classItem];
        } catch (e) {
          // Skip invalid dates
        }
      }
    }
    return events;
  }

  List<dynamic> _getEventsForDay(DateTime day) {
    final events = _getClassEvents();
    final dateKey = DateTime(day.year, day.month, day.day);
    return events[dateKey] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      appBar: AppBar(
        title: Text(
          'CLASS SCHEDULE',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontSize: 18.sp,
            letterSpacing: 2.0,
          ),
        ),
        backgroundColor: const Color(0xFF000000),
        elevation: 0,
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _fetchClasses,
        color: NeonTheme.neonGreen,
        backgroundColor: NeonTheme.bgCard,
        child: Obx(() {
          if (_isLoading.value) {
            return Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(NeonTheme.neonGreen),
                strokeWidth: 3,
              ),
            );
          }

          final selectedDayEvents = _getEventsForDay(_selectedDay.value);

          return SingleChildScrollView(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date Selector
                Container(
                  padding: EdgeInsets.all(18.w),
                  margin: EdgeInsets.only(bottom: 20.h),
                  decoration: BoxDecoration(
                    color: NeonTheme.bgCard,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          _selectedDay.value = _selectedDay.value.subtract(const Duration(days: 1));
                          _focusedDay.value = _selectedDay.value;
                        },
                        icon: Icon(Icons.chevron_left_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _selectedDay.value,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2030),
                              builder: (context, child) {
                                return Theme(
                                  data: ThemeData.dark(),
                                  child: child!,
                                );
                              },
                            );
                            if (date != null) {
                              _selectedDay.value = date;
                              _focusedDay.value = date;
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            decoration: BoxDecoration(
                              color: NeonTheme.neonGreen,
                              borderRadius: BorderRadius.circular(100.r),
                            ),
                            child: Center(
                              child: Text(
                                DateFormat('MMM dd, yyyy').format(_selectedDay.value),
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          _selectedDay.value = _selectedDay.value.add(const Duration(days: 1));
                          _focusedDay.value = _selectedDay.value;
                        },
                        icon: Icon(Icons.chevron_right_rounded, color: NeonTheme.neonGreen, size: 24.sp),
                      ),
                    ],
                  ),
                ),

                // Selected Day Events
                Text(
                  'CLASSES ON ${DateFormat('MMM dd, yyyy').format(_selectedDay.value).toUpperCase()}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                    color: NeonTheme.textSecondary,
                    letterSpacing: 2.0,
                  ),
                ),
                SizedBox(height: 16.h),

                if (selectedDayEvents.isEmpty)
                  Container(
                    padding: EdgeInsets.all(40.w),
                    decoration: BoxDecoration(
                      color: NeonTheme.bgCard,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.event_busy_rounded, size: 64.sp, color: NeonTheme.textTertiary),
                          SizedBox(height: 16.h),
                          Text(
                            'No classes scheduled',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: NeonTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: selectedDayEvents.length,
                    itemBuilder: (context, index) {
                      return _buildScheduleCard(selectedDayEvents[index]);
                    },
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildScheduleCard(Map<String, dynamic> classItem) {
    final title = classItem['title'] ?? 'Untitled';
    final type = classItem['type'] ?? 'other';
    final startTime = classItem['startTime'] ?? classItem['start_time'] ?? '';
    final endTime = classItem['endTime'] ?? classItem['end_time'] ?? '';
    final trainer = classItem['trainer'] ?? 'Unknown';
    final capacity = classItem['capacity'] ?? 0;
    final attendees = (classItem['attendees'] as List?)?.length ?? 0;
    
    Color typeColor;
    switch (type.toLowerCase()) {
      case 'yoga':
        typeColor = NeonTheme.neonPurple;
        break;
      case 'hiit':
        typeColor = NeonTheme.neonRed;
        break;
      case 'boxing':
        typeColor = NeonTheme.neonOrange;
        break;
      default:
        typeColor = NeonTheme.neonBlue;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: NeonTheme.bgCard,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: typeColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 70.w,
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: typeColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              children: [
                Text(
                  startTime.isNotEmpty ? startTime.split(':').first : '00',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 24.sp,
                    color: typeColor,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  startTime.isNotEmpty ? startTime.split(':').last : '00',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: typeColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  type.toString().toUpperCase(),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: typeColor,
                    letterSpacing: 1.0,
                  ),
                ),
                SizedBox(height: 8.h),
                Row(
                  children: [
                    Icon(Icons.person_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        trainer.toString(),
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: NeonTheme.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Icon(Icons.people_rounded, size: 14.sp, color: NeonTheme.textSecondary),
                    SizedBox(width: 4.w),
                    Text(
                      '$attendees/$capacity',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: attendees >= capacity ? NeonTheme.neonRed : NeonTheme.neonGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (endTime.isNotEmpty)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: typeColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                endTime,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: typeColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

