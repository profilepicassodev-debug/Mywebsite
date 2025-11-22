import 'dart:math';
import 'package:collection/collection.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thexl_gym/features/booking/data/models/class_model.dart';

class ContentBasedService {
  static const String _prefsKey = 'cb_user_preferences';
  final Random _random = Random();
  
  // In-memory cache for item features
  final Map<String, Map<String, double>> _itemFeatures = {};
  
  // In-memory cache for user profiles
  final Map<String, Map<String, double>> _userProfiles = {};
  
  // Cache TTL (2 hours)
  static const Duration _cacheTtl = Duration(hours: 2);
  DateTime _lastCacheUpdate = DateTime.now().subtract(_cacheTtl);
  
  // Feature extractors for different item types
  final Map<String, FeatureExtractor> _featureExtractors = {
    'class': _extractClassFeatures,
    'instructor': _extractInstructorFeatures,
    'workout': _extractWorkoutFeatures,
  };
  
  // Feature weights (can be adjusted based on importance)
  final Map<String, double> _featureWeights = {
    'category': 1.5,
    'instructor': 1.2,
    'difficulty': 1.0,
    'duration': 0.8,
    'time_of_day': 0.7,
    'equipment': 0.5,
  };
  
  // Initialize the service
  Future<void> initialize() async {
    await _loadCachedData();
    
    // Refresh cache if it's stale
    if (DateTime.now().difference(_lastCacheUpdate) > _cacheTtl) {
      await _refreshCache();
    }
  }
  
  // Get content-based recommendations
  Future<List<String>> getRecommendations({
    required String userId,
    List<GymClass>? recentInteractions,
    int limit = 5,
    List<String>? exclude,
  }) async {
    try {
      // Get or create user profile
      final userProfile = await _getUserProfile(userId, recentInteractions);
      
      // If no user profile yet, return empty
      if (userProfile.isEmpty) {
        return [];
      }
      
      // Get all items that match the user's preferences
      final candidateItems = _getCandidateItems(userId, exclude: exclude);
      
      if (candidateItems.isEmpty) {
        return [];
      }
      
      // Score each candidate item
      final scoredItems = candidateItems.map((itemId) {
        final itemFeatures = _getItemFeatures(itemId);
        final score = _calculateMatchScore(userProfile, itemFeatures);
        return _ScoredItem(itemId, score);
      }).toList();
      
      // Sort by score and take top N
      scoredItems.sort((a, b) => b.score.compareTo(a.score));
      
      return scoredItems
          .take(limit)
          .map((item) => item.id)
          .toList();
    } catch (e) {
      print('Error in content-based recommendations: $e');
      return [];
    }
  }
  
  // Update user profile based on interaction
  Future<void> recordInteraction({
    required String userId,
    required String itemId,
    required String interactionType,
    double weight = 1.0,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // Get item features
      final itemFeatures = _getItemFeatures(itemId);
      
      // Update user profile with interaction
      _updateUserProfile(userId, itemFeatures, weight);
      
      // Save updated profile
      await _saveCachedData();
    } catch (e) {
      print('Error recording interaction: $e');
    }
  }
  
  // Get similar items based on content
  List<String> getSimilarItems({
    required String itemId,
    int limit = 5,
    List<String>? exclude,
  }) {
    try {
      final targetFeatures = _getItemFeatures(itemId);
      
      if (targetFeatures.isEmpty) {
        return [];
      }
      
      // Get all items except the target and excluded ones
      final candidateItems = _itemFeatures.keys
          .where((id) => id != itemId && !(exclude?.contains(id) ?? false))
          .toList();
      
      if (candidateItems.isEmpty) {
        return [];
      }
      
      // Calculate similarity scores
      final scoredItems = candidateItems.map((itemId) {
        final features = _getItemFeatures(itemId);
        final score = _calculateSimilarity(targetFeatures, features);
        return _ScoredItem(itemId, score);
      }).toList();
      
      // Sort by score and take top N
      scoredItems.sort((a, b) => b.score.compareTo(a.score));
      
      return scoredItems
          .take(limit)
          .map((item) => item.id)
          .toList();
    } catch (e) {
      print('Error getting similar items: $e');
      return [];
    }
  }
  
  // Private methods
  
  // Get or create user profile
  Future<Map<String, double>> _getUserProfile(
    String userId, 
    List<GymClass>? recentInteractions,
  ) async {
    // Return cached profile if available
    if (_userProfiles.containsKey(userId)) {
      return _userProfiles[userId]!;
    }
    
    // Create a new profile based on recent interactions
    final profile = <String, double>{};
    
    if (recentInteractions != null && recentInteractions.isNotEmpty) {
      // Extract features from recent interactions
      for (final item in recentInteractions) {
        final itemFeatures = _extractFeatures(item);
        _updateProfile(profile, itemFeatures);
      }
      
      // Normalize the profile
      _normalizeProfile(profile);
      
      // Cache the profile
      _userProfiles[userId] = profile;
    }
    
    return profile;
  }
  
  // Get candidate items for recommendation
  List<String> _getCandidateItems(String userId, {List<String>? exclude}) {
    final excludeSet = exclude?.toSet() ?? <String>{};
    
    // In a real app, you might want to filter items based on availability,
    // user preferences, etc.
    return _itemFeatures.keys
        .where((id) => !excludeSet.contains(id))
        .toList();
  }
  
  // Get features for an item
  Map<String, double> _getItemFeatures(String itemId) {
    return _itemFeatures[itemId] ?? {};
  }
  
  // Calculate match score between user profile and item features
  double _calculateMatchScore(
    Map<String, double> userProfile,
    Map<String, double> itemFeatures,
  ) {
    if (userProfile.isEmpty || itemFeatures.isEmpty) {
      return 0.0;
    }
    
    double score = 0.0;
    double totalWeight = 0.0;
    
    // Calculate weighted score based on overlapping features
    for (final feature in userProfile.keys) {
      final userValue = userProfile[feature] ?? 0.0;
      final itemValue = itemFeatures[feature] ?? 0.0;
      final weight = _getFeatureWeight(feature);
      
      score += userValue * itemValue * weight;
      totalWeight += weight;
    }
    
    // Normalize the score
    return totalWeight > 0 ? score / totalWeight : 0.0;
  }
  
  // Calculate similarity between two feature vectors
  double _calculateSimilarity(
    Map<String, double> features1,
    Map<String, double> features2,
  ) {
    if (features1.isEmpty || features2.isEmpty) {
      return 0.0;
    }
    
    // Get all unique features
    final allFeatures = {...features1.keys, ...features2.keys};
    
    double dotProduct = 0.0;
    double norm1 = 0.0;
    double norm2 = 0.0;
    
    for (final feature in allFeatures) {
      final value1 = features1[feature] ?? 0.0;
      final value2 = features2[feature] ?? 0.0;
      final weight = _getFeatureWeight(feature);
      
      dotProduct += value1 * value2 * weight;
      norm1 += value1 * value1 * weight;
      norm2 += value2 * value2 * weight;
    }
    
    // Cosine similarity
    if (norm1 == 0 || norm2 == 0) {
      return 0.0;
    }
    
    return dotProduct / (sqrt(norm1) * sqrt(norm2));
  }
  
  // Update user profile with new interaction
  void _updateUserProfile(
    String userId, 
    Map<String, double> itemFeatures, 
    double weight,
  ) {
    final profile = _userProfiles.putIfAbsent(userId, () => {});
    
    // Update profile with new interaction
    for (final entry in itemFeatures.entries) {
      final feature = entry.key;
      final value = entry.value * weight;
      
      profile.update(
        feature,
        (existing) => (existing + value) / 2, // Moving average
        ifAbsent: () => value,
      );
    }
    
    // Normalize the profile
    _normalizeProfile(profile);
  }
  
  // Normalize profile to unit length
  void _normalizeProfile(Map<String, double> profile) {
    if (profile.isEmpty) return;
    
    // Calculate Euclidean norm
    double norm = 0.0;
    for (final value in profile.values) {
      norm += value * value;
    }
    norm = sqrt(norm);
    
    // Normalize if norm is not zero
    if (norm > 0) {
      for (final key in profile.keys.toList()) {
        profile[key] = profile[key]! / norm;
      }
    }
  }
  
  // Get weight for a feature
  double _getFeatureWeight(String feature) {
    // Try to find the most specific weight first
    for (final prefix in _featureWeights.keys) {
      if (feature.startsWith(prefix)) {
        return _featureWeights[prefix] ?? 1.0;
      }
    }
    
    // Default weight
    return 1.0;
  }
  
  // Extract features from a gym class
  Map<String, double> _extractFeatures(GymClass gymClass) {
    final features = <String, double>{};
    
    // Extract basic features
    features['category:${gymClass.category?.toLowerCase()}'] = 1.0;
    features['difficulty:${gymClass.difficultyLevel?.toLowerCase()}'] = 1.0;
    
    // Extract time-based features
    if (gymClass.startTime != null) {
      final hour = gymClass.startTime!.hour;
      final timeOfDay = _getTimeOfDay(hour);
      features['time_of_day:$timeOfDay'] = 1.0;
    }
    
    // Extract duration features
    if (gymClass.duration != null) {
      final duration = gymClass.duration!;
      features['duration:${_getDurationBucket(duration)}'] = 1.0;
    }
    
    // Extract instructor features
    if (gymClass.instructor != null) {
      features['instructor:${gymClass.instructor!.toLowerCase()}'] = 1.0;
    }
    
    // Extract equipment features
    if (gymClass.equipmentRequired != null && gymClass.equipmentRequired!.isNotEmpty) {
      for (final equipment in gymClass.equipmentRequired!) {
        features['equipment:${equipment.toLowerCase()}'] = 1.0;
      }
    }
    
    return features;
  }
  
  // Helper method to get time of day bucket
  String _getTimeOfDay(int hour) {
    if (hour < 5) return 'night';
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    if (hour < 21) return 'evening';
    return 'night';
  }
  
  // Helper method to get duration bucket
  String _getDurationBucket(Duration duration) {
    final minutes = duration.inMinutes;
    
    if (minutes <= 30) return 'short';
    if (minutes <= 60) return 'medium';
    return 'long';
  }
  
  // Cache management
  
  Future<void> _loadCachedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(_prefsKey);
      
      if (cachedData != null) {
        final data = jsonDecode(cachedData) as Map<String, dynamic>;
        
        // Only use cached data if it's not too old
        final lastUpdated = DateTime.parse(data['lastUpdated'] as String);
        if (DateTime.now().difference(lastUpdated) < _cacheTtl) {
          // Load item features
          final itemFeaturesData = data['itemFeatures'] as Map<String, dynamic>;
          _itemFeatures.clear();
          
          itemFeaturesData.forEach((itemId, featuresData) {
            _itemFeatures[itemId] = Map<String, double>.from(
              (featuresData as Map).map(
                (k, v) => MapEntry(k as String, (v as num).toDouble()),
              ),
            );
          });
          
          // Load user profiles
          final userProfilesData = data['userProfiles'] as Map<String, dynamic>;
          _userProfiles.clear();
          
          userProfilesData.forEach((userId, profileData) {
            _userProfiles[userId] = Map<String, double>.from(
              (profileData as Map).map(
                (k, v) => MapEntry(k as String, (v as num).toDouble()),
              ),
            );
          });
          
          _lastCacheUpdate = lastUpdated;
        }
      }
    } catch (e) {
      print('Error loading cached data: $e');
      // Clear invalid cache
      await _clearCache();
    }
  }
  
  Future<void> _saveCachedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Convert features to JSON-serializable format
      final itemFeaturesJson = _itemFeatures.map(
        (key, value) => MapEntry(key, value),
      );
      
      final userProfilesJson = _userProfiles.map(
        (key, value) => MapEntry(key, value),
      );
      
      final data = {
        'lastUpdated': DateTime.now().toIso8601String(),
        'itemFeatures': itemFeaturesJson,
        'userProfiles': userProfilesJson,
      };
      
      await prefs.setString(_prefsKey, jsonEncode(data));
      _lastCacheUpdate = DateTime.now();
    } catch (e) {
      print('Error saving cached data: $e');
    }
  }
  
  Future<void> _clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsKey);
      _itemFeatures.clear();
      _userProfiles.clear();
      _lastCacheUpdate = DateTime.now().subtract(_cacheTtl);
    } catch (e) {
      print('Error clearing cache: $e');
    }
  }
  
  Future<void> _refreshCache() async {
    try {
      // In a real app, you would fetch the latest item features and user profiles
      // from your backend and update the caches
      _lastCacheUpdate = DateTime.now();
      await _saveCachedData();
    } catch (e) {
      print('Error refreshing cache: $e');
    }
  }
  
  // Feature extractors
  
  static Map<String, double> _extractClassFeatures(GymClass gymClass) {
    final features = <String, double>{};
    
    // Basic features
    if (gymClass.name != null) {
      features['class_name:${gymClass.name!.toLowerCase()}'] = 1.0;
    }
    
    if (gymClass.category != null) {
      features['category:${gymClass.category!.toLowerCase()}'] = 1.0;
    }
    
    if (gymClass.difficultyLevel != null) {
      features['difficulty:${gymClass.difficultyLevel!.toLowerCase()}'] = 1.0;
    }
    
    // Time-based features
    if (gymClass.startTime != null) {
      final hour = gymClass.startTime!.hour;
      final timeOfDay = _getTimeOfDay(hour);
      features['time_of_day:$timeOfDay'] = 1.0;
      
      // Day of week
      if (gymClass.startTime!.weekday <= 5) {
        features['day_type:weekday'] = 1.0;
      } else {
        features['day_type:weekend'] = 1.0;
      }
    }
    
    // Duration
    if (gymClass.duration != null) {
      features['duration_minutes'] = gymClass.duration!.inMinutes.toDouble();
    }
    
    // Instructor
    if (gymClass.instructor != null) {
      features['instructor:${gymClass.instructor!.toLowerCase()}'] = 1.0;
    }
    
    // Equipment
    if (gymClass.equipmentRequired != null) {
      for (final equipment in gymClass.equipmentRequired!) {
        features['equipment:${equipment.toLowerCase()}'] = 1.0;
      }
    }
    
    return features;
  }
  
  static Map<String, double> _extractInstructorFeatures(GymClass gymClass) {
    final features = <String, double>{};
    
    if (gymClass.instructor != null) {
      features['instructor:${gymClass.instructor!.toLowerCase()}'] = 1.0;
      
      // Instructor's teaching style (could be extracted from instructor data)
      // This is a simplified example
      features['teaching_style:energetic'] = 0.8;
      features['teaching_style:detailed'] = 0.6;
    }
    
    return features;
  }
  
  static Map<String, double> _extractWorkoutFeatures(GymClass gymClass) {
    final features = <String, double>{};
    
    // Workout intensity
    if (gymClass.difficultyLevel != null) {
      switch (gymClass.difficultyLevel!.toLowerCase()) {
        case 'beginner':
          features['intensity:low'] = 1.0;
          break;
        case 'intermediate':
          features['intensity:medium'] = 1.0;
          break;
        case 'advanced':
          features['intensity:high'] = 1.0;
          break;
      }
    }
    
    // Workout type (could be extracted from class name or description)
    if (gymClass.name != null) {
      final name = gymClass.name!.toLowerCase();
      
      if (name.contains('yoga')) {
        features['workout_type:yoga'] = 1.0;
        features['impact:low'] = 0.9;
      } else if (name.contains('hiit') || name.contains('high intensity')) {
        features['workout_type:hiit'] = 1.0;
        features['impact:high'] = 1.0;
        features['cardio:high'] = 1.0;
      } else if (name.contains('strength') || name.contains('weight')) {
        features['workout_type:strength'] = 1.0;
        features['resistance:high'] = 1.0;
      } else if (name.contains('pilates')) {
        features['workout_type:mat'] = 1.0;
        features['core:high'] = 0.9;
      } else if (name.contains('cycle') || name.contains('spin')) {
        features['workout_type:cycling'] = 1.0;
        features['cardio:high'] = 1.0;
        features['lower_body:high'] = 0.9;
      }
    }
    
    return features;
  }
  
  static String _getTimeOfDay(int hour) {
    if (hour < 5) return 'night';
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    if (hour < 21) return 'evening';
    return 'night';
  }
}

// Typedef for feature extractor functions
typedef FeatureExtractor = Map<String, double> Function(GymClass gymClass);

// Helper class for scored items
class _ScoredItem {
  final String id;
  final double score;
  
  _ScoredItem(this.id, this.score);
}
