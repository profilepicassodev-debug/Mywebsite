import 'dart:async';
import 'package:flutter/material.dart';

/// Mixin to add real-time auto-refresh functionality to StatefulWidgets
/// Automatically refreshes data every 10 seconds
mixin RealtimeRefreshMixin<T extends StatefulWidget> on State<T> {
  Timer? _refreshTimer;
  bool _isRefreshing = false;
  
  /// Override this method to implement the data fetching logic
  Future<void> fetchData();
  
  /// Start the auto-refresh timer
  /// Call this in initState or when you want to start auto-refresh
  void startAutoRefresh({Duration interval = const Duration(seconds: 10)}) {
    // Fetch immediately
    if (mounted) {
      fetchData();
    }
    
    // Then set up periodic refresh
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(interval, (timer) {
      if (mounted && !_isRefreshing) {
        _isRefreshing = true;
        fetchData().then((_) {
          _isRefreshing = false;
        }).catchError((error) {
          _isRefreshing = false;
          debugPrint('Error in auto-refresh: $error');
        });
      }
    });
  }
  
  /// Stop the auto-refresh timer
  /// Call this in dispose or when you want to stop auto-refresh
  void stopAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }
  
  /// Manually trigger a refresh
  Future<void> refreshData() async {
    if (!_isRefreshing && mounted) {
      _isRefreshing = true;
      await fetchData();
      _isRefreshing = false;
    }
  }
  
  @override
  void dispose() {
    stopAutoRefresh();
    super.dispose();
  }
}

