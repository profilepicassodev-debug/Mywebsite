import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// A comprehensive empty/error state widget for various scenarios
class EmptyStateWidget extends StatelessWidget {
  final EmptyStateType type;
  final String? title;
  final String? message;
  final IconData? icon;
  final String? actionText;
  final VoidCallback? onAction;
  final Widget? customContent;

  const EmptyStateWidget({
    super.key,
    required this.type,
    this.title,
    this.message,
    this.icon,
    this.actionText,
    this.onAction,
    this.customContent,
  });

  /// Factory constructor for no data state
  factory EmptyStateWidget.noData({
    String? title,
    String? message,
    IconData? icon,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return EmptyStateWidget(
      type: EmptyStateType.noData,
      title: title ?? 'No Data',
      message: message ?? 'There is no data to display',
      icon: icon ?? Icons.inbox_outlined,
      actionText: actionText,
      onAction: onAction,
    );
  }

  /// Factory constructor for error state
  factory EmptyStateWidget.error({
    String? title,
    String? message,
    IconData? icon,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return EmptyStateWidget(
      type: EmptyStateType.error,
      title: title ?? 'Something Went Wrong',
      message: message ?? 'An error occurred. Please try again.',
      icon: icon ?? Icons.error_outline,
      actionText: actionText ?? 'Retry',
      onAction: onAction,
    );
  }

  /// Factory constructor for no results from search
  factory EmptyStateWidget.noResults({
    String? searchQuery,
    String? message,
    VoidCallback? onAction,
  }) {
    return EmptyStateWidget(
      type: EmptyStateType.noResults,
      title: searchQuery != null ? 'No results for "$searchQuery"' : 'No Results Found',
      message: message ?? 'Try adjusting your search or filters',
      icon: Icons.search_off,
      actionText: 'Clear Filters',
      onAction: onAction,
    );
  }

  /// Factory constructor for access denied
  factory EmptyStateWidget.accessDenied({
    String? message,
  }) {
    return EmptyStateWidget(
      type: EmptyStateType.accessDenied,
      title: 'Access Denied',
      message: message ?? 'You don\'t have permission to view this content',
      icon: Icons.lock_outline,
    );
  }

  /// Factory constructor for offline state
  factory EmptyStateWidget.offline({
    String? message,
    VoidCallback? onAction,
  }) {
    return EmptyStateWidget(
      type: EmptyStateType.offline,
      title: 'No Internet Connection',
      message: message ?? 'Please check your internet connection',
      icon: Icons.wifi_off,
      actionText: 'Retry',
      onAction: onAction,
    );
  }

  /// Factory constructor for coming soon
  factory EmptyStateWidget.comingSoon({
    String? title,
    String? message,
  }) {
    return EmptyStateWidget(
      type: EmptyStateType.comingSoon,
      title: title ?? 'Coming Soon',
      message: message ?? 'This feature is under development',
      icon: Icons.construction_outlined,
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    final displayIcon = icon ?? _getDefaultIcon();
    final displayTitle = title ?? _getDefaultTitle();
    final displayMessage = message ?? _getDefaultMessage();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                displayIcon,
                size: 80,
                color: color,
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Title
            Text(
              displayTitle,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 12),
            
            // Message
            Text(
              displayMessage,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            
            // Custom content
            if (customContent != null) ...[
              const SizedBox(height: 24),
              customContent!,
            ],
            
            // Action button
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: Icon(_getActionIcon()),
                label: Text(actionText!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getColor() {
    switch (type) {
      case EmptyStateType.error:
        return Colors.red;
      case EmptyStateType.accessDenied:
        return Colors.orange;
      case EmptyStateType.offline:
        return Colors.grey;
      case EmptyStateType.comingSoon:
        return Colors.purple;
      case EmptyStateType.noResults:
      case EmptyStateType.noData:
        return AppTheme.primary;
    }
  }

  IconData _getDefaultIcon() {
    switch (type) {
      case EmptyStateType.noData:
        return Icons.inbox_outlined;
      case EmptyStateType.error:
        return Icons.error_outline;
      case EmptyStateType.noResults:
        return Icons.search_off;
      case EmptyStateType.accessDenied:
        return Icons.lock_outline;
      case EmptyStateType.offline:
        return Icons.wifi_off;
      case EmptyStateType.comingSoon:
        return Icons.construction_outlined;
    }
  }

  String _getDefaultTitle() {
    switch (type) {
      case EmptyStateType.noData:
        return 'No Data';
      case EmptyStateType.error:
        return 'Something Went Wrong';
      case EmptyStateType.noResults:
        return 'No Results Found';
      case EmptyStateType.accessDenied:
        return 'Access Denied';
      case EmptyStateType.offline:
        return 'No Internet Connection';
      case EmptyStateType.comingSoon:
        return 'Coming Soon';
    }
  }

  String _getDefaultMessage() {
    switch (type) {
      case EmptyStateType.noData:
        return 'There is no data to display';
      case EmptyStateType.error:
        return 'An error occurred. Please try again.';
      case EmptyStateType.noResults:
        return 'Try adjusting your search or filters';
      case EmptyStateType.accessDenied:
        return 'You don\'t have permission to view this content';
      case EmptyStateType.offline:
        return 'Please check your internet connection';
      case EmptyStateType.comingSoon:
        return 'This feature is under development';
    }
  }

  IconData _getActionIcon() {
    switch (type) {
      case EmptyStateType.error:
      case EmptyStateType.offline:
        return Icons.refresh;
      case EmptyStateType.noResults:
        return Icons.clear;
      case EmptyStateType.noData:
      case EmptyStateType.accessDenied:
      case EmptyStateType.comingSoon:
        return Icons.add;
    }
  }
}

/// Types of empty states
enum EmptyStateType {
  noData,
  error,
  noResults,
  accessDenied,
  offline,
  comingSoon,
}

