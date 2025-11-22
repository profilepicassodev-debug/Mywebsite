import 'package:flutter/foundation.dart';
import 'package:thexl_gym/features/search/data/repositories/search_history_repository.dart';

class SearchHistoryProvider with ChangeNotifier {
  final SearchHistoryRepository _repository;
  List<String> _searchHistory = [];
  bool _isLoading = false;
  String? _error;

  SearchHistoryProvider(this._repository);

  List<String> get searchHistory => _searchHistory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSearchHistory() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _searchHistory = await _repository.getSearchHistory();
    } catch (e) {
      _error = 'Failed to load search history';
      if (kDebugMode) {
        print('Error loading search history: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addToHistory(String query) async {
    if (query.trim().isEmpty) return;
    
    try {
      await _repository.addToSearchHistory(query);
      await loadSearchHistory(); // Refresh the list
    } catch (e) {
      if (kDebugMode) {
        print('Error adding to search history: $e');
      }
    }
  }

  Future<void> removeFromHistory(String query) async {
    try {
      await _repository.removeFromSearchHistory(query);
      await loadSearchHistory(); // Refresh the list
    } catch (e) {
      if (kDebugMode) {
        print('Error removing from search history: $e');
      }
    }
  }

  Future<void> clearHistory() async {
    try {
      await _repository.clearSearchHistory();
      _searchHistory = [];
      notifyListeners();
    } catch (e) {
      _error = 'Failed to clear search history';
      if (kDebugMode) {
        print('Error clearing search history: $e');
      }
      notifyListeners();
    }
  }

  List<String> getSuggestions(String query) {
    if (query.isEmpty) return [];
    
    final queryLower = query.toLowerCase();
    return _searchHistory
        .where((item) => item.toLowerCase().contains(queryLower))
        .toList();
  }
}
