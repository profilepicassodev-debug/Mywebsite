import 'package:flutter/foundation.dart';
import '../models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String _categoryFilter = 'all';
  bool _unreadOnly = false;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String get categoryFilter => _categoryFilter;
  bool get unreadOnly => _unreadOnly;

  List<NotificationModel> get filteredNotifications {
    List<NotificationModel> filtered = _notifications;

    if (_categoryFilter != 'all') {
      filtered = filtered.where((notification) => notification.category == _categoryFilter).toList();
    }

    if (_unreadOnly) {
      filtered = filtered.where((notification) => !notification.isRead).toList();
    }

    // Sort by creation date (newest first)
    filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return filtered;
  }

  List<NotificationModel> get unreadNotifications {
    return _notifications.where((notification) => !notification.isRead).toList();
  }

  int get unreadCount {
    return _notifications.where((notification) => !notification.isRead).length;
  }

  void setCategoryFilter(String category) {
    _categoryFilter = category;
    notifyListeners();
  }

  void setUnreadOnly(bool unreadOnly) {
    _unreadOnly = unreadOnly;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> loadNotifications() async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 1));

    _notifications = [
      NotificationModel(
        id: '1',
        title: 'New Member Welcome',
        message: 'Welcome John Doe! Your premium membership is now active.',
        type: 'success',
        category: 'membership',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
        actionUrl: '/member-details',
        actionText: 'View Member',
        data: {'memberId': 'member1'},
      ),
      NotificationModel(
        id: '2',
        title: 'Membership Expiring Soon',
        message: 'Jane Smith\'s membership expires in 3 days.',
        type: 'warning',
        category: 'membership',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        actionUrl: '/members',
        actionText: 'View Members',
        data: {'memberId': 'member2'},
      ),
      NotificationModel(
        id: '3',
        title: 'New Enquiry Received',
        message: 'New enquiry from Bob Wilson for personal training.',
        type: 'info',
        category: 'enquiry',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
        actionUrl: '/enquiries',
        actionText: 'View Enquiry',
        data: {'enquiryId': 'enquiry1'},
      ),
      NotificationModel(
        id: '4',
        title: 'Follow-up Required',
        message: 'Mike Johnson has been absent for 3+ days. Follow-up required.',
        type: 'warning',
        category: 'attendance',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 8)),
        actionUrl: '/follow-ups',
        actionText: 'Start Follow-up',
        data: {'memberId': 'member3'},
      ),
      NotificationModel(
        id: '5',
        title: 'Diet Plan Created',
        message: 'New diet plan created for Sarah Davis.',
        type: 'info',
        category: 'diet',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        actionUrl: '/diet',
        actionText: 'View Diet Plan',
        data: {'memberId': 'member4'},
      ),
      NotificationModel(
        id: '6',
        title: 'Payment Received',
        message: 'Payment of \$150 received from Emily Brown.',
        type: 'success',
        category: 'payment',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        actionUrl: '/payments',
        actionText: 'View Payment',
        data: {'paymentId': 'payment1'},
      ),
    ];

    setLoading(false);
  }

  Future<void> addNotification(NotificationModel notification) async {
    _notifications.insert(0, notification);
    notifyListeners();
  }

  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((notification) => notification.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
    notifyListeners();
  }

  Future<void> deleteNotification(String notificationId) async {
    _notifications.removeWhere((notification) => notification.id == notificationId);
    notifyListeners();
  }

  Future<void> clearAllNotifications() async {
    _notifications.clear();
    notifyListeners();
  }

  Future<void> clearReadNotifications() async {
    _notifications.removeWhere((notification) => notification.isRead);
    notifyListeners();
  }

  // Notification creation methods for different scenarios
  Future<void> createMembershipExpiryNotification(String memberName, int daysLeft) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Membership Expiring Soon',
      message: '$memberName\'s membership expires in $daysLeft days.',
      type: daysLeft <= 3 ? 'warning' : 'info',
      category: 'membership',
      isRead: false,
      createdAt: DateTime.now(),
      actionUrl: '/members',
      actionText: 'View Members',
    );
    await addNotification(notification);
  }

  Future<void> createNewEnquiryNotification(String memberName, String enquiryType) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'New Enquiry Received',
      message: 'New $enquiryType enquiry from $memberName.',
      type: 'info',
      category: 'enquiry',
      isRead: false,
      createdAt: DateTime.now(),
      actionUrl: '/enquiries',
      actionText: 'View Enquiry',
    );
    await addNotification(notification);
  }

  Future<void> createFollowUpNotification(String memberName) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Follow-up Required',
      message: '$memberName has been absent for 3+ days. Follow-up required.',
      type: 'warning',
      category: 'attendance',
      isRead: false,
      createdAt: DateTime.now(),
      actionUrl: '/follow-ups',
      actionText: 'Start Follow-up',
    );
    await addNotification(notification);
  }

  Future<void> createDietPlanNotification(String memberName) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Diet Plan Created',
      message: 'New diet plan created for $memberName.',
      type: 'info',
      category: 'diet',
      isRead: false,
      createdAt: DateTime.now(),
      actionUrl: '/diet',
      actionText: 'View Diet Plan',
    );
    await addNotification(notification);
  }

  Future<void> createPaymentNotification(String memberName, double amount) async {
    final notification = NotificationModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'Payment Received',
      message: 'Payment of \$${amount.toStringAsFixed(2)} received from $memberName.',
      type: 'success',
      category: 'payment',
      isRead: false,
      createdAt: DateTime.now(),
      actionUrl: '/payments',
      actionText: 'View Payment',
    );
    await addNotification(notification);
  }

  Map<String, int> getNotificationStats() {
    final total = _notifications.length;
    final unread = _notifications.where((n) => !n.isRead).length;
    final read = total - unread;
    
    final Map<String, int> categoryStats = {};
    for (final notification in _notifications) {
      categoryStats[notification.category] = (categoryStats[notification.category] ?? 0) + 1;
    }
    
    return {
      'total': total,
      'unread': unread,
      'read': read,
      ...categoryStats,
    };
  }
}
