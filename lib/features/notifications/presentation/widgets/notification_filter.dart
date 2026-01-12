import 'package:flutter/material.dart';

enum NotificationFilter {
  all,
  unread,
  critical,
  high,
}

class NotificationFilterChips extends StatelessWidget {
  final NotificationFilter selectedFilter;
  final Function(NotificationFilter) onFilterChanged;
  final int? unreadCount;
  final int? criticalCount;
  final int? highCount;

  const NotificationFilterChips({
    Key? key,
    required this.selectedFilter,
    required this.onFilterChanged,
    this.unreadCount,
    this.criticalCount,
    this.highCount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildFilterChip(
            context,
            label: 'All',
            filter: NotificationFilter.all,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            context,
            label: 'Unread',
            filter: NotificationFilter.unread,
            count: unreadCount,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            context,
            label: 'Critical',
            filter: NotificationFilter.critical,
            count: criticalCount,
            color: Colors.red,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            context,
            label: 'High Priority',
            filter: NotificationFilter.high,
            count: highCount,
            color: Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required NotificationFilter filter,
    int? count,
    Color? color,
  }) {
    final isSelected = selectedFilter == filter;
    final theme = Theme.of(context);

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (count != null && count > 0) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.3)
                    : (color ?? theme.primaryColor).withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count > 99 ? '99+' : count.toString(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : (color ?? theme.primaryColor),
                ),
              ),
            ),
          ],
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          onFilterChanged(filter);
        }
      },
      backgroundColor: Colors.grey[200],
      selectedColor: color ?? theme.primaryColor,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      checkmarkColor: Colors.white,
    );
  }
}
