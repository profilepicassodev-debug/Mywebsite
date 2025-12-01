import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:thexl_gym/core/constants/app_colors.dart';
import 'package:thexl_gym/core/constants/app_text_styles.dart';
import 'package:thexl_gym/core/widgets/glass_widgets.dart';
import 'package:thexl_gym/features/booking/data/models/class_model.dart';
import 'package:thexl_gym/features/booking/presentation/providers/search_provider.dart';
import 'package:thexl_gym/features/booking/presentation/widgets/class_list_item.dart';
import 'package:thexl_gym/features/booking/presentation/widgets/search_bar.dart';
import 'package:thexl_gym/features/booking/presentation/widgets/search_filter_sheet.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    // Focus the search field when the page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          'Search Classes',
          style: AppTextStyles.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterSheet,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: SearchBar(
              controller: _searchController,
              focusNode: _searchFocusNode,
              onChanged: _onSearchChanged,
              onClear: _clearSearch,
            ),
          ),
          
          // Active filters chips
          _buildActiveFilters(),
          
          // Search results or placeholder
          Expanded(
            child: Consumer<SearchProvider>(
              builder: (context, provider, _) {
                if (provider.isSearching) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 48),
                        const SizedBox(height: 16),
                        Text(
                          provider.error!,
                          style: AppTextStyles.subtitle1,
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => provider.searchClasses(provider.searchQuery),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (provider.searchQuery.isEmpty) {
                  return _buildSearchPlaceholder();
                }

                if (provider.searchResults.isEmpty) {
                  return _buildNoResults(provider.searchQuery);
                }

                return _buildSearchResults(provider.searchResults);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Search for classes',
            style: AppTextStyles.subtitle1,
          ),
          const SizedBox(height: 8),
          Text(
            'Find classes by name, instructor, or description',
            style: AppTextStyles.bodyText2.copyWith(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults(String query) {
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
          Text(
            'No results for "$query"',
            style: AppTextStyles.subtitle1,
          ),
          const SizedBox(height: 8),
          Text(
            'Try different keywords or adjust your filters',
            style: AppTextStyles.bodyText2.copyWith(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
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
            onTap: () => _navigateToClassDetails(context, gymClass),
          ),
        );
      },
    );
  }

  Widget _buildActiveFilters() {
    return Consumer<SearchProvider>(
      builder: (context, provider, _) {
        final filters = <String>[];
        
        if (provider.startDate != null) {
          filters.add('From ${_formatDate(provider.startDate!)}');
        }
        if (provider.endDate != null) {
          filters.add('To ${_formatDate(provider.endDate!)}');
        }
        if (provider.instructor != null) {
          filters.add('Instructor: ${provider.instructor}');
        }
        if (provider.difficulty != null) {
          filters.add('Level: ${provider.difficulty}');
        }
        if (provider.room != null) {
          filters.add('Room: ${provider.room}');
        }
        
        if (filters.isEmpty) {
          return const SizedBox.shrink();
        }
        
        return Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              // Clear all button
              if (filters.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                  child: InkWell(
                    onTap: provider.clearFilters,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Text(
                            'Clear all',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.close,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              
              // Active filters
              ...filters.map((filter) => Padding(
                padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        filter,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              )).toList(),
            ],
          ),
        );
      },
    );
  }

  void _onSearchChanged(String query) {
    if (query.isNotEmpty) {
      context.read<SearchProvider>().searchClasses(query);
    } else {
      context.read<SearchProvider>().clearSearch();
    }
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<SearchProvider>().clearSearch();
  }

  void _showFilterSheet() async {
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
    }
  }

  void _navigateToClassDetails(BuildContext context, GymClass gymClass) {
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
