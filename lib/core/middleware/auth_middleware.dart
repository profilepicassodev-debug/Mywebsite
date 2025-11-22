import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../providers/auth_controller.dart';
import '../routing/app_routes.dart';
import '../models/user_role.dart';

class AuthMiddleware extends GetMiddleware {
  final UserRole? allowedRole;

  AuthMiddleware({this.allowedRole});

  @override
  RouteSettings? redirect(String? route) {
    final authController = Get.find<AuthController>();
    
    // If user is not logged in, redirect to login
    if (!authController.isLoggedIn) {
      return const RouteSettings(name: AppRoutes.login);
    }

    // If role is specified and user doesn't have required role, redirect to unauthorized
    if (allowedRole != null && 
        authController.currentUser?.role != allowedRole) {
      return const RouteSettings(name: AppRoutes.unauthorized);
    }

    return null;
  }
}
