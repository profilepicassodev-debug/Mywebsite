import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/auth_controller.dart';
import '../routing/app_routes.dart';
import '../models/user_role.dart';

class AuthMiddleware extends GetMiddleware {
  final UserRole? allowedRole;
  final List<UserRole>? allowedRoles;

  AuthMiddleware({this.allowedRole, this.allowedRoles});

  @override
  RouteSettings? redirect(String? route) {
    final authController = Get.find<AuthController>();
    
    // If user is not logged in, redirect to login
    if (!authController.isLoggedIn) {
      return const RouteSettings(name: AppRoutes.login);
    }

    final userRole = authController.currentUser?.role;
    
    // Superadmin has access to all routes
    if (userRole == UserRole.superadmin) {
      return null;
    }

    // Check if role is in allowed roles list
    if (allowedRoles != null && allowedRoles!.isNotEmpty) {
      if (!allowedRoles!.contains(userRole)) {
        return const RouteSettings(name: AppRoutes.unauthorized);
      }
      return null;
    }

    // If role is specified and user doesn't have required role, redirect to unauthorized
    if (allowedRole != null && userRole != allowedRole) {
      return const RouteSettings(name: AppRoutes.unauthorized);
    }

    return null;
  }
}
