import 'package:shared_preferences/shared_preferences.dart';
import 'package:thexl_gym/features/booking/data/models/class_model.dart';

class SearchPersonalizationService {
  static const String _userPreferencesKey = 'user_search_preferences';
  static const int _maxRecentSearches = 20;
  static const int _maxPreferredInstructors = 5;
  static const int _maxPreferredClassTypes = 5;

  // Track user preferences
  Future<Map<String, dynamic>> getUserPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final preferences = prefs.getString(_userPreferencesKey);
    
    if (preferences != null) {
      try {
        // In a real app, you'd parse the JSON string to a Map
        // For now, we'll return a default map
        return {
          'recentSearches': [],
          'preferredInstructors': [],
          'preferredClassTypes': [],
          'frequentSearches': [],
          'lastSearches': [],
        };
      } catch (e) {
        return _getDefaultPreferences();
      }
    }
    
    return _getDefaultPreferences();
  }

  // Update user preferences
  Future<void> updateUserPreferences(Map<String, dynamic> preferences) async {
    final prefs = await SharedPreferences.getInstance();
    // In a real app, you'd convert the map to a JSON string
    // For now, we'll just store a placeholder
    await prefs.setString(_userPreferencesKey, 'user_preferences');
  }

  // Track a search query
  Future<void> trackSearchQuery(String query) async {
    if (query.trim().isEmpty) return;
    
    final preferences = await getUserPreferences();
    final recentSearches = List<String>.from(preferences['recentSearches'] ?? []);
    
    // Remove if already exists (to move to top)
    recentSearches.removeWhere((item) => item.toLowerCase() == query.toLowerCase());
    
    // Add to the beginning of the list
    recentSearches.insert(0, query);
    
    // Limit the number of items
    if (recentSearches.length > _maxRecentSearches) {
      recentSearches.removeLast();
    }
    
    // Update preferences
    preferences['recentSearches'] = recentSearches;
    await updateUserPreferences(preferences);
  }

  // Get personalized search suggestions
  Future<List<String>> getPersonalizedSuggestions(String query) async {
    final preferences = await getUserPreferences();
    final recentSearches = List<String>.from(preferences['recentSearches'] ?? []);
    final preferredInstructors = List<String>.from(preferences['preferredInstructors'] ?? []);
    final preferredClassTypes = List<String>.from(preferences['preferredClassTypes'] ?? []);
    
    // In a real app, you'd use a more sophisticated algorithm
    // to rank suggestions based on user preferences and behavior
    
    // For now, we'll just return a combination of recent searches
    // and preferred items that match the query
    final queryLower = query.toLowerCase();
    
    final suggestions = <String>[];
    
    // Add recent searches that match the query
    suggestions.addAll(
      recentSearches.where((item) => 
        item.toLowerCase().contains(queryLower)
      ).toList(),
    );
    
    // Add preferred instructors that match the query
    suggestions.addAll(
      preferredInstructors.where((instructor) => 
        instructor.toLowerCase().contains(queryLower) &&
        !suggestions.any((s) => s.toLowerCase() == instructor.toLowerCase())
      ).toList(),
    );
    
    // Add preferred class types that match the query
    suggestions.addAll(
      preferredClassTypes.where((type) => 
        type.toLowerCase().contains(queryLower) &&
        !suggestions.any((s) => s.toLowerCase() == type.toLowerCase())
      ).toList(),
    );
    
    return suggestions;
  }

  // Track class booking to update preferences
  Future<void> trackClassBooked(GymClass gymClass) async {
    final preferences = await getUserPreferences();
    final preferredInstructors = List<String>.from(preferences['preferredInstructors'] ?? []);
    final preferredClassTypes = List<String>.from(preferences['preferredClassTypes'] ?? []);
    
    // Update preferred instructors
    if (gymClass.instructor != null) {
      // Remove if already exists (to move to top)
      preferredInstructors.removeWhere((instructor) => 
        instructor.toLowerCase() == gymClass.instructor!.toLowerCase()
      );
      
      // Add to the beginning of the list
      preferredInstructors.insert(0, gymClass.instructor!);
      
      // Limit the number of items
      if (preferredInstructors.length > _maxPreferredInstructors) {
        preferredInstructors.removeLast();
      }
    }
    
    // Update preferred class types
    final classType = gymClass.name.split(' ').first; // Simple way to get class type
    if (classType.isNotEmpty) {
      // Remove if already exists (to move to top)
      preferredClassTypes.removeWhere((type) => 
        type.toLowerCase() == classType.toLowerCase()
      );
      
      // Add to the beginning of the list
      preferredClassTypes.insert(0, classType);
      
      // Limit the number of items
      if (preferredClassTypes.length > _maxPreferredClassTypes) {
        preferredClassTypes.removeLast();
      }
    }
    
    // Update preferences
    preferences['preferredInstructors'] = preferredInstructors;
    preferences['preferredClassTypes'] = preferredClassTypes;
    await updateUserPreferences(preferences);
  }

  // Get trending searches (would be populated from the server in a real app)
  Future<List<String>> getTrendingSearches() async {
    // In a real app, this would come from your backend
    // with personalized results based on user preferences and trends
    return [
      'Yoga',
      'HIIT',
      'Zumba',
      'Pilates',
      'Cycling',
      'Strength Training',
      'Morning Classes',
      'Evening Workouts',
    ];
  }

  // Get location-based suggestions
  Future<List<String>> getLocationBasedSuggestions() async {
    // In a real app, this would use the device's location
    // and return relevant suggestions
    return [
      'Gym Near Me',
      'Yoga Classes Nearby',
      'Personal Trainers in Area',
    ];
  }

  Map<String, dynamic> _getDefaultPreferences() {
    return {
      'recentSearches': [],
      'preferredInstructors': [],
      'preferredClassTypes': [],
      'frequentSearches': [],
      'lastSearches': [],
    };
  }
}
