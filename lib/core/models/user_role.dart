enum UserRole {
  admin,
  trainer,
  nutritionist,
  member,
  caffe,
  frontDesk,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.admin:
        return 'Administrator';
      case UserRole.trainer:
        return 'Trainer';
      case UserRole.nutritionist:
        return 'Nutritionist';
      case UserRole.member:
        return 'Member';
      case UserRole.caffe:
        return 'Café Staff';
      case UserRole.frontDesk:
        return 'Front Desk';
    }
  }

  String get description {
    switch (this) {
      case UserRole.admin:
        return 'Full access to all features and data';
      case UserRole.trainer:
        return 'Access to member workouts, progress tracking, and scheduling';
      case UserRole.nutritionist:
        return 'Access to member nutrition data and diet plan management';
      case UserRole.member:
        return 'View personal data, workouts, and nutrition plans';
      case UserRole.caffe:
        return 'Manage café operations, view member diets, and update meal status';
      case UserRole.frontDesk:
        return 'Manage registrations, payments, bookings, and member services';
    }
  }

  List<String> get permissions {
    switch (this) {
      case UserRole.admin:
        return [
          'view_all_members',
          'edit_all_members',
          'delete_members',
          'view_all_trainers',
          'edit_trainers',
          'view_all_nutritionists',
          'edit_nutritionists',
          'view_all_diet_plans',
          'edit_all_diet_plans',
          'delete_diet_plans',
          'view_all_workouts',
          'edit_all_workouts',
          'view_all_statistics',
          'manage_attendance',
          'manage_bookings',
          'view_reports',
          'manage_settings',
        ];
      case UserRole.trainer:
        return [
          'view_assigned_members',
          'edit_member_workouts',
          'view_member_progress',
          'edit_member_progress',
          'view_member_statistics',
          'manage_workout_schedules',
          'view_attendance',
          'manage_bookings',
        ];
      case UserRole.nutritionist:
        return [
          'view_assigned_members',
          'view_member_nutrition_data',
          'edit_member_nutrition_data',
          'create_diet_plans',
          'edit_diet_plans',
          'view_member_statistics',
          'view_member_progress',
        ];
      case UserRole.member:
        return [
          'view_own_profile',
          'edit_own_profile',
          'view_own_workouts',
          'view_own_progress',
          'view_own_diet_plans',
          'view_own_statistics',
          'view_own_attendance',
          'book_sessions',
        ];
      case UserRole.caffe:
        return [
          'view_member_diets',
          'update_meal_status',
          'view_cafe_orders',
          'manage_cafe_inventory',
        ];
      case UserRole.frontDesk:
        return [
          'view_all_members',
          'register_new_members',
          'collect_payments',
          'manage_bookings',
          'view_enquiries',
          'manage_follow_ups',
        ];
    }
  }

  bool hasPermission(String permission) {
    return permissions.contains(permission);
  }
}
