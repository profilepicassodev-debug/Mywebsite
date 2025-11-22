import 'package:flutter/material.dart';
import 'package:thexl_gym/core/constants/app_colors.dart';
import 'package:thexl_gym/core/constants/app_text_styles.dart';

class ClassSchedule {
  final String id;
  final String className;
  final String instructor;
  final DateTime startTime;
  final DateTime endTime;
  final String room;
  final bool isBooked;
  final String imageUrl;

  ClassSchedule({
    required this.id,
    required this.className,
    required this.instructor,
    required this.startTime,
    required this.endTime,
    required this.room,
    this.isBooked = false,
    this.imageUrl = 'assets/images/placeholder_class.jpg',
  });
}

class UpcomingClasses extends StatelessWidget {
  const UpcomingClasses({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // TODO: Fetch from API - /classes?status=upcoming
    final upcomingClasses = <ClassSchedule>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Upcoming Classes',
              style: AppTextStyles.subtitle1.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                // View all classes
                Navigator.pushNamed(context, '/classes');
              },
              child: Text(
                'See All',
                style: AppTextStyles.button.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: upcomingClasses.length,
          itemBuilder: (context, index) {
            final classItem = upcomingClasses[index];
            return _buildClassItem(context, classItem);
          },
        ),
      ],
    );
  }

  Widget _buildClassItem(BuildContext context, ClassSchedule classItem) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Class header with image
          Container(
            height: 100,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              image: DecorationImage(
                image: AssetImage(classItem.imageUrl),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    classItem.className,
                    style: AppTextStyles.subtitle1.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        color: Colors.white70,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        classItem.instructor,
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Class details
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Time
                _buildDetailItem(
                  Icons.access_time,
                  '${_formatTime(classItem.startTime)} - ${_formatTime(classItem.endTime)}',
                ),
                const SizedBox(width: 16),
                // Location
                _buildDetailItem(
                  Icons.location_on_outlined,
                  classItem.room,
                ),
                const Spacer(),
                // Action button
                ElevatedButton(
                  onPressed: classItem.isBooked
                      ? () {
                          // Cancel booking
                        }
                      : () {
                          // Book class
                        },
                  style: ElevatedButton.styleFrom(
                    primary: classItem.isBooked
                        ? Colors.grey[300]
                        : AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: Text(
                    classItem.isBooked ? 'Booked' : 'Book Now',
                    style: AppTextStyles.button.copyWith(
                      color: classItem.isBooked ? Colors.black87 : Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: AppTextStyles.caption.copyWith(
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}
