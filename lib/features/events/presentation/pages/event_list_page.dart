import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/glass_widgets.dart';

class EventListPage extends StatefulWidget {
  const EventListPage({super.key});

  @override
  State<EventListPage> createState() => _EventListPageState();
}

class _EventListPageState extends State<EventListPage> {
  final List<Map<String, dynamic>> _events = [
    {
      'title': 'Yoga Workshop',
      'date': DateTime(2025, 1, 20, 9, 0),
      'location': 'Main Hall',
      'category': 'Wellness',
      'image': 'assets/images/yoga.jpg',
      'description': 'Join us for a rejuvenating yoga session focusing on flexibility and mindfulness.',
      'instructor': 'Miss. Anjum Naushad',
      'slots': 30,
      'registered': 18,
      'status': 'upcoming',
    },
    {
      'title': 'Nutrition Seminar',
      'date': DateTime(2025, 1, 25, 14, 0),
      'location': 'Nutri-Cafe',
      'category': 'Nutrition',
      'image': 'assets/images/nutrition.jpg',
      'description': 'Learn about balanced diet plans and meal preparation for fitness goals.',
      'instructor': 'Nutritionist Team',
      'slots': 50,
      'registered': 35,
      'status': 'upcoming',
    },
    {
      'title': 'Body Composition Challenge',
      'date': DateTime(2025, 2, 1, 10, 0),
      'location': 'BC Machine Area',
      'category': 'Fitness',
      'image': 'assets/images/bc_challenge.jpg',
      'description': 'Track your progress with our advanced body composition analysis.',
      'instructor': 'Fitness Team',
      'slots': 100,
      'registered': 67,
      'status': 'upcoming',
    },
    {
      'title': 'Swimming Competition',
      'date': DateTime(2025, 1, 15, 16, 0),
      'location': 'Swimming Tank',
      'category': 'Sports',
      'image': 'assets/images/swimming.jpg',
      'description': 'Annual swimming competition for all members.',
      'instructor': 'Swimming Coach',
      'slots': 40,
      'registered': 40,
      'status': 'completed',
    },
    {
      'title': 'Zumba Night',
      'date': DateTime(2025, 2, 10, 18, 0),
      'location': 'Main Hall',
      'category': 'Dance',
      'image': 'assets/images/zumba.jpg',
      'description': 'Dance your way to fitness with our energetic Zumba session.',
      'instructor': 'Miss. Priya Shah',
      'slots': 60,
      'registered': 42,
      'status': 'upcoming',
    },
  ];

  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final filteredEvents = _selectedFilter == 'All'
        ? _events
        : _events.where((e) => e['category'] == _selectedFilter).toList();

    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Events',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
      ),
      body: Column(
        children: [
          // Filter Chips
          _buildFilterChips(),
          
          // Events List
          Expanded(
            child: filteredEvents.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: EdgeInsets.all(16.w),
                    itemCount: filteredEvents.length,
                    itemBuilder: (context, index) {
                      final event = filteredEvents[index];
                      return _buildEventCard(event);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All', 'Wellness', 'Nutrition', 'Fitness', 'Sports', 'Dance'];
    
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          children: filters.map((filter) {
            final isSelected = filter == _selectedFilter;
            return Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: ChoiceChip(
                label: Text(filter),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() => _selectedFilter = filter);
                },
                selectedColor: AppTheme.primaryBlue,
                labelStyle: TextStyle(
                  color: isSelected ? AppTheme.pureWhite : AppTheme.textPrimary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12.sp,
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event) {
    final isCompleted = event['status'] == 'completed';
    final isFull = event['registered'] >= event['slots'];
    final date = event['date'] as DateTime;
    
    return Card(
      margin: EdgeInsets.only(bottom: 16.h),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Event Image Header
          Container(
            height: 150.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(12.r)),
              gradient: LinearGradient(
                colors: [AppTheme.primaryBlue, AppTheme.secondaryColor],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(
                    _getCategoryIcon(event['category']),
                    size: 60.sp,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
                Positioned(
                  top: 12.h,
                  right: 12.w,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: isCompleted ? Colors.grey : (isFull ? AppTheme.errorColor : AppTheme.successColor),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      isCompleted ? 'Completed' : (isFull ? 'Full' : 'Available'),
                      style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title & Category
                Text(
                  event['title'],
                  style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4.h),
                Text(
                  event['category'],
                  style: TextStyle(color: AppTheme.primaryBlue, fontSize: 12.sp, fontWeight: FontWeight.w600),
                ),
                
                SizedBox(height: 12.h),
                
                // Date & Time
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 16.sp, color: Colors.grey),
                    SizedBox(width: 8.w),
                    Text(
                      DateFormat('EEE, MMM d, yyyy').format(date),
                      style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                    ),
                    SizedBox(width: 16.w),
                    Icon(Icons.access_time, size: 16.sp, color: Colors.grey),
                    SizedBox(width: 8.w),
                    Text(
                      DateFormat('h:mm a').format(date),
                      style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                    ),
                  ],
                ),
                
                SizedBox(height: 8.h),
                
                // Location
                Row(
                  children: [
                    Icon(Icons.location_on, size: 16.sp, color: Colors.grey),
                    SizedBox(width: 8.w),
                    Text(
                      event['location'],
                      style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                    ),
                  ],
                ),
                
                SizedBox(height: 8.h),
                
                // Instructor
                Row(
                  children: [
                    Icon(Icons.person, size: 16.sp, color: Colors.grey),
                    SizedBox(width: 8.w),
                    Text(
                      event['instructor'],
                      style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                    ),
                  ],
                ),
                
                SizedBox(height: 12.h),
                
                // Description
                Text(
                  event['description'],
                  style: TextStyle(color: Colors.black87, fontSize: 13.sp),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                
                SizedBox(height: 12.h),
                
                // Registration Status
                Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: (event['registered'] as int) / (event['slots'] as int),
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation(
                          isFull ? AppTheme.errorColor : AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      '${event['registered']}/${event['slots']}',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
                    ),
                  ],
                ),
                
                SizedBox(height: 16.h),
                
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _showEventDetails(event),
                        child: const Text('View Details'),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: isCompleted || isFull ? null : () => _registerForEvent(event),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          foregroundColor: AppTheme.pureWhite,
                        ),
                        child: Text(isCompleted ? 'Completed' : (isFull ? 'Full' : 'Register')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_busy, size: 80.sp, color: Colors.grey.shade300),
          SizedBox(height: 16.h),
          Text(
            'No events found',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16.sp),
          ),
          SizedBox(height: 8.h),
          Text(
            'Try changing your filter',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14.sp),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Wellness':
        return Icons.spa;
      case 'Nutrition':
        return Icons.restaurant_menu;
      case 'Fitness':
        return Icons.fitness_center;
      case 'Sports':
        return Icons.sports;
      case 'Dance':
        return Icons.music_note;
      default:
        return Icons.event;
    }
  }

  void _showEventDetails(Map<String, dynamic> event) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    event['title'],
                    style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8.h),
                  Chip(
                    label: Text(event['category']),
                    backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
                  ),
                  SizedBox(height: 20.h),
                  _buildDetailRow(Icons.calendar_today, 'Date',
                      DateFormat('EEEE, MMMM d, yyyy').format(event['date'])),
                  _buildDetailRow(Icons.access_time, 'Time',
                      DateFormat('h:mm a').format(event['date'])),
                  _buildDetailRow(Icons.location_on, 'Location', event['location']),
                  _buildDetailRow(Icons.person, 'Instructor', event['instructor']),
                  _buildDetailRow(Icons.people, 'Slots',
                      '${event['registered']}/${event['slots']} registered'),
                  SizedBox(height: 20.h),
                  Text('Description', style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    event['description'],
                    style: TextStyle(fontSize: 14.sp, height: 1.5),
                  ),
                  SizedBox(height: 30.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _registerForEvent(event);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: AppTheme.pureWhite,
                        padding: EdgeInsets.all(16.w),
                      ),
                      child: const Text('Register for Event'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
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
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12.sp),
                ),
                Text(
                  value,
                  style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _registerForEvent(Map<String, dynamic> event) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Register for Event'),
        content: Text('Do you want to register for "${event['title']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Successfully registered for ${event['title']}!'),
                  backgroundColor: AppTheme.successColor,
                ),
              );
              setState(() {
                event['registered'] = (event['registered'] as int) + 1;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: AppTheme.pureWhite,
            ),
            child: const Text('Register'),
          ),
        ],
      ),
    );
  }
}

