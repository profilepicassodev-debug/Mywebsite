import 'package:flutter/foundation.dart';
import '../models/checklist_model.dart';

class ChecklistProvider extends ChangeNotifier {
  List<PremiumChecklistModel> _checklists = [];
  List<ChecklistItemModel> _defaultItems = [];
  bool _isLoading = false;
  String _filter = 'all'; // all, pending, completed

  List<PremiumChecklistModel> get checklists => _checklists;
  List<ChecklistItemModel> get defaultItems => _defaultItems;
  bool get isLoading => _isLoading;
  String get filter => _filter;

  List<PremiumChecklistModel> get filteredChecklists {
    List<PremiumChecklistModel> filtered = _checklists;

    if (_filter == 'pending') {
      filtered = filtered.where((checklist) => !checklist.isCompleted).toList();
    } else if (_filter == 'completed') {
      filtered = filtered.where((checklist) => checklist.isCompleted).toList();
    }

    return filtered;
  }

  List<PremiumChecklistModel> get pendingChecklists {
    return _checklists.where((checklist) => !checklist.isCompleted).toList();
  }

  List<PremiumChecklistModel> get overdueChecklists {
    return _checklists.where((checklist) {
      return !checklist.isCompleted && checklist.daysSinceStart > 7;
    }).toList();
  }

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> loadChecklists() async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 1));

    _defaultItems = [
      ChecklistItemModel(
        id: '1',
        name: 'BC Machine Analysis',
        description: 'Complete body composition analysis using BC machine',
        isCompleted: false,
        createdAt: DateTime.now(),
      ),
      ChecklistItemModel(
        id: '2',
        name: 'Diet Counselling',
        description: 'Attend diet counselling session with nutritionist',
        isCompleted: false,
        createdAt: DateTime.now(),
      ),
      ChecklistItemModel(
        id: '3',
        name: 'Body Measurement',
        description: 'Complete initial body measurements',
        isCompleted: false,
        createdAt: DateTime.now(),
      ),
      ChecklistItemModel(
        id: '4',
        name: 'Card Plan Setup',
        description: 'Setup membership card and access plan',
        isCompleted: false,
        createdAt: DateTime.now(),
      ),
    ];

    _checklists = [
      PremiumChecklistModel(
        id: '1',
        memberId: 'member1',
        memberName: 'John Doe',
        membershipId: 'MEM001',
        items: _defaultItems.map((item) => item.copyWith()).toList(),
        isCompleted: false,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        daysSinceStart: 3,
      ),
      PremiumChecklistModel(
        id: '2',
        memberId: 'member2',
        memberName: 'Jane Smith',
        membershipId: 'MEM002',
        items: [
          _defaultItems[0].copyWith(isCompleted: true, completedAt: DateTime.now().subtract(const Duration(days: 1)), completedBy: 'Admin'),
          _defaultItems[1].copyWith(),
          _defaultItems[2].copyWith(),
          _defaultItems[3].copyWith(),
        ],
        isCompleted: false,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        daysSinceStart: 5,
      ),
      PremiumChecklistModel(
        id: '3',
        memberId: 'member3',
        memberName: 'Bob Wilson',
        membershipId: 'MEM003',
        items: _defaultItems.map((item) => item.copyWith(
          isCompleted: true,
          completedAt: DateTime.now().subtract(const Duration(days: 2)),
          completedBy: 'Admin',
        )).toList(),
        isCompleted: true,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        completedAt: DateTime.now().subtract(const Duration(days: 2)),
        daysSinceStart: 10,
      ),
    ];

    setLoading(false);
  }

  Future<void> createChecklist(String memberId, String memberName, String membershipId) async {
    final checklist = PremiumChecklistModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      memberId: memberId,
      memberName: memberName,
      membershipId: membershipId,
      items: _defaultItems.map((item) => item.copyWith()).toList(),
      isCompleted: false,
      createdAt: DateTime.now(),
      daysSinceStart: 0,
    );
    
    _checklists.add(checklist);
    notifyListeners();
  }

  Future<void> updateChecklistItem(String checklistId, String itemId, bool isCompleted, String? completedBy, String? notes) async {
    final checklistIndex = _checklists.indexWhere((c) => c.id == checklistId);
    if (checklistIndex != -1) {
      final checklist = _checklists[checklistIndex];
      final itemIndex = checklist.items.indexWhere((item) => item.id == itemId);
      
      if (itemIndex != -1) {
        final updatedItem = checklist.items[itemIndex].copyWith(
          isCompleted: isCompleted,
          completedAt: isCompleted ? DateTime.now() : null,
          completedBy: completedBy,
          notes: notes,
        );
        
        final updatedItems = List<ChecklistItemModel>.from(checklist.items);
        updatedItems[itemIndex] = updatedItem;
        
        final allCompleted = updatedItems.every((item) => item.isCompleted);
        
        final updatedChecklist = checklist.copyWith(
          items: updatedItems,
          isCompleted: allCompleted,
          completedAt: allCompleted ? DateTime.now() : null,
        );
        
        _checklists[checklistIndex] = updatedChecklist;
        notifyListeners();
      }
    }
  }

  Future<void> deleteChecklist(String checklistId) async {
    _checklists.removeWhere((checklist) => checklist.id == checklistId);
    notifyListeners();
  }

  PremiumChecklistModel? getChecklistByMemberId(String memberId) {
    try {
      return _checklists.firstWhere((checklist) => checklist.memberId == memberId);
    } catch (e) {
      return null;
    }
  }

  List<PremiumChecklistModel> getOverdueChecklists() {
    return _checklists.where((checklist) {
      return !checklist.isCompleted && checklist.daysSinceStart > 7;
    }).toList();
  }

  Map<String, int> getChecklistStats() {
    final total = _checklists.length;
    final completed = _checklists.where((c) => c.isCompleted).length;
    final pending = total - completed;
    final overdue = getOverdueChecklists().length;
    
    return {
      'total': total,
      'completed': completed,
      'pending': pending,
      'overdue': overdue,
    };
  }
}
