import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:thexl_gym/features/search/presentation/providers/search_history_provider.dart';

class SearchSuggestions extends StatelessWidget {
  final ValueChanged<String> onSuggestionSelected;
  final TextEditingController searchController;
  final FocusNode focusNode;
  final bool showHistory;

  const SearchSuggestions({
    Key? key,
    required this.onSuggestionSelected,
    required this.searchController,
    required this.focusNode,
    this.showHistory = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<SearchHistoryProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.error != null) {
          return _buildErrorState(provider.error!);
        }

        final query = searchController.text.trim();
        final suggestions = query.isEmpty && showHistory
            ? provider.searchHistory
            : provider.getSuggestions(query);

        if (suggestions.isEmpty) {
          return _buildEmptyState(query);
        }

        return _buildSuggestionsList(suggestions, context);
      },
    );
  }

  Widget _buildErrorState(String error) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const SizedBox(height: 16),
          Text(
            error,
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            query.isEmpty ? 'No search history' : 'No suggestions found',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          if (query.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Try different keywords',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSuggestionsList(List<String> suggestions, BuildContext context) {
    final provider = Provider.of<SearchHistoryProvider>(context, listen: false);
    final query = searchController.text.trim();
    final isHistory = query.isEmpty && showHistory;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: isHistory ? suggestions.length + 1 : suggestions.length,
      itemBuilder: (context, index) {
        // Add clear history button at the end of history list
        if (isHistory && index == suggestions.length) {
          if (suggestions.isEmpty) return const SizedBox.shrink();
          
          return ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text(
              'Clear search history',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () {
              provider.clearHistory();
              // Close keyboard
              focusNode.unfocus();
            },
          );
        }

        final suggestion = suggestions[index];
        return ListTile(
          leading: isHistory
              ? const Icon(Icons.history)
              : const Icon(Icons.search),
          title: Text(suggestion),
          trailing: isHistory
              ? IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => provider.removeFromHistory(suggestion),
                )
              : null,
          onTap: () {
            searchController.text = suggestion;
            searchController.selection = TextSelection.collapsed(
              offset: searchController.text.length,
            );
            onSuggestionSelected(suggestion);
            // Close keyboard
            focusNode.unfocus();
          },
        );
      },
    );
  }
}
