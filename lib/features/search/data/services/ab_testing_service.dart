import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

class ABTestingService {
  static const String _abTestGroupKey = 'ab_test_group';
  final Random _random = Random();
  
  // Define your test variants
  final Map<String, dynamic> _testVariants = {
    'search_ranking_v1': {
      'description': 'Default ranking algorithm',
      'weight': 0.5, // 50% of users
    },
    'search_ranking_v2': {
      'description': 'Personalized ranking based on user history',
      'weight': 0.3, // 30% of users
    },
    'search_ranking_v3': {
      'description': 'Popularity-based ranking',
      'weight': 0.2, // 20% of users
    },
  };

  // Get the user's test group (assign if not already assigned)
  Future<Map<String, dynamic>> getTestGroup(String testName) async {
    final prefs = await SharedPreferences.getInstance();
    final storedGroup = prefs.getString('${_abTestGroupKey}_$testName');
    
    if (storedGroup != null && _testVariants.containsKey(storedGroup)) {
      return {
        'group': storedGroup,
        'variant': _testVariants[storedGroup],
        'isNew': false,
      };
    }
    
    // Assign a new test group based on weights
    final selectedGroup = _selectRandomGroup();
    await prefs.setString('${_abTestGroupKey}_$testName', selectedGroup);
    
    return {
      'group': selectedGroup,
      'variant': _testVariants[selectedGroup],
      'isNew': true,
    };
  }

  String _selectRandomGroup() {
    final randomValue = _random.nextDouble();
    double cumulativeWeight = 0.0;
    
    for (final entry in _testVariants.entries) {
      cumulativeWeight += entry.value['weight'] as double;
      if (randomValue < cumulativeWeight) {
        return entry.key;
      }
    }
    
    // Fallback to the first variant
    return _testVariants.keys.first;
  }

  // Track a conversion event for the current test group
  Future<void> trackConversion(String testName, String eventName, {Map<String, dynamic>? parameters}) async {
    final testGroup = await getTestGroup(testName);
    
    // In a real implementation, you would send this to your analytics service
    // For example: Firebase Analytics, Mixpanel, etc.
    print('AB Test Event - Test: $testName, Group: ${testGroup['group']}, Event: $eventName');
    if (parameters != null) {
      print('Parameters: $parameters');
    }
  }

  // Get the current ranking algorithm based on the test group
  Future<List<Map<String, dynamic>>> applySearchRanking({
    required List<Map<String, dynamic>> searchResults,
    required String userId,
  }) async {
    final testGroup = await getTestGroup('search_ranking');
    
    switch (testGroup['group']) {
      case 'search_ranking_v1':
        return _applyDefaultRanking(searchResults);
      case 'search_ranking_v2':
        return await _applyPersonalizedRanking(searchResults, userId);
      case 'search_ranking_v3':
        return _applyPopularityRanking(searchResults);
      default:
        return searchResults;
    }
  }

  // Default ranking (relevance score from search)
  List<Map<String, dynamic>> _applyDefaultRanking(List<Map<String, dynamic>> results) {
    // Sort by relevance score (assuming it's included in the results)
    results.sort((a, b) {
      final scoreA = a['relevanceScore'] ?? 0.0;
      final scoreB = b['relevanceScore'] ?? 0.0;
      return scoreB.compareTo(scoreA);
    });
    return results;
  }

  // Personalized ranking based on user history
  Future<List<Map<String, dynamic>>> _applyPersonalizedRanking(
    List<Map<String, dynamic>> results,
    String userId,
  ) async {
    // In a real implementation, you would fetch user preferences and history
    // and use them to re-rank the results
    
    // This is a simplified example that just boosts classes the user has shown interest in
    final userPreferences = await _getUserPreferences(userId);
    
    return results.map((result) {
      double score = (result['relevanceScore'] as num?)?.toDouble() ?? 0.0;
      
      // Boost score if the class matches user preferences
      if (userPreferences['preferredCategories']
          .contains(result['category'])) {
        score *= 1.5;
      }
      
      if (userPreferences['preferredInstructors']
          .contains(result['instructorId'])) {
        score *= 1.3;
      }
      
      return {
        ...result,
        'personalizedScore': score,
      };
    }).toList()
      ..sort((a, b) => (b['personalizedScore'] as double)
          .compareTo(a['personalizedScore'] as double));
  }

  // Popularity-based ranking
  List<Map<String, dynamic>> _applyPopularityRanking(List<Map<String, dynamic>> results) {
    // Sort by popularity score (assuming it's included in the results)
    results.sort((a, b) {
      final popularityA = a['popularityScore'] ?? 0.0;
      final popularityB = b['popularityScore'] ?? 0.0;
      return popularityB.compareTo(popularityA);
    });
    return results;
  }

  // Simulate getting user preferences (in a real app, this would come from your backend)
  Future<Map<String, dynamic>> _getUserPreferences(String userId) async {
    // Mock data - in a real app, you would fetch this from your backend
    return {
      'preferredCategories': ['Yoga', 'HIIT'],
      'preferredInstructors': ['instructor1', 'instructor2'],
      'preferredTimes': ['morning', 'evening'],
      'activityLevel': 'intermediate',
    };
  }

  // Track search result interaction for A/B testing
  Future<void> trackSearchInteraction({
    required String testName,
    required String resultId,
    required int position,
    required String interactionType, // 'click', 'book', 'save', etc.
    Map<String, dynamic>? metadata,
  }) async {
    final testGroup = await getTestGroup(testName);
    
    // In a real implementation, you would send this to your analytics service
    print('''
      AB Test Interaction - 
      Test: $testName
      Group: ${testGroup['group']}
      Result ID: $resultId
      Position: $position
      Interaction: $interactionType
      Metadata: $metadata
    ''');
  }
}
