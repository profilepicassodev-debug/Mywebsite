import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_theme.dart';

class CustomErrorWidget extends StatelessWidget {
  final String? title;
  final String? message;
  final String? buttonText;
  final VoidCallback? onRetry;
  final IconData? icon;
  final Color? iconColor;

  const CustomErrorWidget({
    super.key,
    this.title,
    this.message,
    this.buttonText,
    this.onRetry,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                color: (iconColor ?? AppTheme.errorColor).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(40.r),
              ),
              child: Icon(
                icon ?? Icons.error_outline,
                size: 40.sp,
                color: iconColor ?? AppTheme.errorColor,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              title ?? 'Something went wrong',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              message ?? 'We encountered an unexpected error. Please try again.',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              SizedBox(height: 32.h),
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  onPressed: onRetry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    buttonText ?? 'Try Again',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class NetworkErrorWidget extends StatelessWidget {
  final VoidCallback? onRetry;

  const NetworkErrorWidget({
    super.key,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return CustomErrorWidget(
      title: 'No Internet Connection',
      message: 'Please check your internet connection and try again.',
      buttonText: 'Retry',
      onRetry: onRetry,
      icon: Icons.wifi_off,
      iconColor: AppTheme.warningColor,
    );
  }
}

class NotFoundErrorWidget extends StatelessWidget {
  final String? itemName;
  final VoidCallback? onRetry;

  const NotFoundErrorWidget({
    super.key,
    this.itemName,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return CustomErrorWidget(
      title: '${itemName ?? 'Item'} Not Found',
      message: 'The ${itemName?.toLowerCase() ?? 'item'} you\'re looking for doesn\'t exist or has been removed.',
      buttonText: 'Go Back',
      onRetry: onRetry,
      icon: Icons.search_off,
      iconColor: AppTheme.infoColor,
    );
  }
}

class ServerErrorWidget extends StatelessWidget {
  final VoidCallback? onRetry;

  const ServerErrorWidget({
    super.key,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return CustomErrorWidget(
      title: 'Server Error',
      message: 'Our servers are experiencing issues. Please try again in a few moments.',
      buttonText: 'Retry',
      onRetry: onRetry,
      icon: Icons.cloud_off,
      iconColor: AppTheme.errorColor,
    );
  }
}

class PermissionErrorWidget extends StatelessWidget {
  final String? permission;
  final VoidCallback? onRequestPermission;

  const PermissionErrorWidget({
    super.key,
    this.permission,
    this.onRequestPermission,
  });

  @override
  Widget build(BuildContext context) {
    return CustomErrorWidget(
      title: 'Permission Required',
      message: 'Please grant ${permission ?? 'the required'} permission to continue.',
      buttonText: 'Grant Permission',
      onRetry: onRequestPermission,
      icon: Icons.lock_outline,
      iconColor: AppTheme.warningColor,
    );
  }
}

class EmptyStateWidget extends StatelessWidget {
  final String? title;
  final String? message;
  final String? buttonText;
  final VoidCallback? onAction;
  final IconData? icon;
  final Color? iconColor;

  const EmptyStateWidget({
    super.key,
    this.title,
    this.message,
    this.buttonText,
    this.onAction,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                color: (iconColor ?? AppTheme.primaryColor).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(40.r),
              ),
              child: Icon(
                icon ?? Icons.inbox_outlined,
                size: 40.sp,
                color: iconColor ?? AppTheme.primaryColor,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              title ?? 'No items found',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              message ?? 'There are no items to display at the moment.',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (onAction != null && buttonText != null) ...[
              SizedBox(height: 32.h),
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  onPressed: onAction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    buttonText!,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class MaintenanceWidget extends StatelessWidget {
  final String? message;

  const MaintenanceWidget({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return CustomErrorWidget(
      title: 'Under Maintenance',
      message: message ?? 'We\'re currently performing maintenance to improve your experience. Please check back soon.',
      icon: Icons.build,
      iconColor: AppTheme.warningColor,
    );
  }
}

class TimeoutErrorWidget extends StatelessWidget {
  final VoidCallback? onRetry;

  const TimeoutErrorWidget({
    super.key,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return CustomErrorWidget(
      title: 'Request Timeout',
      message: 'The request took too long to complete. Please check your connection and try again.',
      buttonText: 'Retry',
      onRetry: onRetry,
      icon: Icons.timer_off,
      iconColor: AppTheme.warningColor,
    );
  }
}

class UnauthorizedErrorWidget extends StatelessWidget {
  final VoidCallback? onLogin;

  const UnauthorizedErrorWidget({
    super.key,
    this.onLogin,
  });

  @override
  Widget build(BuildContext context) {
    return CustomErrorWidget(
      title: 'Access Denied',
      message: 'You don\'t have permission to access this content. Please log in with the correct account.',
      buttonText: 'Log In',
      onRetry: onLogin,
      icon: Icons.lock,
      iconColor: AppTheme.errorColor,
    );
  }
}
