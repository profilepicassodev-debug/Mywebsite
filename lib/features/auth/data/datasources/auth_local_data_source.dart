import 'package:shared_preferences/shared_preferences.dart';
import 'package:thexl_gym_app/core/constants/app_constants.dart';
import 'package:thexl_gym_app/core/error/exceptions.dart';
import 'package:thexl_gym_app/features/auth/data/models/auth_response_model.dart';
import 'package:thexl_gym_app/features/auth/data/models/auth_user_model.dart';

abstract class AuthLocalDataSource {
  Future<void> cacheAuthData(AuthResponseModel authResponse);
  Future<AuthResponseModel?> getCachedAuthData();
  Future<void> clearAuthData();
  Future<void> cacheUserData(AuthUserModel user);
  Future<AuthUserModel?> getCachedUserData();
  Future<void> clearUserData();
  Future<void> setBiometricAuthEnabled(bool enabled);
  Future<bool> isBiometricAuthEnabled();
  Future<void> cacheBiometricCredentials({
    required String email,
    required String password,
  });
  Future<Map<String, String>?> getBiometricCredentials();
  Future<void> clearBiometricCredentials();
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String _authDataKey = 'cached_auth_data';
  static const String _userDataKey = 'cached_user_data';
  static const String _biometricEnabledKey = 'biometric_auth_enabled';
  static const String _biometricEmailKey = 'biometric_auth_email';
  static const String _biometricPasswordKey = 'biometric_auth_password';

  AuthLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheAuthData(AuthResponseModel authResponse) async {
    try {
      await sharedPreferences.setString(
        _authDataKey,
        authResponse.toJson().toString(),
      );
    } catch (e) {
      throw CacheException(message: 'Failed to cache auth data');
    }
  }

  @override
  Future<AuthResponseModel?> getCachedAuthData() async {
    try {
      final jsonString = sharedPreferences.getString(_authDataKey);
      if (jsonString != null) {
        return AuthResponseModel.fromJson(jsonDecode(jsonString));
      }
      return null;
    } catch (e) {
      throw CacheException(message: 'Failed to get cached auth data');
    }
  }

  @override
  Future<void> clearAuthData() async {
    try {
      await sharedPreferences.remove(_authDataKey);
    } catch (e) {
      throw CacheException(message: 'Failed to clear auth data');
    }
  }

  @override
  Future<void> cacheUserData(AuthUserModel user) async {
    try {
      await sharedPreferences.setString(
        _userDataKey,
        user.toJson().toString(),
      );
    } catch (e) {
      throw CacheException(message: 'Failed to cache user data');
    }
  }

  @override
  Future<AuthUserModel?> getCachedUserData() async {
    try {
      final jsonString = sharedPreferences.getString(_userDataKey);
      if (jsonString != null) {
        return AuthUserModel.fromJson(jsonDecode(jsonString));
      }
      return null;
    } catch (e) {
      throw CacheException(message: 'Failed to get cached user data');
    }
  }

  @override
  Future<void> clearUserData() async {
    try {
      await sharedPreferences.remove(_userDataKey);
    } catch (e) {
      throw CacheException(message: 'Failed to clear user data');
    }
  }

  @override
  Future<void> setBiometricAuthEnabled(bool enabled) async {
    try {
      await sharedPreferences.setBool(_biometricEnabledKey, enabled);
    } catch (e) {
      throw CacheException(message: 'Failed to set biometric auth preference');
    }
  }

  @override
  Future<bool> isBiometricAuthEnabled() async {
    try {
      return sharedPreferences.getBool(_biometricEnabledKey) ?? false;
    } catch (e) {
      throw CacheException(message: 'Failed to get biometric auth preference');
    }
  }

  @override
  Future<void> cacheBiometricCredentials({
    required String email,
    required String password,
  }) async {
    try {
      // In a real app, use Flutter Secure Storage or similar for sensitive data
      await sharedPreferences.setString(_biometricEmailKey, email);
      await sharedPreferences.setString(_biometricPasswordKey, password);
    } catch (e) {
      throw CacheException(message: 'Failed to cache biometric credentials');
    }
  }

  @override
  Future<Map<String, String>?> getBiometricCredentials() async {
    try {
      final email = sharedPreferences.getString(_biometricEmailKey);
      final password = sharedPreferences.getString(_biometricPasswordKey);
      
      if (email != null && password != null) {
        return {'email': email, 'password': password};
      }
      return null;
    } catch (e) {
      throw CacheException(message: 'Failed to get biometric credentials');
    }
  }

  @override
  Future<void> clearBiometricCredentials() async {
    try {
      await sharedPreferences.remove(_biometricEmailKey);
      await sharedPreferences.remove(_biometricPasswordKey);
    } catch (e) {
      throw CacheException(message: 'Failed to clear biometric credentials');
    }
  }
}
