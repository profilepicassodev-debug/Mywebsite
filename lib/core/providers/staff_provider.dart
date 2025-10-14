import 'package:flutter/foundation.dart';

enum StaffRole { trainer, nutritionist, frontDesk, caffe }

class StaffMember {
  StaffMember({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.active = true,
    this.assignedMemberIds = const <String>[],
  });

  final String id;
  final String name;
  final String email;
  final StaffRole role;
  final bool active;
  final List<String> assignedMemberIds;

  StaffMember copyWith({
    String? id,
    String? name,
    String? email,
    StaffRole? role,
    bool? active,
    List<String>? assignedMemberIds,
  }) {
    return StaffMember(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      active: active ?? this.active,
      assignedMemberIds: assignedMemberIds ?? this.assignedMemberIds,
    );
  }
}

class StaffProvider extends ChangeNotifier {
  final List<StaffMember> _staff = <StaffMember>[
    StaffMember(id: 't1', name: 'Ayaan Trainer', email: 'ayaan@thexlgym.com', role: StaffRole.trainer),
    StaffMember(id: 'n1', name: 'Sara Nutritionist', email: 'sara@thexlgym.com', role: StaffRole.nutritionist),
  ];

  List<StaffMember> get staff => List<StaffMember>.unmodifiable(_staff);

  void addStaff(StaffMember member) {
    _staff.add(member);
    notifyListeners();
  }

  void updateActive(String id, bool active) {
    final int idx = _staff.indexWhere((s) => s.id == id);
    if (idx != -1) {
      _staff[idx] = _staff[idx].copyWith(active: active);
      notifyListeners();
    }
  }

  void assignMember(String staffId, String memberId) {
    final int idx = _staff.indexWhere((s) => s.id == staffId);
    if (idx != -1) {
      final List<String> updated = List<String>.from(_staff[idx].assignedMemberIds);
      if (!updated.contains(memberId)) updated.add(memberId);
      _staff[idx] = _staff[idx].copyWith(assignedMemberIds: updated);
      notifyListeners();
    }
  }

  void revokeMember(String staffId, String memberId) {
    final int idx = _staff.indexWhere((s) => s.id == staffId);
    if (idx != -1) {
      final List<String> updated = List<String>.from(_staff[idx].assignedMemberIds)..remove(memberId);
      _staff[idx] = _staff[idx].copyWith(assignedMemberIds: updated);
      notifyListeners();
    }
  }
}


