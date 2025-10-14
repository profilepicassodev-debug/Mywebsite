import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  static SharedPreferences? _prefs;
  static const String _userKey = 'current_user';
  static const String _authTokenKey = 'auth_token';
  static const String _settingsKey = 'app_settings';
  static const String _cacheKey = 'app_cache';
  static const String _offlineDataKey = 'offline_data';

  /// Initialize the storage service
  static Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Ensure prefs is initialized
  static Future<void> _ensureInitialized() async {
    if (_prefs == null) {
      await initialize();
    }
  }

  // User Data Management
  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    await _ensureInitialized();
    await _prefs!.setString(_userKey, jsonEncode(userData));
  }

  static Future<Map<String, dynamic>?> getUserData() async {
    await _ensureInitialized();
    final userDataString = _prefs!.getString(_userKey);
    if (userDataString != null) {
      return jsonDecode(userDataString) as Map<String, dynamic>;
    }
    return null;
  }

  static Future<void> clearUserData() async {
    await _ensureInitialized();
    await _prefs!.remove(_userKey);
  }

  // Authentication Token Management
  static Future<void> saveAuthToken(String token) async {
    await _ensureInitialized();
    await _prefs!.setString(_authTokenKey, token);
  }

  static Future<String?> getAuthToken() async {
    await _ensureInitialized();
    return _prefs!.getString(_authTokenKey);
  }

  static Future<void> clearAuthToken() async {
    await _ensureInitialized();
    await _prefs!.remove(_authTokenKey);
  }

  // App Settings Management
  static Future<void> saveSettings(Map<String, dynamic> settings) async {
    await _ensureInitialized();
    await _prefs!.setString(_settingsKey, jsonEncode(settings));
  }

  static Future<Map<String, dynamic>> getSettings() async {
    await _ensureInitialized();
    final settingsString = _prefs!.getString(_settingsKey);
    if (settingsString != null) {
      return jsonDecode(settingsString) as Map<String, dynamic>;
    }
    return _getDefaultSettings();
  }

  static Map<String, dynamic> _getDefaultSettings() {
    return {
      'notifications': true,
      'darkMode': false,
      'sound': true,
      'vibration': true,
      'language': 'en',
      'theme': 'light',
    };
  }

  // Cache Management
  static Future<void> saveToCache(String key, dynamic data) async {
    await _ensureInitialized();
    final cacheData = await getCacheData();
    cacheData[key] = {
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    await _prefs!.setString(_cacheKey, jsonEncode(cacheData));
  }

  static Future<dynamic> getFromCache(String key, {Duration? maxAge}) async {
    await _ensureInitialized();
    final cacheData = await getCacheData();
    final cachedItem = cacheData[key];
    
    if (cachedItem != null) {
      final timestamp = cachedItem['timestamp'] as int;
      final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
      
      if (maxAge != null && DateTime.now().difference(cacheTime) > maxAge) {
        // Cache expired, remove it
        await removeFromCache(key);
        return null;
      }
      
      return cachedItem['data'];
    }
    
    return null;
  }

  static Future<Map<String, dynamic>> getCacheData() async {
    await _ensureInitialized();
    final cacheString = _prefs!.getString(_cacheKey);
    if (cacheString != null) {
      return jsonDecode(cacheString) as Map<String, dynamic>;
    }
    return {};
  }

  static Future<void> removeFromCache(String key) async {
    await _ensureInitialized();
    final cacheData = await getCacheData();
    cacheData.remove(key);
    await _prefs!.setString(_cacheKey, jsonEncode(cacheData));
  }

  static Future<void> clearCache() async {
    await _ensureInitialized();
    await _prefs!.remove(_cacheKey);
  }

  // Offline Data Management
  static Future<void> saveOfflineData(String key, dynamic data) async {
    await _ensureInitialized();
    final offlineData = await getOfflineData();
    offlineData[key] = {
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    await _prefs!.setString(_offlineDataKey, jsonEncode(offlineData));
  }

  static Future<dynamic> getOfflineDataByKey(String key) async {
    await _ensureInitialized();
    final offlineData = await getOfflineData();
    return offlineData[key]?['data'];
  }

  static Future<Map<String, dynamic>> getOfflineData() async {
    await _ensureInitialized();
    final offlineDataString = _prefs!.getString(_offlineDataKey);
    if (offlineDataString != null) {
      return jsonDecode(offlineDataString) as Map<String, dynamic>;
    }
    return {};
  }

  static Future<void> clearOfflineData() async {
    await _ensureInitialized();
    await _prefs!.remove(_offlineDataKey);
  }

  // Generic Key-Value Storage
  static Future<void> setString(String key, String value) async {
    await _ensureInitialized();
    await _prefs!.setString(key, value);
  }

  static Future<String?> getString(String key) async {
    await _ensureInitialized();
    return _prefs!.getString(key);
  }

  static Future<void> setInt(String key, int value) async {
    await _ensureInitialized();
    await _prefs!.setInt(key, value);
  }

  static Future<int?> getInt(String key) async {
    await _ensureInitialized();
    return _prefs!.getInt(key);
  }

  static Future<void> setBool(String key, bool value) async {
    await _ensureInitialized();
    await _prefs!.setBool(key, value);
  }

  static Future<bool?> getBool(String key) async {
    await _ensureInitialized();
    return _prefs!.getBool(key);
  }

  static Future<void> setDouble(String key, double value) async {
    await _ensureInitialized();
    await _prefs!.setDouble(key, value);
  }

  static Future<double?> getDouble(String key) async {
    await _ensureInitialized();
    return _prefs!.getDouble(key);
  }

  static Future<void> setStringList(String key, List<String> value) async {
    await _ensureInitialized();
    await _prefs!.setStringList(key, value);
  }

  static Future<List<String>?> getStringList(String key) async {
    await _ensureInitialized();
    return _prefs!.getStringList(key);
  }

  // Remove specific key
  static Future<void> remove(String key) async {
    await _ensureInitialized();
    await _prefs!.remove(key);
  }

  // Clear all data
  static Future<void> clearAll() async {
    await _ensureInitialized();
    await _prefs!.clear();
  }

  // Check if key exists
  static Future<bool> containsKey(String key) async {
    await _ensureInitialized();
    return _prefs!.containsKey(key);
  }

  // Get all keys
  static Future<Set<String>> getAllKeys() async {
    await _ensureInitialized();
    return _prefs!.getKeys();
  }

  // Cache specific data types
  static Future<void> cacheMembers(List<dynamic> members) async {
    await saveToCache('members', members);
  }

  static Future<List<dynamic>?> getCachedMembers() async {
    return await getFromCache('members', maxAge: const Duration(hours: 1));
  }

  static Future<void> cacheWorkouts(List<dynamic> workouts) async {
    await saveToCache('workouts', workouts);
  }

  static Future<List<dynamic>?> getCachedWorkouts() async {
    return await getFromCache('workouts', maxAge: const Duration(minutes: 30));
  }

  static Future<void> cacheDietPlans(List<dynamic> dietPlans) async {
    await saveToCache('diet_plans', dietPlans);
  }

  static Future<List<dynamic>?> getCachedDietPlans() async {
    return await getFromCache('diet_plans', maxAge: const Duration(hours: 2));
  }

  static Future<void> cacheNotifications(List<dynamic> notifications) async {
    await saveToCache('notifications', notifications);
  }

  static Future<List<dynamic>?> getCachedNotifications() async {
    return await getFromCache('notifications', maxAge: const Duration(minutes: 15));
  }

  // Offline sync management
  static Future<void> markForSync(String dataType, String dataId) async {
    await _ensureInitialized();
    final syncQueue = await getStringList('sync_queue') ?? [];
    final syncItem = '$dataType:$dataId';
    if (!syncQueue.contains(syncItem)) {
      syncQueue.add(syncItem);
      await setStringList('sync_queue', syncQueue);
    }
  }

  static Future<List<String>> getSyncQueue() async {
    return await getStringList('sync_queue') ?? [];
  }

  static Future<void> removeFromSyncQueue(String dataType, String dataId) async {
    final syncQueue = await getSyncQueue();
    final syncItem = '$dataType:$dataId';
    syncQueue.remove(syncItem);
    await setStringList('sync_queue', syncQueue);
  }

  static Future<void> clearSyncQueue() async {
    await setStringList('sync_queue', []);
  }

  // App state management
  static Future<void> saveAppState(Map<String, dynamic> state) async {
    await saveToCache('app_state', state);
  }

  static Future<Map<String, dynamic>?> getAppState() async {
    return await getFromCache('app_state');
  }

  // User preferences
  static Future<void> saveUserPreference(String key, dynamic value) async {
    await _ensureInitialized();
    final preferences = await getString('user_preferences');
    Map<String, dynamic> prefs = {};
    
    if (preferences != null) {
      prefs = jsonDecode(preferences) as Map<String, dynamic>;
    }
    
    prefs[key] = value;
    await setString('user_preferences', jsonEncode(prefs));
  }

  static Future<dynamic> getUserPreference(String key) async {
    await _ensureInitialized();
    final preferences = await getString('user_preferences');
    
    if (preferences != null) {
      final prefs = jsonDecode(preferences) as Map<String, dynamic>;
      return prefs[key];
    }
    
    return null;
  }

  // Debug methods
  static Future<void> printAllData() async {
    if (kDebugMode) {
      await _ensureInitialized();
      final keys = await getAllKeys();
      print('=== Storage Service Debug ===');
      for (String key in keys) {
        final value = _prefs!.get(key);
        print('$key: $value');
      }
      print('=== End Debug ===');
    }
  }

  static Future<int> getStorageSize() async {
    await _ensureInitialized();
    final keys = await getAllKeys();
    int totalSize = 0;
    
    for (String key in keys) {
      final value = _prefs!.get(key);
      if (value is String) {
        totalSize += value.length;
      }
    }
    
    return totalSize;
  }
}
