import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class AuthProvider extends ChangeNotifier {
  bool _isAuthenticated = false;
  String _userToken = '';
  String _userRole = '';
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters
  bool get isAuthenticated => _isAuthenticated;
  String get userToken => _userToken;
  String get userRole => _userRole;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // Initialize auth state
  Future<void> initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.userTokenKey);
      final role = prefs.getString(AppConstants.userRoleKey);

      if (token != null && role != null) {
        _userToken = token;
        _userRole = role;
        _isAuthenticated = true;
      }
    } catch (e) {
      _errorMessage = 'Failed to initialize authentication';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
    required String role,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // Mock authentication logic
      if (email.isNotEmpty && password.isNotEmpty) {
        _userToken = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
        _userRole = role;
        _isAuthenticated = true;

        // Save to shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.userTokenKey, _userToken);
        await prefs.setString(AppConstants.userRoleKey, _userRole);

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Please enter valid credentials';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Login failed. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // Mock registration logic
      if (name.isNotEmpty && email.isNotEmpty && password.isNotEmpty) {
        _userToken = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
        _userRole = role;
        _isAuthenticated = true;

        // Save to shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.userTokenKey, _userToken);
        await prefs.setString(AppConstants.userRoleKey, _userRole);

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Please fill all required fields';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Registration failed. Please try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Clear shared preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.userTokenKey);
      await prefs.remove(AppConstants.userRoleKey);
      await prefs.remove(AppConstants.userDataKey);

      // Reset state
      _isAuthenticated = false;
      _userToken = '';
      _userRole = '';
      _errorMessage = '';
    } catch (e) {
      _errorMessage = 'Logout failed';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  // Update user role
  void updateUserRole(String role) {
    _userRole = role;
    notifyListeners();
  }
}
