import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../models/user_model.dart';
import '../services/mpin_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  String? _accessToken;
  String? _refreshToken;
  DateTime? _tokenExpiry;
  bool _isLoading = false;
  String _errorMessage = '';
  String? _userRole;
  Timer? _authTimer;
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _isBiometricAvailable = false;
  bool _isBiometricEnabled = false;
  SharedPreferences? _prefs;

  // Getters
  bool get isAuthenticated => _accessToken != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get userRole => _userRole;
  UserModel? get user => _user;
  bool get isBiometricAvailable => _isBiometricAvailable;
  bool get isBiometricEnabled => _isBiometricEnabled;
  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  DateTime? get tokenExpiry => _tokenExpiry;

  // Initialize auth state
  Future<void> initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      _prefs ??= await SharedPreferences.getInstance();
      _accessToken = _prefs!.getString('auth_token');
      _refreshToken = _prefs!.getString('refresh_token');
      _userRole = _prefs!.getString('user_role');
      _isBiometricEnabled = _prefs!.getBool('biometric_enabled') ?? false;

      final expiry = _prefs!.getString('token_expiry');
      if (expiry != null) {
        _tokenExpiry = DateTime.parse(expiry);
      }

      final userData = _prefs!.getString('user_data');
      if (userData != null) {
        _user = UserModel.fromJson(json.decode(userData));
      }

      // Check if token is expired
      if (_tokenExpiry?.isBefore(DateTime.now()) ?? true) {
        // Try to refresh token
        if (_refreshToken != null) {
          await refreshAccessToken();
        } else {
          await _clearAuthData();
        }
      }

      // Check biometric availability
      await _checkBiometricAvailability();
    } catch (e) {
      _errorMessage = 'Failed to initialize authentication';
      debugPrint('Auth initialization error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Check biometric availability
  Future<void> _checkBiometricAvailability() async {
    try {
      _isBiometricAvailable = await _localAuth.canCheckBiometrics;
      if (_isBiometricAvailable) {
        _isBiometricAvailable = (await _localAuth.getAvailableBiometrics()).isNotEmpty;
      }
    } catch (e) {
      debugPrint('Error checking biometrics: $e');
      _isBiometricAvailable = false;
    }
  }

  // Save auth data to shared preferences
  Future<void> _saveAuthData() async {
    _prefs ??= await SharedPreferences.getInstance();
    if (_accessToken != null) {
      // Save with both keys for compatibility
      await _prefs!.setString('auth_token', _accessToken!);
      await _prefs!.setString(AppConstants.userTokenKey, _accessToken!); // For AuthController
    }
    if (_refreshToken != null) {
      await _prefs!.setString('refresh_token', _refreshToken!);
    }
    if (_user != null) {
      final userJson = json.encode(_user!.toJson());
      // Save with both keys for compatibility
      await _prefs!.setString('user_data', userJson);
      await _prefs!.setString(AppConstants.userDataKey, userJson); // For AuthController
    }
    if (_userRole != null) {
      await _prefs!.setString('user_role', _userRole!);
      await _prefs!.setString(AppConstants.userRoleKey, _userRole!); // For AuthController
    }
    if (_tokenExpiry != null) {
      await _prefs!.setString('token_expiry', _tokenExpiry!.toIso8601String());
    }
    await _prefs!.setBool('biometric_enabled', _isBiometricEnabled);
  }

  // Clear auth data from shared preferences
  Future<void> _clearAuthData() async {
    if (_prefs == null) return;
    await _prefs!.remove('auth_token');
    await _prefs!.remove('refresh_token');
    await _prefs!.remove('user_data');
    await _prefs!.remove('user_role');
    await _prefs!.remove('token_expiry');
    await _prefs!.remove('biometric_enabled');

    _accessToken = null;
    _refreshToken = null;
    _user = null;
    _userRole = null;
    _tokenExpiry = null;
    _isBiometricEnabled = false;
    _authTimer?.cancel();
  }

  // Initialize auth timer
  void _setAuthTimer() {
    _authTimer?.cancel();
    if (_tokenExpiry == null) return;

    final timeUntilExpiry = _tokenExpiry!.difference(DateTime.now());

    if (timeUntilExpiry.inSeconds > 0) {
      _authTimer = Timer(timeUntilExpiry, () {
        logout();
      });
    } else {
      logout();
    }
  }

  // Auto login if token exists
  Future<bool> tryAutoLogin() async {
    if (_accessToken == null || _tokenExpiry == null) {
      return false;
    }

    // Check if token is expired
    if (_tokenExpiry!.isBefore(DateTime.now())) {
      // Try to refresh token
      if (_refreshToken != null) {
        final refreshed = await refreshAccessToken();
        if (!refreshed) {
          await logout();
          return false;
        }
      } else {
        await logout();
        return false;
      }
    }

    _setAuthTimer();
    notifyListeners();
    return true;
  }

  // Login with email and password
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.apiUrl}/auth/login'),
        body: json.encode({
          'email': email,
          'password': password,
          'device_name': Platform.isIOS ? 'iOS' : 'Android',
        }),
        headers: {'Content-Type': 'application/json'},
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        _accessToken = responseData['access_token'];
        _refreshToken = responseData['refresh_token'];
        _tokenExpiry = DateTime.now().add(
          Duration(seconds: responseData['expires_in'] ?? 900),
        );

        // Extract user data from response
        if (responseData['user'] != null) {
          _user = UserModel.fromJson(responseData['user']);
          _userRole = _user?.role.toString();
        } else {
          // If no user in response, try to extract from root
          _user = UserModel.fromJson(responseData);
          _userRole = _user?.role.toString();
        }

        // Save auth data (uses 'auth_token' key for AuthProvider)
        await _saveAuthData();
        
        // Also save in format AuthController expects (uses 'user_token' key)
        _prefs ??= await SharedPreferences.getInstance();
        if (_accessToken != null) {
          await _prefs!.setString(AppConstants.userTokenKey, _accessToken!);
        }
        if (_user != null) {
          await _prefs!.setString(AppConstants.userDataKey, json.encode(_user!.toJson()));
        }
        if (_userRole != null) {
          await _prefs!.setString(AppConstants.userRoleKey, _userRole!);
        }

        // Set up auto-logout and token refresh
        _setAuthTimer();

        _isLoading = false;
        notifyListeners();
        
        return {
          'success': true,
          'requires_mpin_setup': responseData['requires_mpin_setup'] ?? false,
        };
      } else {
        _errorMessage = responseData['message'] ?? 'Login failed';
        _isLoading = false;
        notifyListeners();
        return {'success': false, 'message': _errorMessage};
      }
    } catch (e) {
      _errorMessage = 'Failed to connect to the server: $e';
      _isLoading = false;
      notifyListeners();
      return {'success': false, 'message': _errorMessage};
    }
  }

  // Login with MPIN
  Future<bool> loginWithMPIN(String mpin) async {
    if (_accessToken == null) {
      _errorMessage = 'Please login with email and password first';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final result = await MPINService.verifyMPIN(mpin, _accessToken!);
      
      if (result != null && result['success'] == true) {
        _accessToken = result['access_token'];
        _refreshToken = result['refresh_token'];
        _tokenExpiry = DateTime.now().add(
          Duration(seconds: result['expires_in'] ?? 900),
        );

        await _saveAuthData();
        _setAuthTimer();

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Invalid MPIN';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'MPIN verification failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Login with Biometric
  Future<bool> loginWithBiometric() async {
    if (!_isBiometricAvailable) {
      _errorMessage = 'Biometric authentication not available';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Authenticate to login',
        options: AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (authenticated) {
        // After biometric success, check if MPIN is set up
        final mpinStatus = await MPINService.checkMPINStatus(_accessToken ?? '');
        
        if (mpinStatus != null && mpinStatus['has_mpin'] == true) {
          // If MPIN is set up, we still need to verify it or use stored credentials
          // For now, we'll use the existing access token if valid
          if (_accessToken != null && _tokenExpiry != null && _tokenExpiry!.isAfter(DateTime.now())) {
            _isLoading = false;
            notifyListeners();
            return true;
          }
        }
        
        _errorMessage = 'Please set up MPIN first';
        _isLoading = false;
        notifyListeners();
        return false;
      } else {
        _errorMessage = 'Biometric authentication failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Biometric authentication error: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Setup MPIN
  Future<bool> setupMPIN(String mpin) async {
    if (_accessToken == null) {
      _errorMessage = 'Please login first';
      notifyListeners();
      return false;
    }

    if (mpin.length < 4 || mpin.length > 6 || !mpin.contains(RegExp(r'^\d+$'))) {
      _errorMessage = 'MPIN must be 4-6 digits';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final success = await MPINService.setupMPIN(mpin, _accessToken!);
      
      if (success) {
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Failed to setup MPIN';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'MPIN setup failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Enable biometric authentication
  Future<bool> enableBiometric() async {
    if (!_isBiometricAvailable) {
      _errorMessage = 'Biometric authentication not available';
      notifyListeners();
      return false;
    }

    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Enable biometric authentication for faster login',
        options: AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (authenticated) {
        _isBiometricEnabled = true;
        _prefs ??= await SharedPreferences.getInstance();
        await _prefs!.setBool('biometric_enabled', true);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to enable biometric: $e';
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
        _accessToken = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
        _userRole = role.toString();
        _tokenExpiry = DateTime.now().add(const Duration(hours: 24));

        // Save to shared preferences
        _prefs ??= await SharedPreferences.getInstance();
        await _prefs!.setString(AppConstants.userTokenKey, _accessToken!);
        await _prefs!.setString(AppConstants.userRoleKey, _userRole!);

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
    try {
      // Revoke token on the server if available
      if (_accessToken != null) {
        try {
          await http.post(
            Uri.parse('${AppConstants.apiUrl}/auth/logout'),
            headers: {
              'Authorization': 'Bearer $_accessToken',
              'Content-Type': 'application/json',
            },
          );
        } catch (e) {
          debugPrint('Error during logout API call: $e');
        }
      }
    } catch (e) {
      debugPrint('Error during logout: $e');
    } finally {
      await _clearAuthData();
      await MPINService.clearMPINStatus();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  // Update user data
  Future<void> updateUserData(UserModel user) async {
    _user = user;
    await _saveAuthData();
    notifyListeners();
  }

  // Refresh token
  Future<bool> refreshAccessToken() async {
    if (_refreshToken == null) {
      return false;
    }

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.apiUrl}/auth/refresh'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'refresh_token': _refreshToken,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        _accessToken = responseData['access_token'];
        _refreshToken = responseData['refresh_token'];
        _tokenExpiry = DateTime.now().add(
          Duration(seconds: responseData['expires_in'] ?? 900),
        );
        
        await _saveAuthData();
        _setAuthTimer();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Token refresh failed: $e');
      return false;
    }
  }

  @override
  void dispose() {
    _authTimer?.cancel();
    super.dispose();
  }
}
