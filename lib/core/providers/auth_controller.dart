import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/user_model.dart';
import '../models/user_role.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find();

  final Rx<UserModel?> _currentUser = Rx<UserModel?>(null);
  final RxBool _isLoading = false.obs;
  final RxBool _isLoggedIn = false.obs;

  UserModel? get currentUser => _currentUser.value;
  bool get isLoading => _isLoading.value;
  bool get isLoggedIn => _isLoggedIn.value;

  // Mock users for demonstration
  final List<UserModel> _mockUsers = [
    UserModel(
      id: 'admin_001',
      name: 'Admin User',
      email: 'admin@thexlgym.com',
      phone: '+1234567890',
      role: UserRole.admin,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      joinDate: DateTime.now().subtract(const Duration(days: 30)),
      lastLogin: DateTime.now(),
    ),
    UserModel(
      id: 'trainer_001',
      name: 'John Trainer',
      email: 'john@thexlgym.com',
      phone: '+1234567891',
      role: UserRole.trainer,
      createdAt: DateTime.now().subtract(const Duration(days: 25)),
      joinDate: DateTime.now().subtract(const Duration(days: 25)),
      lastLogin: DateTime.now(),
    ),
    UserModel(
      id: 'nutritionist_001',
      name: 'Sarah Nutritionist',
      email: 'sarah@thexlgym.com',
      phone: '+1234567892',
      role: UserRole.nutritionist,
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
      joinDate: DateTime.now().subtract(const Duration(days: 20)),
      lastLogin: DateTime.now(),
    ),
    UserModel(
      id: 'member_001',
      name: 'Mike Member',
      email: 'mike@thexlgym.com',
      phone: '+1234567893',
      role: UserRole.member,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      joinDate: DateTime.now().subtract(const Duration(days: 15)),
      lastLogin: DateTime.now(),
    ),
    UserModel(
      id: 'caffe_001',
      name: 'Lisa Café Staff',
      email: 'lisa@thexlgym.com',
      phone: '+1234567894',
      role: UserRole.caffe,
      createdAt: DateTime.now().subtract(const Duration(days: 10)),
      joinDate: DateTime.now().subtract(const Duration(days: 10)),
      lastLogin: DateTime.now(),
    ),
    UserModel(
      id: 'frontdesk_001',
      name: 'Front Desk Staff',
      email: 'frontdesk@thexlgym.com',
      phone: '+1234567895',
      role: UserRole.frontDesk,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      joinDate: DateTime.now().subtract(const Duration(days: 5)),
      lastLogin: DateTime.now(),
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    // Check if user is already logged in (from storage)
    _checkExistingLogin();
  }

  void _checkExistingLogin() {
    // In a real app, you'd check local storage or secure storage
    // For now, we'll simulate no existing login
    _isLoggedIn.value = false;
  }

  Future<bool> login(String email, String password, UserRole selectedRole) async {
    _isLoading.value = true;
    
    try {
      // Simulate API call delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      // NO VALIDATION - Accept any email/password and create a user for the selected role
      final user = _mockUsers.firstWhereOrNull((u) => u.role == selectedRole) ??
          UserModel(
            id: 'temp_${selectedRole.name}',
            name: '${selectedRole.displayName} User',
            email: email.isNotEmpty ? email : '${selectedRole.name}@thexlgym.com',
            phone: '+1234567890',
            role: selectedRole,
            createdAt: DateTime.now(),
            joinDate: DateTime.now(),
            lastLogin: DateTime.now(),
          );
      
      _currentUser.value = user;
      _isLoggedIn.value = true;
      
      Get.snackbar(
        'Welcome!',
        'Logged in as ${user.role.displayName}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 1),
      );
      
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'Login failed: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> logout() async {
    _isLoading.value = true;
    
    try {
      // Simulate API call delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      // In a real app, you'd clear secure storage
      // await _clearLoginState();
      
      _currentUser.value = null;
      _isLoggedIn.value = false;
      
      Get.snackbar(
        'Logged Out',
        'You have been successfully logged out',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.blue,
        colorText: Colors.white,
      );
      
      // Navigate to login screen
      Get.offAllNamed('/role-selection');
    } catch (e) {
      Get.snackbar(
        'Error',
        'Logout failed: $e',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  bool hasPermission(String permission) {
    return _currentUser.value?.hasPermission(permission) ?? false;
  }

  bool canAccessMember(String memberId) {
    return _currentUser.value?.canAccessMember(memberId) ?? false;
  }

  bool canEditDietPlan(String planId) {
    return _currentUser.value?.canEditDietPlan(planId) ?? false;
  }

  bool canViewStatistics() {
    return _currentUser.value?.canViewStatistics() ?? false;
  }

  UserRole? get currentUserRole => _currentUser.value?.role;

  String get currentUserName => _currentUser.value?.name ?? 'Unknown User';

  // Helper method to get available roles for login
  List<UserRole> getAvailableRoles() {
    return UserRole.values;
  }

  // Helper method to get users by role
  List<UserModel> getUsersByRole(UserRole role) {
    return _mockUsers.where((user) => user.role == role).toList();
  }

  // Helper method to get assigned members for trainer/nutritionist
  List<UserModel> getAssignedMembers() {
    final currentRole = _currentUser.value?.role;
    if (currentRole == null) return [];
    
    switch (currentRole) {
      case UserRole.admin:
        return _mockUsers.where((user) => user.role == UserRole.member).toList();
      case UserRole.trainer:
      case UserRole.nutritionist:
        // In a real app, you'd filter by actual assignments
        return _mockUsers.where((user) => user.role == UserRole.member).toList();
      case UserRole.member:
        return [];
      case UserRole.caffe:
        return _mockUsers.where((user) => user.role == UserRole.member).toList();
      case UserRole.frontDesk:
        return _mockUsers.where((user) => user.role == UserRole.member).toList();
    }
  }
}
