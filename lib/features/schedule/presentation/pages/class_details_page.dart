import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:thexl_gym/core/theme/app_theme.dart';
import 'package:thexl_gym/core/widgets/glass_widgets.dart';
import 'package:thexl_gym/features/schedule/data/models/class_schedule_model.dart';
import 'package:thexl_gym/features/schedule/presentation/providers/schedule_provider.dart';
import 'package:thexl_gym/features/auth/presentation/providers/auth_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class ClassDetailsPage extends StatelessWidget {
  final ClassSchedule classSchedule;

  const ClassDetailsPage({
    Key? key,
    required this.classSchedule,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeFormat = DateFormat('h:mm a');
    final dateFormat = DateFormat('EEEE, MMM d, y');
    
    return GlassScaffold(
      body: CustomScrollView(
        slivers: [
          // Header with image and back button
          SliverAppBar(
            expandedHeight: 250.h,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Class image (placeholder)
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.black.withOpacity(0.3),
                        ],
                      ),
                      image: DecorationImage(
                        image: _getClassImage(classSchedule.title),
                        fit: BoxFit.cover,
                        colorFilter: ColorFilter.mode(
                          Colors.black.withOpacity(0.3),
                          BlendMode.darken,
                        ),
                      ),
                    ),
                  ),
                  // Class title overlay
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.all(16.r),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.8),
                          ],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Difficulty badge
                          Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: _getDifficultyColor(classSchedule.difficultyLevel)
                                    .withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: _getDifficultyColor(classSchedule.difficultyLevel),
                                ),
                              ),
                              child: Text(
                                classSchedule.difficultyLevel,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: _getDifficultyColor(classSchedule.difficultyLevel),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          // Class title
                          Text(
                            classSchedule.title,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          // Class time
                          Text(
                            '${dateFormat.format(classSchedule.startTime)} • ${timeFormat.format(classSchedule.startTime)} - ${timeFormat.format(classSchedule.endTime)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            leading: IconButton(
              icon: Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_back_ios_rounded,
                  size: 20.sp,
                  color: Colors.white,
                ),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.share_rounded,
                    size: 20.sp,
                    color: Colors.white,
                  ),
                ),
                onPressed: () => _shareClassDetails(),
              ),
            ],
          ),
          
          // Main content
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Class details row
                  _buildDetailRow(
                    icon: Icons.person_outline_rounded,
                    title: 'Instructor',
                    subtitle: classSchedule.instructorName,
                    onTap: () => _viewInstructorProfile(context, classSchedule.instructorId),
                  ),
                  
                  _buildDetailRow(
                    icon: Icons.room_outlined,
                    title: 'Location',
                    subtitle: classSchedule.room,
                    onTap: () => _viewLocationOnMap(),
                  ),
                  
                  _buildDetailRow(
                    icon: Icons.group_outlined,
                    title: 'Capacity',
                    subtitle: '${classSchedule.currentBookings}/${classSchedule.maxCapacity} spots filled',
                  ),
                  
                  _buildDetailRow(
                    icon: Icons.access_time_rounded,
                    title: 'Duration',
                    subtitle: '${classSchedule.duration.inMinutes} minutes',
                  ),
                  
                  Divider(height: 40.h),
                  
                  // Class description
                  Text(
                    'About This Class',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    classSchedule.description.isNotEmpty
                        ? classSchedule.description
                        : '${classSchedule.title} is a ${classSchedule.difficultyLevel.toLowerCase()} level class designed to help you achieve your fitness goals. This class is suitable for ${_getSuitableForText(classSchedule.difficultyLevel)}.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  
                  if (classSchedule.equipmentRequired.isNotEmpty) ...[  
                    SizedBox(height: 16.h),
                    Text(
                      'What to Bring',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        ...classSchedule.equipmentRequired.map((item) => Chip(
                          label: Text(item),
                          backgroundColor: theme.cardColor,
                          side: BorderSide(color: theme.dividerColor),
                        )).toList(),
                      ],
                    ),
                  ],
                  
                  // Reviews section
                  SizedBox(height: 24.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Reviews & Ratings',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () => _viewAllReviews(),
                        child: const Text('See All'),
                      ),
                    ],
                  ),
                  _buildReviewSummary(),
                  
                  // Add to calendar button
                  if (!classSchedule.isPast)
                    Container(
                      margin: EdgeInsets.symmetric(vertical: 16.h),
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _addToCalendar,
                        icon: Icon(Icons.calendar_today_rounded, size: 18.sp),
                        label: const Text('Add to Calendar'),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          side: BorderSide(color: theme.primaryColor),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
      // Bottom action bar
      bottomNavigationBar: _buildBottomActionBar(context),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                icon,
                color: Theme.of(context).primaryColor,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).hintColor,
                        ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
            if (onTap != null) ...[
              Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).hintColor,
                size: 20.sp,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReviewSummary() {
    // TODO: Replace with actual reviews data
    final double rating = 4.5;
    final int reviewCount = 24;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              rating.toStringAsFixed(1),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            SizedBox(width: 8.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RatingBarIndicator(
                  rating: rating,
                  itemBuilder: (context, index) => Icon(
                    Icons.star_rounded,
                    color: Colors.amber,
                  ),
                  itemCount: 5,
                  itemSize: 20.sp,
                  direction: Axis.horizontal,
                ),
                Text(
                  '$reviewCount reviews',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 16.h),
        // Rating distribution (simplified)
        _buildRatingBar('5', 0.75, Theme.of(context).primaryColor),
        _buildRatingBar('4', 0.15, Theme.of(context).primaryColor),
        _buildRatingBar('3', 0.05, Theme.of(context).primaryColor),
        _buildRatingBar('2', 0.03, Theme.of(context).primaryColor),
        _buildRatingBar('1', 0.02, Theme.of(context).primaryColor),
        
        // Write a review button
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _writeReview,
            icon: Icon(Icons.edit_rounded, size: 16.sp),
            label: const Text('Write a Review'),
          ),
        ),
      ],
    );
  }

  Widget _buildRatingBar(String label, double value, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: LinearProgressIndicator(
              value: value,
              backgroundColor: Theme.of(context).dividerColor,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8.h,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            '${(value * 100).toInt()}%',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).hintColor,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(BuildContext context) {
    final scheduleProvider = Provider.of<ScheduleProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final isBooked = scheduleProvider.isClassBooked(classSchedule.id);
    final isFull = classSchedule.currentBookings >= classSchedule.maxCapacity;
    final isPast = classSchedule.startTime.isBefore(DateTime.now());

    if (isPast) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Price or status
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              isBooked ? 'Booked' : '1 Credit',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          
          const Spacer(),
          
          // Action button
          Consumer<ScheduleProvider>(
            builder: (context, provider, _) {
              if (isBooked) {
                return ElevatedButton.icon(
                  onPressed: provider.isBooking
                      ? null
                      : () => _handleBookingAction(provider, authProvider.user!.id, isBooked),
                  icon: provider.isBooking && provider.isClassBooked(classSchedule.id)
                      ? SizedBox(
                          width: 20.sp,
                          height: 20.sp,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Icon(Icons.cancel_outlined, size: 20.sp),
                  label: Text(provider.isBooking && provider.isClassBooked(classSchedule.id)
                      ? 'Cancelling...'
                      : 'Cancel Booking'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).errorColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                );
              } else {
                return ElevatedButton.icon(
                  onPressed: isFull || provider.isBooking
                      ? null
                      : () => _handleBookingAction(provider, authProvider.user!.id, isBooked),
                  icon: provider.isBooking && provider.isClassBooked(classSchedule.id)
                      ? SizedBox(
                          width: 20.sp,
                          height: 20.sp,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Icon(Icons.add_rounded, size: 20.sp),
                  label: Text(isFull 
                      ? 'Class Full' 
                      : (provider.isBooking && provider.isClassBooked(classSchedule.id)
                          ? 'Booking...' 
                          : 'Book Now')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isFull 
                        ? Theme.of(context).disabledColor 
                        : Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _handleBookingAction(
    ScheduleProvider provider,
    String userId,
    bool isCurrentlyBooked,
  ) async {
    final success = await provider.toggleBooking(
      scheduleId: classSchedule.id,
      memberId: userId,
      isCurrentlyBooked: isCurrentlyBooked,
    );

    if (success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isCurrentlyBooked
                ? 'Your booking has been cancelled.'
                : 'Successfully booked! See you there!',
          ),
          backgroundColor: isCurrentlyBooked ? AppTheme.warning : AppTheme.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          action: SnackBarAction(
            label: 'Dismiss',
            textColor: Colors.white,
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          ),
        ),
      );

      if (!isCurrentlyBooked && context.mounted) {
        // Show booking confirmation dialog
        await _showBookingConfirmation();
      }
    }
  }

  Future<void> _showBookingConfirmation() async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Booking Confirmed!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('You\'re all set for ${classSchedule.title}!'),
            SizedBox(height: 16.h),
            Text(
              '${classSchedule.startTime.toString().substring(0, 10)} • ${classSchedule.timeRange}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8.h),
            const Text('We\'ll send you a reminder 1 hour before the class.'),
            SizedBox(height: 16.h),
            const Text('Would you like to add this to your calendar?'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No Thanks'),
          ),
          ElevatedButton(
            onPressed: () {
              _addToCalendar();
              Navigator.pop(context);
            },
            child: const Text('Add to Calendar'),
          ),
        ],
      ),
    );
  }

  // Helper methods for actions
  void _shareClassDetails() {
    // TODO: Implement share functionality
    final text = 'Check out ${classSchedule.title} at ${classSchedule.timeRange} on ${classSchedule.startTime.toString().substring(0, 10)}. ${classSchedule.description.isNotEmpty ? classSchedule.description : 'Join me for a great workout!'}';
    // Share.share(text);
  }

  void _viewInstructorProfile(BuildContext context, String instructorId) {
    // TODO: Navigate to instructor profile
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => InstructorProfilePage(instructorId: instructorId),
    //   ),
    // );
  }

  void _viewLocationOnMap() async {
    // TODO: Open map with gym location
    final url = 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('The XL Gym ${classSchedule.room}')}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  void _viewAllReviews() {
    // TODO: Navigate to reviews page
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => ClassReviewsPage(classId: classSchedule.id),
    //   ),
    // );
  }

  void _writeReview() {
    // TODO: Show write review dialog
    // showModalBottomSheet(
    //   context: context,
    //   isScrollControlled: true,
    //   builder: (context) => WriteReviewDialog(classId: classSchedule.id),
    // );
  }

  Future<void> _addToCalendar() async {
    // TODO: Implement add to calendar functionality
    // final event = Event(
    //   title: classSchedule.title,
    //   description: classSchedule.description,
    //   location: classSchedule.room,
    //   startDate: classSchedule.startTime,
    //   endDate: classSchedule.endTime,
    // );
    // await Add2Calendar.addEvent2Cal(event);
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added ${classSchedule.title} to your calendar'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // Helper methods
  AssetImage _getClassImage(String className) {
    // TODO: Replace with actual class images
    if (className.toLowerCase().contains('yoga')) {
      return const AssetImage('assets/images/yoga_class.jpg');
    } else if (className.toLowerCase().contains('hiit') || 
               className.toLowerCase().contains('cardio')) {
      return const AssetImage('assets/images/hiit_class.jpg');
    } else if (className.toLowerCase().contains('cycle') || 
               className.toLowerCase().contains('spin')) {
      return const AssetImage('assets/images/cycling_class.jpg');
    } else {
      return const AssetImage('assets/images/gym_class.jpg');
    }
  }

  String _getSuitableForText(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return 'all fitness levels, especially those new to fitness';
      case 'intermediate':
        return 'those with some fitness experience';
      case 'advanced':
        return 'experienced fitness enthusiasts';
      default:
        return 'all fitness levels';
    }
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
