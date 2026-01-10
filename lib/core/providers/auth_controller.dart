import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/user_role.dart';
import '../constants/app_constants.dart';
import '../services/api_service.dart';
import '../routing/app_routes.dart';
import '../theme/neon_theme.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find();

  final Rx<UserModel?> _currentUser = Rx<UserModel?>(null);
  final RxBool _isLoading = false.obs;
  final RxBool _isLoggedIn = false.obs;
  final ApiService _api = ApiService();
  Timer? _sessionTimer;
  static const String _sessionStartKey = 'session_start_time';
  static const String _appRestartKey = 'app_restart_flag';
  static const int _sessionTimeoutMinutes = 30;

  UserModel? get currentUser => _currentUser.value;
  bool get isLoading => _isLoading.value;
  bool get isLoggedIn => _isLoggedIn.value;
  
  // Initialize controller and check for saved user
  @override
  void onInit() {
    super.onInit();
    _checkAuthStatus();
  }

  @override
  void onClose() {
    _sessionTimer?.cancel();
    super.onClose();
  }
  
  // Check if user is already logged in
  void _checkAuthStatus() async {
    // Clear session on app restart
    await _clearSessionOnRestart();
    await loadUserFromStorage();
  }

  // Clear session on app restart
  Future<void> _clearSessionOnRestart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final appRestartFlag = prefs.getBool(_appRestartKey);
      
      // If app was restarted (flag not set), clear session
      if (appRestartFlag == null || appRestartFlag == false) {
        await prefs.remove(AppConstants.userTokenKey);
        await prefs.remove(AppConstants.userDataKey);
        await prefs.remove(AppConstants.userRoleKey);
        await prefs.remove(_sessionStartKey);
        _currentUser.value = null;
        _isLoggedIn.value = false;
      }
      
      // Set flag to indicate app is running (not restarted)
      await prefs.setBool(_appRestartKey, true);
    } catch (e) {
      print('Error clearing session on restart: $e');
    }
  }
  
  // Load user from storage
  Future<void> loadUserFromStorage() async {
    _isLoading.value = true;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.userTokenKey);
      final userDataStr = prefs.getString(AppConstants.userDataKey);
      final sessionStartStr = prefs.getString(_sessionStartKey);
      
      if (token != null && userDataStr != null) {
        // Check if session has expired (30 minutes)
        if (sessionStartStr != null) {
          final sessionStart = DateTime.parse(sessionStartStr);
          final now = DateTime.now();
          final sessionDuration = now.difference(sessionStart);
          
          if (sessionDuration.inMinutes >= _sessionTimeoutMinutes) {
            // Session expired, logout
            await logout();
            return;
          }
          
          // Start session timer for remaining time
          final remainingSeconds = (_sessionTimeoutMinutes * 60) - sessionDuration.inSeconds;
          if (remainingSeconds > 0) {
            _sessionTimer = Timer(Duration(seconds: remainingSeconds), () {
              logout();
            });
          } else {
            await logout();
            return;
          }
        } else {
          // No session start time, start fresh session
          await prefs.setString(_sessionStartKey, DateTime.now().toIso8601String());
          _startSessionTimer(0);
        }
        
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

  // Start session timer
  void _startSessionTimer(int minutesElapsed) {
    _sessionTimer?.cancel();
    final remainingMinutes = _sessionTimeoutMinutes - minutesElapsed;
    if (remainingMinutes > 0) {
      _sessionTimer = Timer(Duration(minutes: remainingMinutes), () {
        logout();
        Get.snackbar(
          'Session Expired',
          'You have been logged out due to inactivity',
          backgroundColor: NeonTheme.neonYellow,
          colorText: Colors.black,
          snackPosition: SnackPosition.TOP,
        );
      });
    } else {
      logout();
    }
  }
  
  // Login with email and password - EXACTLY matching web version
  Future<bool> login(String email, String password) async {
    _isLoading.value = true;
    
    try {
      print('🔐 Attempting login for: $email');
      
      // Match web version EXACTLY: POST to /auth/login with email, password, device_name
      final loginUrl = '${AppConstants.apiUrl}${AppConstants.loginEndpoint}';
      print('🔐 Calling backend: $loginUrl');
      
      final requestBody = {
        'email': email,
        'password': password,
        'device_name': 'flutter-mobile-app', // Match web's 'web-admin-panel'
      };
      
      print('🔐 Request body: ${jsonEncode(requestBody)}');
      
      final response = await http.post(
        Uri.parse(loginUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      ).timeout(AppConstants.apiTimeout);

      print('📡 Response status: ${response.statusCode}');
      print('📡 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📦 Response data: $data');
        
        // Match web version EXACTLY: access_token, refresh_token, user object
        final accessToken = data['access_token'];
        final refreshToken = data['refresh_token'];
        final userData = data['user']; // This is the nested user object
        
        if (accessToken == null) {
          print('❌ No access_token in response');
          print('   Available keys: ${data.keys.toList()}');
          Get.snackbar(
            'Login Failed',
            'No access token received from server',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return false;
        }
        
        if (userData == null || userData is! Map) {
          print('❌ No user object in response or invalid format');
          print('   userData type: ${userData.runtimeType}');
          print('   userData value: $userData');
          Get.snackbar(
            'Login Failed',
            'Invalid user data received from server',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return false;
        }
        
        print('✅ Token received: ${accessToken.substring(0, 20)}...');
        print('✅ User data from response: $userData');
        print('   User ID: ${userData['id']}');
        print('   User Email: ${userData['email']}');
        print('   User Name: ${userData['name']}');
        print('   User Role: ${userData['role']}');
        
        // Save tokens and user data - match web version
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.userTokenKey, accessToken);
        if (refreshToken != null) {
          await prefs.setString('refresh_token', refreshToken);
        }
        await prefs.setString(AppConstants.userDataKey, jsonEncode(userData));
        
        // Save session start time for 30-minute timeout
        await prefs.setString(_sessionStartKey, DateTime.now().toIso8601String());
        await prefs.setBool(_appRestartKey, true); // Mark app as running
        
        // Start session timer
        _startSessionTimer(0);
        
        // Verify data was saved
        final savedToken = prefs.getString(AppConstants.userTokenKey);
        final savedUserData = prefs.getString(AppConstants.userDataKey);
        print('💾 Saved token: ${savedToken != null ? savedToken.substring(0, 20) + "..." : "NULL"}');
        print('💾 Saved user data: ${savedUserData != null ? "EXISTS" : "NULL"}');
        
        // Parse user model from the nested user object - EXACTLY like web
        try {
          // The userData is already the user object from response.user
          // Convert to Map<String, dynamic> for type safety
          final userMap = Map<String, dynamic>.from(userData);
          _currentUser.value = UserModel.fromJson(userMap);
          _isLoggedIn.value = true;
          
          print('✅ Login successful!');
          print('   User ID: ${_currentUser.value?.id}');
          print('   User Name: ${_currentUser.value?.name}');
          print('   User Email: ${_currentUser.value?.email}');
          print('   User Role (raw): ${userData['role']}');
          print('   User Role (parsed): ${_currentUser.value?.role?.name}');
          
          if (_currentUser.value?.role == null) {
            print('❌ WARNING: User role is NULL after parsing!');
            print('   Raw role from API: ${userData['role']}');
            print('   Role type: ${userData['role'].runtimeType}');
          }
        } catch (e, stackTrace) {
          print('❌ Error parsing user data: $e');
          print('❌ Stack trace: $stackTrace');
          print('❌ User data that failed to parse: $userData');
          Get.snackbar(
            'Login Error',
            'Failed to parse user data: $e',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return false;
        }
        
        return true;
      } else {
        final errorBody = response.body;
        print('❌ Login failed with status ${response.statusCode}');
        print('❌ Error body: $errorBody');
        
        try {
          final error = jsonDecode(errorBody);
          final errorMessage = error['message'] ?? error['detail'] ?? 'Invalid credentials';
          print('❌ Error message: $errorMessage');
          Get.snackbar(
            'Login Failed',
            errorMessage,
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        } catch (e) {
          Get.snackbar(
            'Login Failed',
            'Server error: ${response.statusCode}',
            snackPosition: SnackPosition.TOP,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
        return false;
      }
    } catch (e, stackTrace) {
      print('❌ Exception during login: $e');
      print('❌ Stack trace: $stackTrace');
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
      // Cancel session timer
      _sessionTimer?.cancel();
      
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
      await prefs.remove(_sessionStartKey);
      await prefs.remove(_appRestartKey); // Clear restart flag so session is cleared on next restart
      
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
      case UserRole.superadmin:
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
      case UserRole.hrm:
        return _mockUsers.where((user) => user.role == UserRole.member).toList();
    }
  }
}
