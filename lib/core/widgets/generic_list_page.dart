import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'glass_widgets.dart';
import '../theme/app_theme.dart';

/// Generic reusable list page template
/// Can be used for most CRUD pages across the app
class GenericListPage<T> extends StatelessWidget {
  final String title;
  final Future<List<T>> Function() fetchData;
  final Widget Function(T item) itemBuilder;
  final Widget Function()? emptyStateBuilder;
  final VoidCallback? onAdd;
  final String? addButtonLabel;
  final bool showSearch;
  final String? searchHint;
  final List<T> Function(List<T> items, String query)? filterItems;

  const GenericListPage({
    Key? key,
    required this.title,
    required this.fetchData,
    required this.itemBuilder,
    this.emptyStateBuilder,
    this.onAdd,
    this.addButtonLabel,
    this.showSearch = true,
    this.searchHint,
    this.filterItems,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.pureBlack,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.pureBlack,
        actions: onAdd != null
            ? [
                IconButton(
                  icon: Icon(Icons.add, color: AppTheme.pureBlack),
                  onPressed: onAdd,
                  tooltip: addButtonLabel ?? 'Add',
                ),
              ]
            : null,
      ),
      body: _GenericListPageState<T>(
        fetchData: fetchData,
        itemBuilder: itemBuilder,
        emptyStateBuilder: emptyStateBuilder,
        showSearch: showSearch,
        searchHint: searchHint,
        filterItems: filterItems,
      ),
    );
  }
}

class _GenericListPageState<T> extends StatefulWidget {
  final Future<List<T>> Function() fetchData;
  final Widget Function(T item) itemBuilder;
  final Widget Function()? emptyStateBuilder;
  final bool showSearch;
  final String? searchHint;
  final List<T> Function(List<T> items, String query)? filterItems;

  const _GenericListPageState({
    required this.fetchData,
    required this.itemBuilder,
    this.emptyStateBuilder,
    this.showSearch = true,
    this.searchHint,
    this.filterItems,
  });

  @override
  State<_GenericListPageState<T>> createState() => __GenericListPageState<T>();
}

class __GenericListPageState<T> extends State<_GenericListPageState<T>> {
  List<T> _items = [];
  List<T> _filteredItems = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final items = await widget.fetchData();
      setState(() {
        _items = items;
        _filteredItems = items;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      if (widget.filterItems != null) {
        _filteredItems = widget.filterItems!(_items, query);
      } else {
        _filteredItems = _items;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: $_error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        if (widget.showSearch)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: widget.searchHint ?? 'Search...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
        Expanded(
          child: _filteredItems.isEmpty
              ? (widget.emptyStateBuilder?.call() ??
                  const Center(
                    child: Text('No items found'),
                  ))
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    itemCount: _filteredItems.length,
                    padding: const EdgeInsets.all(16),
                    itemBuilder: (context, index) {
                      return widget.itemBuilder(_filteredItems[index]);
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

