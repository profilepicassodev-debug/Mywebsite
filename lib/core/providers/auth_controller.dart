import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/user_role.dart';
import '../constants/app_constants.dart';
import '../services/api_service.dart';
import '../routing/app_routes.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find();

  final Rx<UserModel?> _currentUser = Rx<UserModel?>(null);
  final RxBool _isLoading = false.obs;
  final RxBool _isLoggedIn = false.obs;
  final ApiService _api = ApiService();

  UserModel? get currentUser => _currentUser.value;
  bool get isLoading => _isLoading.value;
  bool get isLoggedIn => _isLoggedIn.value;
  
  // Initialize controller and check for saved user
  @override
  void onInit() {
    super.onInit();
    _checkAuthStatus();
  }
  
  // Check if user is already logged in
  void _checkAuthStatus() async {
    _isLoading.value = true;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.userTokenKey);
      final userDataStr = prefs.getString(AppConstants.userDataKey);
      
      if (token != null && userDataStr != null) {
        final userData = jsonDecode(userDataStr);
        _currentUser.value = UserModel.fromJson(userData);
        _isLoggedIn.value = true;
      }
    } catch (e) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.userTokenKey);
      await prefs.remove(AppConstants.userDataKey);
      _currentUser.value = null;
      _isLoggedIn.value = false;
    } finally {
      _isLoading.value = false;
    }
  }
  
  // Login with email and password
  Future<bool> login(String email, String password) async {
    _isLoading.value = true;
    
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.apiUrl}${AppConstants.loginEndpoint}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      ).timeout(AppConstants.apiTimeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['access_token'] ?? data['token'];
        final userData = data['user'] ?? data;
        
        // Save token and user data
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.userTokenKey, token);
        await prefs.setString(AppConstants.userDataKey, jsonEncode(userData));
        
        _currentUser.value = UserModel.fromJson(userData);
        _isLoggedIn.value = true;
        
        return true;
      } else {
        final error = jsonDecode(response.body);
        Get.snackbar(
          'Login Failed',
          error['message'] ?? 'Invalid credentials',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Login failed: ${e.toString()}',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    } finally {
      _isLoading.value = false;
    }
  }
  
  // Logout user
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.userTokenKey);
      
      // Call logout API
      if (token != null) {
        try {
          await http.post(
            Uri.parse('${AppConstants.apiUrl}${AppConstants.logoutEndpoint}'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          ).timeout(const Duration(seconds: 5));
        } catch (e) {
          // Continue with local logout even if API call fails
        }
      }
      
      // Clear local storage
      await prefs.remove(AppConstants.userTokenKey);
      await prefs.remove(AppConstants.userDataKey);
      await prefs.remove(AppConstants.userRoleKey);
      
      _currentUser.value = null;
      _isLoggedIn.value = false;
      
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      print('Error during logout: $e');
      // Still clear local state
      _currentUser.value = null;
      _isLoggedIn.value = false;
      Get.offAllNamed(AppRoutes.login);
    }
  }
  
  // Simple password hashing for demo (use proper hashing in production)
  String _hashPassword(String password) {
    // In a real app, use a proper hashing algorithm like bcrypt
    return password; // This is just for demo, don't use in production
  }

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

  Future<bool> loginWithRole(String email, String password, UserRole selectedRole) async {
    // Use the main login method which calls the API
    return await login(email, password);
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
      case UserRole.ptManager:
      case UserRole.floorSupervisor:
      case UserRole.operations:
      case UserRole.backOffice:
      case UserRole.accountant:
      case UserRole.maintenance:
      case UserRole.housekeeping:
      case UserRole.assistantManager:
        return _mockUsers.where((user) => user.role == UserRole.member).toList();
    }
  }
}
