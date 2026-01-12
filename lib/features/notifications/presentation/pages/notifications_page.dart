import 'package:flutter/material.dart';
import '../../data/models/notification_model.dart';
import '../../data/repositories/notification_repository_impl.dart';
import '../widgets/notification_card.dart';
import '../widgets/notification_filter.dart';
import '../../../../core/network/api_client.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late final NotificationRepositoryImpl _repository;
  
  List<NotificationModel> _notifications = [];
  NotificationCount? _notificationCount;
  NotificationFilter _selectedFilter = NotificationFilter.all;
  
  bool _isLoading = false;
  bool _hasMore = true;
  int _offset = 0;
  final int _limit = 20;
  
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _repository = NotificationRepositoryImpl(apiClient: ApiClient());
    _scrollController.addListener(_onScroll);
    _loadNotifications();
    _loadUnreadCount();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      if (!_isLoading && _hasMore) {
        _loadMore();
      }
    }
  }

  Future<void> _loadNotifications({bool refresh = false}) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      if (refresh) {
        _offset = 0;
        _notifications.clear();
        _hasMore = true;
      }
    });

    try {
      final notifications = await _repository.getNotifications(
        unreadOnly: _selectedFilter == NotificationFilter.unread,
        limit: _limit,
        offset: _offset,
      );

      setState(() {
        if (refresh) {
          _notifications = notifications;
        } else {
          _notifications.addAll(notifications);
        }
        _hasMore = notifications.length == _limit;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading notifications: $e')),
        );
      }
    }
  }

  Future<void> _loadMore() async {
    _offset += _limit;
    await _loadNotifications();
  }

  Future<void> _loadUnreadCount() async {
    try {
      final count = await _repository.getUnreadCount();
      setState(() {
        _notificationCount = count;
      });
    } catch (e) {
      // Silently fail for count
    }
  }

  Future<void> _markAsRead(NotificationModel notification) async {
    try {
      await _repository.markAsRead(notification.id);
      setState(() {
        final index = _notifications.indexWhere((n) => n.id == notification.id);
        if (index != -1) {
          _notifications[index] = notification.copyWith(
            readAt: DateTime.now(),
          );
        }
      });
      _loadUnreadCount();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error marking as read: $e')),
        );
      }
    }
  }

  Future<void> _dismissNotification(NotificationModel notification) async {
    try {
      await _repository.dismissNotification(notification.id);
      setState(() {
        _notifications.removeWhere((n) => n.id == notification.id);
      });
      _loadUnreadCount();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification dismissed')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error dismissing notification: $e')),
        );
      }
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      await _repository.markAllAsRead();
      await _loadNotifications(refresh: true);
      await _loadUnreadCount();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All notifications marked as read')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _onFilterChanged(NotificationFilter filter) {
    setState(() {
      _selectedFilter = filter;
    });
    _loadNotifications(refresh: true);
  }

  List<NotificationModel> get _filteredNotifications {
    switch (_selectedFilter) {
      case NotificationFilter.all:
        return _notifications;
      case NotificationFilter.unread:
        return _notifications.where((n) => n.isUnread).toList();
      case NotificationFilter.critical:
        return _notifications.where((n) => n.priority == 'critical').toList();
      case NotificationFilter.high:
        return _notifications.where((n) => n.priority == 'high').toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (_notificationCount != null && _notificationCount!.unreadCount > 0)
            IconButton(
              icon: const Icon(Icons.done_all),
              tooltip: 'Mark all as read',
              onPressed: _markAllAsRead,
            ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Notification preferences',
            onPressed: () {
              Navigator.pushNamed(context, '/notifications/preferences');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          NotificationFilterChips(
            selectedFilter: _selectedFilter,
            onFilterChanged: _onFilterChanged,
            unreadCount: _notificationCount?.unreadCount,
            criticalCount: _notificationCount?.criticalCount,
            highCount: _notificationCount?.highCount,
          ),
          
          // Notifications list
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _loadNotifications(refresh: true),
              child: _buildNotificationsList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList() {
    if (_isLoading && _notifications.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final filteredNotifications = _filteredNotifications;

    if (filteredNotifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No notifications',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedFilter == NotificationFilter.unread
                  ? 'You\'re all caught up!'
                  : 'Check back later for updates',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      itemCount: filteredNotifications.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == filteredNotifications.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final notification = filteredNotifications[index];
        
        return NotificationCard(
          notification: notification,
          onTap: () {
            // Handle notification tap (navigate to action URL)
            if (notification.actionUrl != null) {
              // TODO: Navigate to action URL
              print('Navigate to: ${notification.actionUrl}');
            }
          },
          onDismiss: () => _dismissNotification(notification),
          onMarkAsRead: () => _markAsRead(notification),
        );
      },
    );
  }
}
