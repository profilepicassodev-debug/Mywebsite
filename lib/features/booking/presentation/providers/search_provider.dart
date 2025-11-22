import 'package:flutter/foundation.dart';
import 'package:thexl_gym/features/booking/data/models/class_model.dart';
import 'package:thexl_gym/features/booking/domain/repositories/booking_repository.dart';

class SearchProvider extends ChangeNotifier {
  final BookingRepository _repository;
  
  // State
  List<GymClass> _searchResults = [];
  bool _isSearching = false;
  String? _error;
  String _searchQuery = '';
  
  // Filters
  DateTime? _startDate;
  DateTime? _endDate;
  String? _instructor;
  String? _difficulty;
  String? _room;
  
  // Getters
  List<GymClass> get searchResults => _searchResults;
  bool get isSearching => _isSearching;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  
  // Filter getters
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  String? get instructor => _instructor;
  String? get difficulty => _difficulty;
  String? get room => _room;
  
  SearchProvider(this._repository);
  
  // Search classes by query and filters
  Future<void> searchClasses(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      _searchQuery = '';
      notifyListeners();
      return;
    }
    
    _isSearching = true;
    _searchQuery = query;
    _error = null;
    notifyListeners();
    
    try {
      // In a real app, this would call a search endpoint
      // For now, we'll simulate a search by filtering locally
      final allClasses = await _repository.getUpcomingClasses(
        date: DateTime.now(),
        instructor: _instructor,
        difficulty: _difficulty,
        room: _room,
      );
      
      _searchResults = allClasses.where((gymClass) {
        // Simple case-insensitive search on name and instructor
        final queryLower = query.toLowerCase();
        return gymClass.name.toLowerCase().contains(queryLower) ||
               gymClass.instructor.toLowerCase().contains(queryLower) ||
               gymClass.description.toLowerCase().contains(queryLower);
      }).toList();
      
      // Apply date filters if set
      if (_startDate != null || _endDate != null) {
        _searchResults = _searchResults.where((gymClass) {
          final classDate = DateTime(
            gymClass.startTime.year,
            gymClass.startTime.month,
            gymClass.startTime.day,
          );
          
          bool matchesStart = _startDate == null || 
              !classDate.isBefore(_startDate!);
          bool matchesEnd = _endDate == null ||
              !classDate.isAfter(_endDate!);
              
          return matchesStart && matchesEnd;
        }).toList();
      }
      
    } catch (e) {
      _error = 'Failed to search classes. Please try again.';
      if (kDebugMode) {
        print('Search error: $e');
      }
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }
  
  // Set search filters
  void setFilters({
    DateTime? startDate,
    DateTime? endDate,
    String? instructor,
    String? difficulty,
    String? room,
  }) {
    _startDate = startDate;
    _endDate = endDate;
    _instructor = instructor;
    _difficulty = difficulty;
    _room = room;
    
    // Re-run search with new filters if there's an active query
    if (_searchQuery.isNotEmpty) {
      searchClasses(_searchQuery);
    }
  }
  
  // Clear all filters
  void clearFilters() {
    _startDate = null;
    _endDate = null;
    _instructor = null;
    _difficulty = null;
    _room = null;
    
    // Re-run search without filters if there's an active query
    if (_searchQuery.isNotEmpty) {
      searchClasses(_searchQuery);
    } else {
      notifyListeners();
    }
  }
  
  // Clear search results
  void clearSearch() {
    _searchResults = [];
    _searchQuery = '';
    _error = null;
    notifyListeners();
  }
}
