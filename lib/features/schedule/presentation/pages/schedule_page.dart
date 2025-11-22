import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:thexl_gym/core/theme/app_theme.dart';
import 'package:thexl_gym/features/schedule/presentation/providers/schedule_provider.dart';
import 'package:thexl_gym/features/auth/presentation/providers/auth_provider.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({Key? key}) : super(key: key);

  @override
  _SchedulePageState createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late final ScheduleProvider _scheduleProvider;
  late final AuthProvider _authProvider;
  CalendarFormat _calendarFormat = CalendarFormat.week;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  String? _selectedInstructor;
  String? _selectedRoom;
  String? _selectedDifficulty;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _scheduleProvider = context.read<ScheduleProvider>();
    _authProvider = context.read<AuthProvider>();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    if (_authProvider.isAuthenticated) {
      await _scheduleProvider.loadSchedules(date: _selectedDay!);
      await _scheduleProvider.loadMyBookings(_authProvider.user!.id);
    }
  }

  Future<void> _onDaySelected(DateTime selectedDay, DateTime focusedDay) async {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
    });
    
    await _scheduleProvider.loadSchedules(
      date: selectedDay,
      instructorId: _selectedInstructor,
      room: _selectedRoom,
      difficultyLevel: _selectedDifficulty,
    );
  }

  Future<void> _onRefresh() async {
    await _scheduleProvider.loadSchedules(
      date: _selectedDay!,
      instructorId: _selectedInstructor,
      room: _selectedRoom,
      difficultyLevel: _selectedDifficulty,
    );
    
    if (_authProvider.isAuthenticated) {
      await _scheduleProvider.loadMyBookings(_authProvider.user!.id);
    }
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => _buildFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Class Schedule'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: Column(
          children: [
            // Calendar View
            Container(
              margin: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TableCalendar(
                firstDay: DateTime.now().subtract(const Duration(days: 365)),
                lastDay: DateTime.now().add(const Duration(days: 365)),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: _onDaySelected,
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: const BoxDecoration(
                    color: AppTheme.primaryColor,
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                  selectedTextStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  weekendTextStyle: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                headerStyle: HeaderStyle(
                  formatButtonVisible: true,
                  titleCentered: true,
                  formatButtonShowsNext: false,
                  formatButtonDecoration: BoxDecoration(
                    color: AppTheme.primaryColor,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  formatButtonTextStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    fontWeight: FontWeight.w600,
                  ),
                  weekendStyle: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            
            // Class List
            Expanded(
              child: Consumer<ScheduleProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading && provider.schedules.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.error != null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Error loading schedule',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            provider.error!,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).errorColor,
                                ),
                          ),
                          SizedBox(height: 16.h),
                          ElevatedButton(
                            onPressed: _onRefresh,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (provider.schedules.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 48.sp,
                            color: Theme.of(context).hintColor,
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            'No classes scheduled',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'Check back later or try a different date',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    itemCount: provider.schedules.length,
                    itemBuilder: (context, index) {
                      final schedule = provider.schedules[index];
                      final isBooked = provider.isClassBooked(schedule.id);
                      
                      return _buildClassCard(schedule, isBooked, provider);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // TODO: Implement quick booking
        },
        icon: const Icon(Icons.add),
        label: const Text('Book Class'),
      ),
    );
  }

  Widget _buildClassCard(ClassSchedule schedule, bool isBooked, ScheduleProvider provider) {
    final theme = Theme.of(context);
    final timeFormat = DateFormat('h:mm a');
    final isFull = schedule.currentBookings >= schedule.maxCapacity;
    final isPast = schedule.startTime.isBefore(DateTime.now());

    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(
          color: isBooked 
              ? AppTheme.primaryColor.withOpacity(0.3) 
              : theme.dividerColor.withOpacity(0.5),
        ),
      ),
      elevation: 0,
      child: InkWell(
        onTap: () {
          // TODO: Navigate to class details
        },
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Class header
              Row(
                children: [
                  // Class time
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      timeFormat.format(schedule.startTime),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Difficulty badge
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: _getDifficultyColor(schedule.difficultyLevel).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      schedule.difficultyLevel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: _getDifficultyColor(schedule.difficultyLevel),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 12.h),
              
              // Class title and instructor
              Text(
                schedule.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              SizedBox(height: 4.h),
              
              // Instructor and room
              Row(
                children: [
                  Icon(
                    Icons.person_outline_rounded,
                    size: 16.sp,
                    color: theme.hintColor,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    schedule.instructorName,
                    style: theme.textTheme.bodySmall,
                  ),
                  SizedBox(width: 12.w),
                  Icon(
                    Icons.room_outlined,
                    size: 16.sp,
                    color: theme.hintColor,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    schedule.room,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              
              SizedBox(height: 12.h),
              
              // Progress bar and action button
              Row(
                children: [
                  // Progress bar
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LinearProgressIndicator(
                          value: schedule.maxCapacity > 0 
                              ? schedule.currentBookings / schedule.maxCapacity 
                              : 0,
                          backgroundColor: theme.dividerColor.withOpacity(0.3),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isFull ? AppTheme.error : AppTheme.primaryColor,
                          ),
                          minHeight: 6.h,
                          borderRadius: BorderRadius.circular(3.r),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '${schedule.currentBookings}/${schedule.maxCapacity} spots ${isFull ? '• FULL' : 'available' }',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isFull ? AppTheme.error : theme.hintColor,
                            fontWeight: isFull ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(width: 12.w),
                  
                  // Action button
                  if (!isPast) ...[
                    if (isBooked)
                      OutlinedButton.icon(
                        onPressed: provider.isBooking
                            ? null
                            : () => _onBookingTapped(schedule, isBooked),
                        icon: provider.isBooking && provider.isClassBooked(schedule.id)
                            ? SizedBox(
                                width: 16.sp,
                                height: 16.sp,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    theme.primaryColor,
                                  ),
                                ),
                              )
                            : const Icon(Icons.cancel_outlined, size: 16),
                        label: Text('Cancel'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.errorColor,
                          side: BorderSide(color: theme.errorColor),
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 8.h,
                          ),
                        ),
                      )
                    else
                      ElevatedButton.icon(
                        onPressed: isFull || provider.isBooking
                            ? null
                            : () => _onBookingTapped(schedule, isBooked),
                        icon: provider.isBooking && provider.isClassBooked(schedule.id)
                            ? SizedBox(
                                width: 16.sp,
                                height: 16.sp,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Icon(Icons.add, size: 16),
                        label: Text(isFull ? 'Full' : 'Book'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isFull ? theme.disabledColor : AppTheme.primaryColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 8.h,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onBookingTapped(ClassSchedule schedule, bool isBooked) async {
    if (!_authProvider.isAuthenticated) {
      // TODO: Show login dialog
      return;
    }

    final success = await _scheduleProvider.toggleBooking(
      scheduleId: schedule.id,
      memberId: _authProvider.user!.id,
      isCurrentlyBooked: isBooked,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isBooked 
                ? 'Booking cancelled successfully' 
                : 'Class booked successfully!',
          ),
          backgroundColor: isBooked ? AppTheme.warning : AppTheme.success,
        ),
      );
    }
  }

  Widget _buildFilterSheet() {
    return Container(
      padding: EdgeInsets.all(16.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter Classes',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          
          Divider(),
          
          // Difficulty Level
          Text(
            'Difficulty Level',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            children: [
              _buildFilterChip('Beginner', _selectedDifficulty == 'Beginner', () {
                setState(() {
                  _selectedDifficulty = _selectedDifficulty == 'Beginner' ? null : 'Beginner';
                });
              }),
              _buildFilterChip('Intermediate', _selectedDifficulty == 'Intermediate', () {
                setState(() {
                  _selectedDifficulty = _selectedDifficulty == 'Intermediate' ? null : 'Intermediate';
                });
              }),
              _buildFilterChip('Advanced', _selectedDifficulty == 'Advanced', () {
                setState(() {
                  _selectedDifficulty = _selectedDifficulty == 'Advanced' ? null : 'Advanced';
                });
              }),
            ],
          ),
          
          SizedBox(height: 16.h),
          
          // Room
          Text(
            'Room',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: 8.h),
          // TODO: Replace with actual rooms from API
          Wrap(
            spacing: 8.w,
            children: [
              _buildFilterChip('Main Studio', _selectedRoom == 'Main Studio', () {
                setState(() {
                  _selectedRoom = _selectedRoom == 'Main Studio' ? null : 'Main Studio';
                });
              }),
              _buildFilterChip('Yoga Room', _selectedRoom == 'Yoga Room', () {
                setState(() {
                  _selectedRoom = _selectedRoom == 'Yoga Room' ? null : 'Yoga Room';
                });
              }),
              _buildFilterChip('Cycling Studio', _selectedRoom == 'Cycling Studio', () {
                setState(() {
                  _selectedRoom = _selectedRoom == 'Cycling Studio' ? null : 'Cycling Studio';
                });
              }),
            ],
          ),
          
          SizedBox(height: 24.h),
          
          // Apply Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                _onRefresh();
                Navigator.pop(context);
              },
              child: const Text('Apply Filters'),
            ),
          ),
          
          SizedBox(height: 8.h),
          
          // Reset Button
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () {
                setState(() {
                  _selectedInstructor = null;
                  _selectedRoom = null;
                  _selectedDifficulty = null;
                });
                _onRefresh();
                Navigator.pop(context);
              },
              child: const Text('Reset Filters'),
            ),
          ),
          
          SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool selected, VoidCallback onTap) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      backgroundColor: Theme.of(context).cardColor,
      selectedColor: AppTheme.primaryColor.withOpacity(0.1),
      labelStyle: TextStyle(
        color: selected ? AppTheme.primaryColor : null,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
      side: BorderSide(
        color: selected ? AppTheme.primaryColor : Theme.of(context).dividerColor,
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return AppTheme.success;
      case 'intermediate':
        return AppTheme.warning;
      case 'advanced':
        return AppTheme.error;
      default:
        return AppTheme.primaryColor;
    }
  }
}
