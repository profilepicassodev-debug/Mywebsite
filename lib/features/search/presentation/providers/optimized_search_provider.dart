import 'dart:async';
import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:thexl_gym/features/booking/data/models/class_model.dart';
import 'package:thexl_gym/features/booking/domain/repositories/booking_repository.dart';
import 'package:thexl_gym/features/search/data/services/search_analytics_service.dart';
import 'package:thexl_gym/features/search/data/services/search_personalization_service.dart';

class OptimizedSearchProvider with ChangeNotifier {
  final BookingRepository _bookingRepository;
  final SearchAnalyticsService _analyticsService;
  final SearchPersonalizationService _personalizationService;
  
  // Search state
  List<GymClass> _searchResults = [];
  bool _isSearching = false;
  String? _error;
  String? _currentQuery;
  
  // Caching
  final Map<String, List<GymClass>> _searchCache = {};
  final int _maxCacheSize = 50;
  final Queue<String> _cacheQueue = Queue<String>();
  
  // Debouncing
  Timer? _debounceTimer;
  static const Duration _debounceDelay = Duration(milliseconds: 300);
  
  // Pagination
  static const int _pageSize = 10;
  int _currentPage = 0;
  bool _hasMore = true;
  
  // Getters
  List<GymClass> get searchResults => _searchResults;
  bool get isSearching => _isSearching;
  String? get error => _error;
  String? get currentQuery => _currentQuery;
  bool get hasMore => _hasMore;
  
  OptimizedSearchProvider({
    required BookingRepository bookingRepository,
    SearchAnalyticsService? analyticsService,
    SearchPersonalizationService? personalizationService,
  }) : _bookingRepository = bookingRepository,
       _analyticsService = analyticsService ?? SearchAnalyticsService(),
       _personalizationService = personalizationService ?? SearchPersonalizationService();
  
  // Search with debouncing
  void search(String query, {bool loadMore = false}) {
    _currentQuery = query.trim();
    
    if (_currentQuery!.isEmpty) {
      _resetSearch();
      return;
    }
    
    // Cancel previous debounce timer
    _debounceTimer?.cancel();
    
    if (!loadMore) {
      _resetPagination();
      _isSearching = true;
      _error = null;
      notifyListeners();
    }
    
    // Set up debounce
    _debounceTimer = Timer(_debounceDelay, () {
      _performSearch(_currentQuery!, loadMore: loadMore);
    });
  }
  
  // Perform the actual search
  Future<void> _performSearch(String query, {bool loadMore = false}) async {
    if (!loadMore) {
      _isSearching = true;
      _error = null;
      notifyListeners();
      
      // Check cache first
      if (_searchCache.containsKey(query)) {
        _searchResults = List.from(_searchCache[query]!);
        _isSearching = false;
        notifyListeners();
        
        // Log search analytics
        _analyticsService.logSearch(query);
        _personalizationService.trackSearchQuery(query);
        return;
      }
    }
    
    try {
      // Calculate pagination
      final offset = loadMore ? _currentPage * _pageSize : 0;
      
      // Perform the search
      final results = await _bookingRepository.searchClasses(
        query: query,
        limit: _pageSize,
        offset: offset,
      );
      
      // Update state
      if (loadMore) {
        _searchResults.addAll(results);
      } else {
        _searchResults = results;
        
        // Update cache
        _updateCache(query, _searchResults);
        
        // Log search analytics
        _analyticsService.logSearch(query);
        _personalizationService.trackSearchQuery(query);
      }
      
      // Update pagination state
      _hasMore = results.length == _pageSize;
      if (_hasMore) {
        _currentPage++;
      }
      
      _error = null;
    } catch (e) {
      _error = 'Failed to perform search';
      if (kDebugMode) {
        print('Search error: $e');
      }
      
      // Log error to analytics
      _analyticsService.logEvent(
        name: 'search_error',
        parameters: {
          'query': query,
          'error': e.toString(),
        },
      );
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }
  
  // Load more results
  Future<void> loadMore() async {
    if (_isSearching || !_hasMore || _currentQuery == null) return;
    
    await search(_currentQuery!, loadMore: true);
  }
  
  // Update search cache
  void _updateCache(String query, List<GymClass> results) {
    // Remove oldest item if cache is full
    if (_cacheQueue.length >= _maxCacheSize) {
      final oldestQuery = _cacheQueue.removeFirst();
      _searchCache.remove(oldestQuery);
    }
    
    // Add to cache
    _searchCache[query] = List.from(results);
    
    // Update queue
    _cacheQueue.add(query);
  }
  
  // Clear search results
  void clearSearch() {
    _resetSearch();
    notifyListeners();
  }
  
  // Reset search state
  void _resetSearch() {
    _searchResults = [];
    _isSearching = false;
    _error = null;
    _currentQuery = null;
    _resetPagination();
  }
  
  // Reset pagination state
  void _resetPagination() {
    _currentPage = 0;
    _hasMore = true;
  }
  
  // Track when a search result is selected
  void trackResultSelected(GymClass gymClass) {
    if (_currentQuery == null) return;
    
    _analyticsService.logSearchResultSelected(
      searchTerm: _currentQuery!,
      resultId: gymClass.id,
      resultType: 'class',
      position: _searchResults.indexWhere((c) => c.id == gymClass.id) + 1,
    );
    
    // Update personalization
    _personalizationService.trackClassBooked(gymClass);
  }
  
  // Track when a search suggestion is selected
  void trackSuggestionSelected(String suggestion, String source) {
    _analyticsService.logSearchSuggestionSelected(
      suggestion: suggestion,
      source: source,
    );
  }
  
  // Track when a filter is applied
  void trackFilterUsed(String filterType, {String? filterValue}) {
    _analyticsService.logSearchFilterUsed(
      filterType: filterType,
      filterValue: filterValue,
    );
  }
  
  // Track when no results are found
  void trackNoResults() {
    if (_currentQuery != null) {
      _analyticsService.logSearchNoResults(_currentQuery!);
    }
  }
  
  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
