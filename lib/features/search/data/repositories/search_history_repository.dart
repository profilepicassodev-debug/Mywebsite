import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryRepository {
  static const String _searchHistoryKey = 'search_history';
  final int _maxHistoryItems = 10;
  
  Future<List<String>> getSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_searchHistoryKey) ?? [];
    return history;
  }
  
  Future<void> addToSearchHistory(String query) async {
    if (query.trim().isEmpty) return;
    
    final prefs = await SharedPreferences.getInstance();
    List<String> history = await getSearchHistory();
    
    // Remove if already exists (to move to top)
    history.removeWhere((item) => item.toLowerCase() == query.toLowerCase());
    
    // Add to the beginning of the list
    history.insert(0, query);
    
    // Limit the number of items
    if (history.length > _maxHistoryItems) {
      history = history.sublist(0, _maxHistoryItems);
    }
    
    await prefs.setStringList(_searchHistoryKey, history);
  }
  
  Future<void> removeFromSearchHistory(String query) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> history = await getSearchHistory();
    
    history.removeWhere((item) => item == query);
    
    await prefs.setStringList(_searchHistoryKey, history);
  }
  
  Future<void> clearSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_searchHistoryKey);
  }
}
