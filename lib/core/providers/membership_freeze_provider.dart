import 'package:flutter/foundation.dart';
import '../models/membership_freeze_model.dart';

class MembershipFreezeProvider extends ChangeNotifier {
  List<MembershipFreezeModel> _freezeRequests = [];
  List<String> _freezeReasons = [];
  bool _isLoading = false;
  String _statusFilter = 'all';

  List<MembershipFreezeModel> get freezeRequests => _freezeRequests;
  List<String> get freezeReasons => _freezeReasons;
  bool get isLoading => _isLoading;
  String get statusFilter => _statusFilter;

  List<MembershipFreezeModel> get filteredFreezeRequests {
    List<MembershipFreezeModel> filtered = _freezeRequests;

    if (_statusFilter != 'all') {
      filtered = filtered.where((request) => request.status == _statusFilter).toList();
    }

    return filtered;
  }

  List<MembershipFreezeModel> get pendingRequests {
    return _freezeRequests.where((request) => request.status == 'pending').toList();
  }

  List<MembershipFreezeModel> get activeFreezes {
    return _freezeRequests.where((request) => request.status == 'active').toList();
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> loadFreezeRequests() async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 1));

    _freezeReasons = [
      'Medical Reason',
      'Ramadan Month or Religious Rituals',
      'Owner\'s Request',
      'Other',
    ];

    _freezeRequests = [
      MembershipFreezeModel(
        id: '1',
        memberId: 'member1',
        memberName: 'John Doe',
        membershipId: 'MEM001',
        reason: 'Medical Reason',
        description: 'Recovery from surgery',
        startDate: DateTime.now().subtract(const Duration(days: 5)),
        endDate: DateTime.now().add(const Duration(days: 25)),
        status: 'active',
        uploadedDocumentPath: '/documents/medical_cert_1.pdf',
        uploadedDocumentName: 'Medical Certificate',
        comments: 'Surgery recovery period',
        approvedBy: 'Admin',
        approvedAt: DateTime.now().subtract(const Duration(days: 5)),
        createdAt: DateTime.now().subtract(const Duration(days: 6)),
        freezeDurationDays: 30,
      ),
      MembershipFreezeModel(
        id: '2',
        memberId: 'member2',
        memberName: 'Jane Smith',
        membershipId: 'MEM002',
        reason: 'Ramadan Month or Religious Rituals',
        startDate: DateTime.now().add(const Duration(days: 10)),
        endDate: DateTime.now().add(const Duration(days: 40)),
        status: 'pending',
        comments: 'Ramadan fasting period',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        freezeDurationDays: 30,
      ),
      MembershipFreezeModel(
        id: '3',
        memberId: 'member3',
        memberName: 'Bob Wilson',
        membershipId: 'MEM003',
        reason: 'Other',
        description: 'Business travel',
        startDate: DateTime.now().subtract(const Duration(days: 15)),
        endDate: DateTime.now().subtract(const Duration(days: 5)),
        status: 'expired',
        comments: 'International business trip',
        approvedBy: 'Admin',
        approvedAt: DateTime.now().subtract(const Duration(days: 16)),
        createdAt: DateTime.now().subtract(const Duration(days: 17)),
        freezeDurationDays: 10,
      ),
    ];

    setLoading(false);
  }

  Future<void> createFreezeRequest(MembershipFreezeModel freezeRequest) async {
    _freezeRequests.add(freezeRequest);
    notifyListeners();
  }

  Future<void> updateFreezeRequest(String id, MembershipFreezeModel updatedRequest) async {
    final index = _freezeRequests.indexWhere((request) => request.id == id);
    if (index != -1) {
      _freezeRequests[index] = updatedRequest;
      notifyListeners();
    }
  }

  Future<void> approveFreezeRequest(String id, String approvedBy) async {
    final request = _freezeRequests.firstWhere((r) => r.id == id);
    final updatedRequest = request.copyWith(
      status: 'active',
      approvedBy: approvedBy,
      approvedAt: DateTime.now(),
    );
    await updateFreezeRequest(id, updatedRequest);
  }

  Future<void> rejectFreezeRequest(String id, String approvedBy, String? comments) async {
    final request = _freezeRequests.firstWhere((r) => r.id == id);
    final updatedRequest = request.copyWith(
      status: 'rejected',
      approvedBy: approvedBy,
      approvedAt: DateTime.now(),
      comments: comments,
    );
    await updateFreezeRequest(id, updatedRequest);
  }

  Future<void> endFreezeRequest(String id) async {
    final request = _freezeRequests.firstWhere((r) => r.id == id);
    final updatedRequest = request.copyWith(status: 'expired');
    await updateFreezeRequest(id, updatedRequest);
  }

  Future<void> deleteFreezeRequest(String id) async {
    _freezeRequests.removeWhere((request) => request.id == id);
    notifyListeners();
  }

  bool canMemberFreeze(String memberId) {
    // Check if member has any active freeze
    final activeFreezes = _freezeRequests.where((request) => 
        request.memberId == memberId && request.status == 'active').toList();
    
    return activeFreezes.isEmpty;
  }

  List<MembershipFreezeModel> getMemberFreezeHistory(String memberId) {
    return _freezeRequests.where((request) => request.memberId == memberId).toList();
  }

  Map<String, int> getFreezeStats() {
    final total = _freezeRequests.length;
    final pending = _freezeRequests.where((r) => r.status == 'pending').length;
    final active = _freezeRequests.where((r) => r.status == 'active').length;
    final expired = _freezeRequests.where((r) => r.status == 'expired').length;
    final rejected = _freezeRequests.where((r) => r.status == 'rejected').length;
    
    return {
      'total': total,
      'pending': pending,
      'active': active,
      'expired': expired,
      'rejected': rejected,
    };
  }

  Map<String, int> getFreezeReasonStats() {
    final Map<String, int> reasonStats = {};
    for (final request in _freezeRequests) {
      reasonStats[request.reason] = (reasonStats[request.reason] ?? 0) + 1;
    }
    return reasonStats;
  }

  Future<void> checkForExpiredFreezes() async {
    final now = DateTime.now();
    for (final request in _freezeRequests) {
      if (request.status == 'active' && request.endDate.isBefore(now)) {
        await endFreezeRequest(request.id);
      }
    }
  }
}
