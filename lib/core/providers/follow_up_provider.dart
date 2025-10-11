import 'package:flutter/foundation.dart';
import '../models/follow_up_model.dart';
import '../models/attendance_model.dart';

class FollowUpProvider extends ChangeNotifier {
  List<FollowUpModel> _followUps = [];
  List<AttendanceModel> _absentMembers = [];
  List<String> _callingNumbers = [];
  List<String> _counselors = [];
  bool _isLoading = false;
  String _statusFilter = 'all';
  String _counselorFilter = 'all';

  List<FollowUpModel> get followUps => _followUps;
  List<AttendanceModel> get absentMembers => _absentMembers;
  List<String> get callingNumbers => _callingNumbers;
  List<String> get counselors => _counselors;
  bool get isLoading => _isLoading;
  String get statusFilter => _statusFilter;
  String get counselorFilter => _counselorFilter;

  List<FollowUpModel> get filteredFollowUps {
    List<FollowUpModel> filtered = _followUps;

    if (_statusFilter != 'all') {
      filtered = filtered.where((followUp) => followUp.status == _statusFilter).toList();
    }

    if (_counselorFilter != 'all') {
      filtered = filtered.where((followUp) => followUp.counselorId == _counselorFilter).toList();
    }

    return filtered;
  }

  List<FollowUpModel> get pendingFollowUps {
    return _followUps.where((followUp) => followUp.status == 'pending').toList();
  }

  List<FollowUpModel> get overdueFollowUps {
    final now = DateTime.now();
    return _followUps.where((followUp) {
      final daysSinceFollowUp = followUp.followUpDate != null 
          ? now.difference(followUp.followUpDate!).inDays
          : 0;
      return daysSinceFollowUp > 0 && followUp.status == 'pending';
    }).toList();
  }

  List<AttendanceModel> get membersAbsentForThreeDays {
    final now = DateTime.now();
    return _absentMembers.where((member) {
      if (member.lastAttendanceDate == null) return true;
      final daysSinceLastAttendance = now.difference(member.lastAttendanceDate!).inDays;
      return daysSinceLastAttendance >= 3;
    }).toList();
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setCounselorFilter(String counselorId) {
    _counselorFilter = counselorId;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> loadFollowUps() async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 1));

    _followUps = [
      FollowUpModel(
        id: '1',
        memberId: 'member1',
        memberName: 'John Doe',
        counselorId: 'counselor1',
        counselorName: 'Sarah Wilson',
        callingNumber: '+1234567890',
        followUpDate: DateTime.now().subtract(const Duration(days: 1)),
        status: 'pending',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      FollowUpModel(
        id: '2',
        memberId: 'member2',
        memberName: 'Jane Smith',
        counselorId: 'counselor2',
        counselorName: 'Mike Johnson',
        callingNumber: '+1234567891',
        followUpDate: DateTime.now().subtract(const Duration(days: 2)),
        status: 'completed',
        comments: 'Member will rejoin on 15th Jan',
        promisedRejoinDate: DateTime(2024, 1, 15),
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        completedAt: DateTime.now().subtract(const Duration(days: 1)),
        outcome: 'followed',
      ),
    ];

    _callingNumbers = [
      '+1234567890',
      '+1234567891',
      '+1234567892',
      '+1234567893',
      '+1234567894',
      '+1234567895',
    ];

    _counselors = [
      'Sarah Wilson',
      'Mike Johnson',
      'Emily Davis',
      'Chris Miller',
    ];

    setLoading(false);
  }

  Future<void> loadAbsentMembers() async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 1));

    _absentMembers = [
      AttendanceModel(
        id: '1',
        userId: 'user1',
        userName: 'John Doe',
        date: DateTime.now().subtract(const Duration(days: 5)),
        status: 'absent',
        duration: 0,
        memberId: 'member1',
        memberName: 'John Doe',
        membershipId: 'MEM001',
        lastAttendanceDate: DateTime.now().subtract(const Duration(days: 5)),
        assignedCounselor: 'Sarah Wilson',
      ),
      AttendanceModel(
        id: '2',
        userId: 'user2',
        userName: 'Jane Smith',
        date: DateTime.now().subtract(const Duration(days: 4)),
        status: 'absent',
        duration: 0,
        memberId: 'member2',
        memberName: 'Jane Smith',
        membershipId: 'MEM002',
        lastAttendanceDate: DateTime.now().subtract(const Duration(days: 4)),
        assignedCounselor: 'Mike Johnson',
      ),
      AttendanceModel(
        id: '3',
        userId: 'user3',
        userName: 'Bob Wilson',
        date: DateTime.now().subtract(const Duration(days: 6)),
        status: 'absent',
        duration: 0,
        memberId: 'member3',
        memberName: 'Bob Wilson',
        membershipId: 'MEM003',
        lastAttendanceDate: DateTime.now().subtract(const Duration(days: 6)),
        assignedCounselor: 'Emily Davis',
      ),
    ];

    setLoading(false);
  }

  Future<void> createFollowUp(FollowUpModel followUp) async {
    _followUps.add(followUp);
    notifyListeners();
  }

  Future<void> updateFollowUp(String id, FollowUpModel updatedFollowUp) async {
    final index = _followUps.indexWhere((followUp) => followUp.id == id);
    if (index != -1) {
      _followUps[index] = updatedFollowUp;
      notifyListeners();
    }
  }

  Future<void> completeFollowUp(String id, String comments, String outcome, DateTime? promisedRejoinDate) async {
    final followUp = _followUps.firstWhere((f) => f.id == id);
    final updatedFollowUp = followUp.copyWith(
      status: 'completed',
      comments: comments,
      outcome: outcome,
      promisedRejoinDate: promisedRejoinDate,
      completedAt: DateTime.now(),
    );
    await updateFollowUp(id, updatedFollowUp);
  }

  Future<void> removeMemberFromAbsentList(String memberId) async {
    _absentMembers.removeWhere((member) => member.id == memberId);
    notifyListeners();
  }

  Future<void> addMemberToAbsentList(AttendanceModel member) async {
    _absentMembers.add(member);
    notifyListeners();
  }

  Future<void> checkForReappearingMembers() async {
    final now = DateTime.now();
    for (final followUp in _followUps) {
      if (followUp.promisedRejoinDate != null && 
          followUp.promisedRejoinDate!.isBefore(now) &&
          followUp.status == 'completed') {
        
        // Check if member attended on promised date
        final member = _absentMembers.firstWhere(
          (m) => m.memberId == followUp.memberId,
          orElse: () => AttendanceModel(
            id: followUp.memberId ?? '',
            userId: followUp.memberId ?? '',
            userName: followUp.memberName ?? '',
            date: DateTime.now(),
            status: 'present',
            duration: 0,
            memberId: followUp.memberId,
            memberName: followUp.memberName,
            membershipId: '',
            lastAttendanceDate: followUp.promisedRejoinDate,
            assignedCounselor: followUp.counselorName,
          ),
        );
        
        // If member didn't attend, add back to absent list
        if (!_absentMembers.contains(member)) {
          await addMemberToAbsentList(member);
        }
      }
    }
  }

  List<FollowUpModel> getFollowUpHistory(String memberId) {
    return _followUps.where((followUp) => followUp.memberId == memberId).toList();
  }
}
