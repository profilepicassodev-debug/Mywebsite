import 'package:flutter/foundation.dart';

class AuditEvent {
  final String id;
  final DateTime timestamp;
  final String userId;
  final String userName;
  final String entity;
  final String action;
  final String details;
  final Map<String, dynamic>? metadata;

  AuditEvent({
    required this.id,
    required this.timestamp,
    required this.userId,
    required this.userName,
    required this.entity,
    required this.action,
    required this.details,
    this.metadata,
  });
}

class AuditTrailProvider with ChangeNotifier {
  final List<AuditEvent> _events = [];
  
  /// Get all audit events
  List<AuditEvent> get events => List.unmodifiable(_events);
  
  /// Log an audit event
  void logEvent({
    required String userId,
    required String userName,
    required String entity,
    required String action,
    required String details,
    Map<String, dynamic>? metadata,
  }) {
    final event = AuditEvent(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      userId: userId,
      userName: userName,
      entity: entity,
      action: action,
      details: details,
      metadata: metadata,
    );
    
    _events.insert(0, event);
    notifyListeners();
    
    debugPrint('AUDIT: [$entity] $action by $userName - $details');
  }
  
  /// Filter events
  List<AuditEvent> filter({
    String? entity,
    String? action,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return _events.where((event) {
      bool matches = true;
      
      if (entity != null && entity.isNotEmpty && entity != 'All') {
        matches = matches && event.entity == entity;
      }
      
      if (action != null && action.isNotEmpty && action != 'All') {
        matches = matches && event.action == action;
      }
      
      if (startDate != null) {
        matches = matches && event.timestamp.isAfter(startDate);
      }
      
      if (endDate != null) {
        matches = matches && event.timestamp.isBefore(endDate);
      }
      
      return matches;
    }).toList();
  }
  
  /// Initialize with mock data
  void initializeMockData() {
    final now = DateTime.now();
    _events.addAll([
      AuditEvent(
        id: '1',
        timestamp: now.subtract(const Duration(minutes: 5)),
        userId: 'admin_001',
        userName: 'Admin User',
        entity: 'Member',
        action: 'Create',
        details: 'Created new member: John Doe',
        metadata: {'memberId': 'MEM_001'},
      ),
      AuditEvent(
        id: '2',
        timestamp: now.subtract(const Duration(minutes: 15)),
        userId: 'frontdesk_001',
        userName: 'Reception User',
        entity: 'Payment',
        action: 'Collect',
        details: 'Collected payment ₹5,000 from Jane Smith',
        metadata: {'amount': 5000, 'memberId': 'MEM_002'},
      ),
      AuditEvent(
        id: '3',
        timestamp: now.subtract(const Duration(hours: 1)),
        userId: 'trainer_001',
        userName: 'Trainer Mike',
        entity: 'Training Plan',
        action: 'Update',
        details: 'Updated training plan for MEM_003',
        metadata: {'memberId': 'MEM_003'},
      ),
    ]);
    notifyListeners();
  }
}
