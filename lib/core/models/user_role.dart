enum UserRole {
  superadmin,
  admin,
  trainer,
  nutritionist,
  member,
  caffe,
  frontDesk,
  ptManager,
  floorSupervisor,
  operations,
  backOffice,
  accountant,
  maintenance,
  housekeeping,
  assistantManager,
  hrm,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.superadmin:
        return 'Super Administrator';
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
      case UserRole.ptManager:
        return 'PT Manager';
      case UserRole.floorSupervisor:
        return 'Floor Supervisor';
      case UserRole.operations:
        return 'Operations Manager';
      case UserRole.backOffice:
        return 'Back Office';
      case UserRole.accountant:
        return 'Accountant';
      case UserRole.maintenance:
        return 'Maintenance';
      case UserRole.housekeeping:
        return 'Housekeeping Supervisor';
      case UserRole.assistantManager:
        return 'Assistant Manager';
      case UserRole.hrm:
        return 'HR Manager';
    }
  }

  String get description {
    switch (this) {
      case UserRole.superadmin:
        return 'Full access to all locations and features across the entire organization';
      case UserRole.admin:
        return 'Full access to all features and data for assigned location';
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
      case UserRole.ptManager:
        return 'Manage PT sessions, trainers, massage services, and PT targets';
      case UserRole.floorSupervisor:
        return 'Supervise floor operations and approve trainer leaves';
      case UserRole.operations:
        return 'Manage operations, staff, and daily activities';
      case UserRole.backOffice:
        return 'Manage attendance, follow-ups, and back office tasks';
      case UserRole.accountant:
        return 'Manage finances, payments, expenses, and reports';
      case UserRole.maintenance:
        return 'Manage maintenance, vendors, and facility upkeep';
      case UserRole.housekeeping:
        return 'Manage housekeeping operations and staff';
      case UserRole.assistantManager:
        return 'Assist in management tasks and operations';
      case UserRole.hrm:
        return 'Manage HR operations, staff onboarding, salary, and leaves';
    }
  }

  List<String> get permissions {
    switch (this) {
      case UserRole.superadmin:
        return [
          'view_all_locations',
          'manage_all_locations',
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
          'manage_users',
        ];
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
      case UserRole.ptManager:
        return [
          'view_all_members',
          'manage_pt_sessions',
          'manage_trainers',
          'manage_massage',
          'view_pt_targets',
          'manage_pt_trials',
        ];
      case UserRole.floorSupervisor:
        return [
          'view_trainers',
          'approve_trainer_leaves',
          'view_floor_operations',
        ];
      case UserRole.operations:
        return [
          'view_all_members',
          'view_staff',
          'manage_operations',
          'view_reports',
        ];
      case UserRole.backOffice:
        return [
          'view_attendance',
          'manage_follow_ups',
          'manage_swimming_tasks',
          'view_reports',
        ];
      case UserRole.accountant:
        return [
          'view_all_payments',
          'manage_expenses',
          'view_pt_sessions',
          'view_staff_attendance',
          'manage_cash_handover',
          'view_reports',
        ];
      case UserRole.maintenance:
        return [
          'manage_vendors',
          'create_maintenance_reports',
          'manage_checklist',
        ];
      case UserRole.housekeeping:
        return [
          'manage_housekeeping',
          'view_reports',
        ];
      case UserRole.assistantManager:
        return [
          'view_all_members',
          'view_staff',
          'view_payments',
          'view_reports',
        ];
      case UserRole.hrm:
        return [
          'view_staff',
          'manage_staff',
          'manage_onboarding',
          'manage_salary',
          'manage_leaves',
          'manage_notices',
          'view_reports',
        ];
    }
  }

  bool hasPermission(String permission) {
    return permissions.contains(permission);
  }
}
