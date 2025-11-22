import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CollaborativeFilteringService {
  static const String _prefsKey = 'cf_user_data';
  final String _apiBaseUrl;
  final Map<String, dynamic> _localUserData = {};
  final Map<String, dynamic> _itemSimilarityCache = {};
  final Random _random = Random();
  
  // In-memory cache for user-item interactions
  final Map<String, Map<String, double>> _userItemInteractions = {};
  
  // In-memory cache for item similarities
  final Map<String, Map<String, double>> _itemSimilarities = {};
  
  // Cache TTL (1 hour)
  static const Duration _cacheTtl = Duration(hours: 1);
  DateTime _lastCacheUpdate = DateTime.now().subtract(_cacheTtl);
  
  // Fallback recommendations when CF is not available
  final List<String> _fallbackRecommendations = [
    'Yoga', 'HIIT', 'Zumba', 'Pilates', 'Cycling', 'Strength Training',
    'Boxing', 'Dance', 'Meditation', 'Cardio', 'CrossFit', 'Spinning'
  ];

  CollaborativeFilteringService({String? apiBaseUrl}) 
      : _apiBaseUrl = apiBaseUrl ?? 'https://api.thexlgym.com/v1/recommendations';

  // Initialize the service and load cached data
  Future<void> initialize() async {
    await _loadCachedData();
    
    // Refresh cache if it's stale
    if (DateTime.now().difference(_lastCacheUpdate) > _cacheTtl) {
      await _refreshCache();
    }
  }

  // Get personalized recommendations for a user
  Future<List<String>> getPersonalizedRecommendations({
    required String userId,
    int limit = 5,
    List<String>? exclude,
  }) async {
    try {
      // Try to get online recommendations first
      final onlineRecs = await _getOnlineRecommendations(userId, limit: limit, exclude: exclude);
      if (onlineRecs.isNotEmpty) return onlineRecs;
      
      // Fall back to local collaborative filtering
      final localRecs = await _getLocalRecommendations(userId, limit: limit, exclude: exclude);
      if (localRecs.isNotEmpty) return localRecs;
      
      // Fall back to content-based recommendations
      final contentRecs = await _getContentBasedRecommendations(userId, limit: limit, exclude: exclude);
      if (contentRecs.isNotEmpty) return contentRecs;
      
      // Final fallback to generic recommendations
      return _getFallbackRecommendations(limit: limit, exclude: exclude);
    } catch (e) {
      print('Error getting recommendations: $e');
      return _getFallbackRecommendations(limit: limit, exclude: exclude);
    }
  }

  // Record a user interaction with an item
  Future<void> recordInteraction({
    required String userId,
    required String itemId,
    required String interactionType, // 'view', 'book', 'save', 'like', etc.
    double weight = 1.0, // Weight of this interaction (1.0 for normal, higher for more important interactions)
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // Update local cache
      _userItemInteractions.putIfAbsent(userId, () => {});
      _userItemInteractions[userId]![itemId] = weight;
      
      // Update last interaction time
      _localUserData['lastInteraction'] = DateTime.now().toIso8601String();
      
      // Schedule a background sync with the server
      _scheduleSyncWithServer();
      
      // In a real app, you would also send this to your backend
      await _sendInteractionToServer(
        userId: userId,
        itemId: itemId,
        interactionType: interactionType,
        weight: weight,
        metadata: metadata,
      );
      
      // Update cache
      await _saveCachedData();
    } catch (e) {
      print('Error recording interaction: $e');
      // Continue with local updates even if server update fails
    }
  }

  // Get similar items based on an item
  Future<List<String>> getSimilarItems({
    required String itemId,
    int limit = 5,
    List<String>? exclude,
  }) async {
    try {
      // Check cache first
      if (_itemSimilarityCache.containsKey(itemId)) {
        final similar = _itemSimilarityCache[itemId] as List;
        return similar.cast<String>().take(limit).toList();
      }
      
      // Try to get from API
      final response = await http.get(
        Uri.parse('$_apiBaseUrl/items/$itemId/similar?limit=${limit + (exclude?.length ?? 0)}'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final similarItems = List<String>.from(data['similar_items'] ?? []);
        
        // Cache the result
        _itemSimilarityCache[itemId] = similarItems;
        
        // Filter out excluded items
        return similarItems
            .where((item) => !(exclude?.contains(item) ?? false))
            .take(limit)
            .toList();
      }
      
      // Fallback to local similarity if available
      return _getLocalSimilarItems(itemId, limit: limit, exclude: exclude);
    } catch (e) {
      print('Error getting similar items: $e');
      return [];
    }
  }

  // Get recommendations for similar users
  Future<List<String>> getSimilarUsersRecommendations({
    required String userId,
    int limit = 5,
    List<String>? exclude,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$_apiBaseUrl/users/$userId/similar?limit=$limit'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final recommendations = List<String>.from(data['recommendations'] ?? []);
        
        return recommendations
            .where((item) => !(exclude?.contains(item) ?? false))
            .take(limit)
            .toList();
      }
      
      return [];
    } catch (e) {
      print('Error getting similar users recommendations: $e');
      return [];
    }
  }

  // Private methods
  
  Future<List<String>> _getOnlineRecommendations(
    String userId, {
    int limit = 5,
    List<String>? exclude,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$_apiBaseUrl/users/$userId/recommendations?limit=$limit'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final recommendations = List<String>.from(data['recommendations'] ?? []);
        
        return recommendations
            .where((item) => !(exclude?.contains(item) ?? false))
            .take(limit)
            .toList();
      }
      
      return [];
    } catch (e) {
      print('Error getting online recommendations: $e');
      return [];
    }
  }
  
  Future<List<String>> _getLocalRecommendations(
    String userId, {
    int limit = 5,
    List<String>? exclude,
  }) async {
    // Simple user-based collaborative filtering implementation
    final userInteractions = _userItemInteractions[userId] ?? {};
    
    if (userInteractions.isEmpty) return [];
    
    // Find similar users (in a real app, this would be more sophisticated)
    final similarUsers = _findSimilarUsers(userId, k: 5);
    
    // Get items liked by similar users
    final recommendations = <String, double>{};
    
    for (final similarUserId in similarUsers.keys) {
      final similarity = similarUsers[similarUserId]!;
      final similarUserInteractions = _userItemInteractions[similarUserId] ?? {};
      
      for (final entry in similarUserInteractions.entries) {
        final itemId = entry.key;
        final score = entry.value * similarity;
        
        // Skip items the user has already interacted with
        if (userInteractions.containsKey(itemId)) continue;
        
        // Skip excluded items
        if (exclude?.contains(itemId) ?? false) continue;
        
        recommendations.update(
          itemId,
          (value) => value + score,
          ifAbsent: () => score,
        );
      }
    }
    
    // Sort by score and take top N
    return recommendations.entries
        .toList()
        ..sort((a, b) => b.value.compareTo(a.value))
        .map((e) => e.key)
        .take(limit)
        .toList();
  }
  
  Future<List<String>> _getContentBasedRecommendations(
    String userId, {
    int limit = 5,
    List<String>? exclude,
  }) async {
    // In a real app, this would analyze item features and user preferences
    // For now, we'll just return a random sample of items the user hasn't interacted with
    
    final userInteractions = _userItemInteractions[userId]?.keys.toSet() ?? <String>{};
    final excludeSet = exclude?.toSet() ?? <String>{};
    
    final allItems = _getAllItems();
    final candidateItems = allItems
        .where((item) => !userInteractions.contains(item) && !excludeSet.contains(item))
        .toList();
    
    // Shuffle and take top N
    candidateItems.shuffle(_random);
    return candidateItems.take(limit).toList();
  }
  
  List<String> _getFallbackRecommendations({
    int limit = 5,
    List<String>? exclude,
  }) {
    final excludeSet = exclude?.toSet() ?? <String>{};
    return _fallbackRecommendations
        .where((item) => !excludeSet.contains(item))
        .take(limit)
        .toList();
  }
  
  Map<String, double> _findSimilarUsers(String userId, {int k = 5}) {
    // Simple cosine similarity between user interaction vectors
    final targetUserInteractions = _userItemInteractions[userId] ?? {};
    final similarUsers = <String, double>{};
    
    for (final otherUserId in _userItemInteractions.keys) {
      if (otherUserId == userId) continue;
      
      final otherUserInteractions = _userItemInteractions[otherUserId] ?? {};
      final similarity = _cosineSimilarity(
        targetUserInteractions,
        otherUserInteractions,
      );
      
      if (similarity > 0) {
        similarUsers[otherUserId] = similarity;
      }
    }
    
    // Return top K similar users
    return Map.fromEntries(
      similarUsers.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value))
        .take(k),
    );
  }
  
  double _cosineSimilarity(
    Map<String, double> vectorA,
    Map<String, double> vectorB,
  ) {
    if (vectorA.isEmpty || vectorB.isEmpty) return 0.0;
    
    // Get all unique items from both vectors
    final allItems = {...vectorA.keys, ...vectorB.keys};
    
    double dotProduct = 0.0;
    double normA = 0.0;
    double normB = 0.0;
    
    for (final item in allItems) {
      final a = vectorA[item] ?? 0.0;
      final b = vectorB[item] ?? 0.0;
      
      dotProduct += a * b;
      normA += a * a;
      normB += b * b;
    }
    
    if (normA == 0 || normB == 0) return 0.0;
    
    return dotProduct / (sqrt(normA) * sqrt(normB));
  }
  
  List<String> _getAllItems() {
    final items = <String>{};
    
    for (final userInteractions in _userItemInteractions.values) {
      items.addAll(userInteractions.keys);
    }
    
    return items.toList();
  }
  
  List<String> _getLocalSimilarItems(
    String itemId, {
    int limit = 5,
    List<String>? exclude,
  }) {
    // Simple implementation that returns random items
    final allItems = _getAllItems();
    final excludeSet = {itemId, ...?exclude};
    
    return allItems
        .where((item) => !excludeSet.contains(item))
        .toList()
        ..shuffle(_random)
        .take(limit)
        .toList();
  }
  
  Future<void> _sendInteractionToServer({
    required String userId,
    required String itemId,
    required String interactionType,
    required double weight,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      await http.post(
        Uri.parse('$_apiBaseUrl/interactions'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': userId,
          'item_id': itemId,
          'interaction_type': interactionType,
          'weight': weight,
          'timestamp': DateTime.now().toIso8601String(),
          'metadata': metadata,
        }),
      );
    } catch (e) {
      print('Error sending interaction to server: $e');
      // In a real app, you might want to retry or queue for later
    }
  }
  
  Future<void> _loadCachedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString(_prefsKey);
      
      if (cachedData != null) {
        final data = jsonDecode(cachedData) as Map<String, dynamic>;
        
        // Only use cached data if it's not too old
        final lastUpdated = DateTime.parse(data['lastUpdated'] as String);
        if (DateTime.now().difference(lastUpdated) < _cacheTtl) {
          _userItemInteractions.clear();
          
          // Convert the cached data back to the correct format
          final interactions = data['userItemInteractions'] as Map<String, dynamic>;
          for (final userId in interactions.keys) {
            final userInteractions = Map<String, double>.from(
              (interactions[userId] as Map).map(
                (k, v) => MapEntry(k as String, (v as num).toDouble()),
              ),
            );
            _userItemInteractions[userId] = userInteractions;
          }
          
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
      final data = {
        'lastUpdated': DateTime.now().toIso8601String(),
        'userItemInteractions': _userItemInteractions,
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
      _userItemInteractions.clear();
      _lastCacheUpdate = DateTime.now().subtract(_cacheTtl);
    } catch (e) {
      print('Error clearing cache: $e');
    }
  }
  
  Future<void> _refreshCache() async {
    try {
      // In a real app, you would fetch the latest data from the server
      // For now, we'll just update the timestamp
      _lastCacheUpdate = DateTime.now();
      await _saveCachedData();
    } catch (e) {
      print('Error refreshing cache: $e');
    }
  }
  
  Timer? _syncTimer;
  
  void _scheduleSyncWithServer() {
    // Debounce sync to avoid too many requests
    _syncTimer?.cancel();
    _syncTimer = Timer(const Duration(seconds: 10), _syncWithServer);
  }
  
  Future<void> _syncWithServer() async {
    try {
      // In a real app, you would send batched updates to the server
      // and handle conflicts/resolution
      print('Syncing user interactions with server...');
      // Implementation would go here
    } catch (e) {
      print('Error syncing with server: $e');
      // Retry later
      _scheduleSyncWithServer();
    }
  }
  
  @override
  void dispose() {
    _syncTimer?.cancel();
    // Save any pending changes
    _saveCachedData();
  }
}
