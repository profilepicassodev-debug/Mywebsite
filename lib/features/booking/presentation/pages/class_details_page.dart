import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:thexl_gym/core/constants/app_colors.dart';
import 'package:thexl_gym/core/constants/app_text_styles.dart';
import 'package:thexl_gym/core/widgets/glass_widgets.dart';
import 'package:thexl_gym/features/booking/data/models/class_model.dart';
import 'package:thexl_gym/features/booking/presentation/providers/booking_provider.dart';
import 'package:thexl_gym/features/booking/presentation/widgets/instructor_card.dart';

class ClassDetailsPage extends StatefulWidget {
  final String classId;
  final GymClass? initialClass;

  const ClassDetailsPage({
    Key? key,
    required this.classId,
    this.initialClass,
  }) : super(key: key);

  @override
  _ClassDetailsPageState createState() => _ClassDetailsPageState();
}

class _ClassDetailsPageState extends State<ClassDetailsPage> {
  bool _isLoading = false;
  GymClass? _gymClass;
  String? _error;

  @override
  void initState() {
    super.initState();
    _gymClass = widget.initialClass;
    if (_gymClass == null) {
      _loadClassDetails();
    }
  }

  Future<void> _loadClassDetails() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final provider = context.read<BookingProvider>();
      final classes = await provider.loadUpcomingClasses();
      final classData = classes.firstWhere(
        (c) => c.id == widget.classId,
        orElse: () => throw Exception('Class not found'),
      );
      
      if (mounted) {
        setState(() {
          _gymClass = classData;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load class details';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return GlassScaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _gymClass == null
                  ? const Center(child: Text('Class not found'))
                  : _buildClassDetails(theme, _gymClass!),
    );
  }

  Widget _buildClassDetails(ThemeData theme, GymClass gymClass) {
    return CustomScrollView(
      slivers: [
        // App Bar with image
        SliverAppBar(
          expandedHeight: 280,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(
              gymClass.name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            background: Stack(
              fit: StackFit.expand,
              children: [
                // Class image
                Image.asset(
                  gymClass.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[200],
                    child: const Icon(Icons.fitness_center, size: 50),
                  ),
                ),
                // Gradient overlay
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                      stops: const [0.5, 1.0],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Class details
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Class time and difficulty
                Row(
                  children: [
                    _buildInfoChip(
                      icon: Icons.access_time,
                      text: '${_formatTime(gymClass.startTime)} - ${_formatTime(gymClass.endTime)}',
                    ),
                    const SizedBox(width: 8),
                    _buildInfoChip(
                      icon: Icons.star,
                      text: gymClass.difficulty,
                      color: _getDifficultyColor(gymClass.difficulty),
                    ),
                    const Spacer(),
                    if (gymClass.isBooked)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.primary),
                        ),
                        child: Text(
                          'Booked',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // Class description
                Text(
                  'About This Class',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  gymClass.description.isNotEmpty
                      ? gymClass.description
                      : 'No description available for this class.',
                  style: theme.textTheme.bodyLarge,
                ),

                const SizedBox(height: 24),

                // Class details grid
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 3,
                  children: [
                    _buildDetailItem(
                      icon: Icons.people_outline,
                      title: 'Capacity',
                      value: '${gymClass.bookedCount}/${gymClass.capacity}',
                    ),
                    _buildDetailItem(
                      icon: Icons.location_on_outlined,
                      title: 'Room',
                      value: gymClass.room,
                    ),
                    _buildDetailItem(
                      icon: Icons.timer_outlined,
                      title: 'Duration',
                      value: '${gymClass.duration} min',
                    ),
                    _buildDetailItem(
                      icon: Icons.calendar_today,
                      title: 'Date',
                      value: _formatDate(gymClass.startTime),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Instructor
                if (gymClass.instructor.isNotEmpty) ...[
                  Text(
                    'Instructor',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  InstructorCard(
                    name: gymClass.instructor,
                    specialty: gymClass.difficulty,
                    onTap: () {
                      // Navigate to instructor profile
                    },
                  ),
                  const SizedBox(height: 24),
                ],

                // Tags
                if (gymClass.tags.isNotEmpty) ...[
                  Text(
                    'Tags',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: gymClass.tags
                        .map((tag) => Chip(
                              label: Text(tag),
                              backgroundColor: Colors.grey[200],
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                ],

                // Spacer to account for bottom button
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ],
      
      // Book/Cancel button
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Consumer<BookingProvider>(
          builder: (context, provider, _) {
            final isBooked = gymClass.isBooked;
            final isFull = gymClass.availableSpots <= 0;
            
            return ElevatedButton(
              onPressed: isFull && !isBooked
                  ? null
                  : () => _handleBookingAction(context, gymClass, provider),
              style: ElevatedButton.styleFrom(
                backgroundColor: isBooked ? Colors.red : AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                isBooked
                    ? 'Cancel Booking'
                    : isFull
                        ? 'Class Full'
                        : 'Book Now (${gymClass.availableSpots} spots left)',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String text,
    Color? color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color?.withOpacity(0.1) ?? Colors.grey[200],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color ?? Colors.grey[700]),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color ?? Colors.grey[700],
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleBookingAction(
    BuildContext context,
    GymClass gymClass,
    BookingProvider provider,
  ) async {
    final isBooked = gymClass.isBooked;
    
    if (isBooked) {
      // Show confirmation dialog for cancellation
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Cancel Booking'),
          content: const Text(
            'Are you sure you want to cancel your booking for this class?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No, Keep It'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes, Cancel'),
            ),
          ],
        ),
      );

      if (confirm == true) {
        final success = await provider.cancelBooking(gymClass.bookingId!);
        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Booking cancelled successfully'),
              backgroundColor: Colors.green,
            ),
          );
          // Update the UI
          setState(() {
            _gymClass = _gymClass!.copyWith(isBooked: false, bookingId: null);
          });
        }
      }
    } else {
      // Book the class
      final success = await provider.bookClass(gymClass);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Class booked successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        // Update the UI
        setState(() {
          _gymClass = _gymClass!.copyWith(isBooked: true);
        });
      }
    }
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime date) {
    return '${_getWeekday(date.weekday)}, ${date.day} ${_getMonth(date.month)}';
  }

  String _getWeekday(int weekday) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return weekdays[weekday - 1];
  }

  String _getMonth(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return Colors.green;
      case 'intermediate':
        return Colors.orange;
      case 'advanced':
        return Colors.red;
      default:
        return AppColors.primary;
    }
  }
}
