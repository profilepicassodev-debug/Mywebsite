import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:thexl_gym/core/constants/app_colors.dart';
import 'package:thexl_gym/features/booking/data/models/class_model.dart';
import 'package:thexl_gym/features/booking/presentation/widgets/class_list_item.dart';
import 'package:thexl_gym/features/booking/presentation/widgets/search_bar.dart' as custom;
import 'package:thexl_gym/features/search/data/repositories/search_history_repository.dart';
import 'package:thexl_gym/features/search/presentation/providers/search_history_provider.dart';
import 'package:thexl_gym/features/search/presentation/providers/search_provider.dart';
import 'package:thexl_gym/features/search/presentation/widgets/search_suggestions.dart';

class EnhancedSearchPage extends StatefulWidget {
  const EnhancedSearchPage({Key? key}) : super(key: key);

  @override
  _EnhancedSearchPageState createState() => _EnhancedSearchPageState();
}

class _EnhancedSearchPageState extends State<EnhancedSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final SearchHistoryRepository _searchHistoryRepository = SearchHistoryRepository();
  bool _showSearchResults = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.removeListener(_onFocusChanged);
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    setState(() {
      _showSearchResults = _searchFocusNode.hasFocus && _searchController.text.isEmpty;
    });
  }

  void _onSearchSubmitted(String query) {
    if (query.trim().isNotEmpty) {
      final searchProvider = context.read<SearchProvider>();
      final historyProvider = context.read<SearchHistoryProvider>();
      
      // Add to search history
      historyProvider.addToHistory(query);
      
      // Perform search
      searchProvider.searchClasses(query);
      
      // Update UI
      setState(() {
        _showSearchResults = false;
      });
      
      // Remove focus from search field
      _searchFocusNode.unfocus();
    }
  }

  void _onSuggestionSelected(String suggestion) {
    _searchController.text = suggestion;
    _onSearchSubmitted(suggestion);
  }

  void _onClearSearch() {
    _searchController.clear();
    setState(() {
      _showSearchResults = _searchFocusNode.hasFocus;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SearchHistoryProvider(_searchHistoryRepository)..loadSearchHistory(),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Search Classes'),
          actions: [
            IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: _showFilterSheet,
            ),
          ],
        ),
        body: Column(
          children: [
            // Search bar with suggestions
            Padding(
              padding: const EdgeInsets.all(16),
              child: Consumer<SearchHistoryProvider>(
                builder: (context, historyProvider, _) {
                  return custom.SearchBar(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: (query) {
                      setState(() {
                        _showSearchResults = query.isEmpty && _searchFocusNode.hasFocus;
                      });
                    },
                    onSubmitted: _onSearchSubmitted,
                    onClear: _onClearSearch,
                    showSuggestions: _showSearchResults,
                    suggestions: _showSearchResults
                        ? SearchSuggestions(
                            onSuggestionSelected: _onSuggestionSelected,
                            searchController: _searchController,
                            focusNode: _searchFocusNode,
                          )
                        : null,
                  );
                },
              ),
            ),
            
            // Search results or trending/popular searches
            Expanded(
              child: _buildSearchContent(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchContent() {
    return Consumer2<SearchProvider, SearchHistoryProvider>(
      builder: (context, searchProvider, historyProvider, _) {
        // Show loading indicator
        if (searchProvider.isSearching) {
          return const Center(child: CircularProgressIndicator());
        }

        // Show error if any
        if (searchProvider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                Text(
                  searchProvider.error!,
                  style: const TextStyle(fontSize: 16, color: Colors.red),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => searchProvider.searchClasses(_searchController.text),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        // Show search results if we have a query and results
        if (_searchController.text.isNotEmpty) {
          if (searchProvider.searchResults.isEmpty) {
            return _buildNoResults();
          }
          return _buildSearchResults(searchProvider.searchResults);
        }

        // Show trending/popular searches or recent searches
        return _buildSearchSuggestions();
      },
    );
  }

  Widget _buildSearchResults(List<GymClass> results) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final gymClass = results[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: ClassListItem(
            gymClass: gymClass,
            onTap: () => _navigateToClassDetails(gymClass),
          ),
        );
      },
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            'No results found',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try different keywords or adjust your search',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSuggestions() {
    return Consumer<SearchHistoryProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.error != null) {
          return Center(
            child: Text(
              provider.error!,
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final recentSearches = provider.searchHistory;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Recent searches
              if (recentSearches.isNotEmpty) ...[
                const Text(
                  'Recent Searches',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: recentSearches.take(5).map((query) {
                    return ActionChip(
                      label: Text(query),
                      onPressed: () => _onSuggestionSelected(query),
                      avatar: const Icon(Icons.history, size: 16),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
              ],

              // Popular searches
              const Text(
                'Popular Searches',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  'Yoga',
                  'HIIT',
                  'Zumba',
                  'Pilates',
                  'Cycling',
                  'Strength Training',
                ].map((query) {
                  return ActionChip(
                    label: Text(query),
                    onPressed: () => _onSuggestionSelected(query),
                    backgroundColor: Colors.grey[200],
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showFilterSheet() async {
    // Show filter sheet and update search if filters are applied
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => const SearchFilterSheet(),
    );

    if (result != null) {
      final provider = context.read<SearchProvider>();
      provider.setFilters(
        startDate: result['startDate'],
        endDate: result['endDate'],
        instructor: result['instructor'],
        difficulty: result['difficulty'],
        room: result['room'],
      );

      // If there's an active search, re-run it with new filters
      if (_searchController.text.isNotEmpty) {
        provider.searchClasses(_searchController.text);
      }
    }
  }

  void _navigateToClassDetails(GymClass gymClass) {
    // TODO: Navigate to class details
    // Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => ClassDetailsPage(
    //       classId: gymClass.id,
    //       initialClass: gymClass,
    //     ),
    //   ),
    // );
  }
}
