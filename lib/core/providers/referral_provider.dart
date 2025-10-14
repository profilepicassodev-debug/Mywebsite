import 'package:flutter/foundation.dart';
import '../models/referral_model.dart';

class ReferralProvider extends ChangeNotifier {
  List<ReferralModel> _referrals = [];
  List<AccessoryItemModel> _accessoryItems = [];
  bool _isLoading = false;
  String _statusFilter = 'all';
  String _rewardFilter = 'all';

  List<ReferralModel> get referrals => _referrals;
  List<AccessoryItemModel> get accessoryItems => _accessoryItems;
  bool get isLoading => _isLoading;
  String get statusFilter => _statusFilter;
  String get rewardFilter => _rewardFilter;

  List<ReferralModel> get filteredReferrals {
    List<ReferralModel> filtered = _referrals;

    if (_statusFilter != 'all') {
      filtered = filtered.where((referral) => referral.status == _statusFilter).toList();
    }

    if (_rewardFilter != 'all') {
      if (_rewardFilter == 'rewarded') {
        filtered = filtered.where((referral) => referral.rewardType != null).toList();
      } else if (_rewardFilter == 'not_rewarded') {
        filtered = filtered.where((referral) => referral.rewardType == null).toList();
      }
    }

    return filtered;
  }

  List<ReferralModel> get pendingReferrals {
    return _referrals.where((referral) => referral.status == 'pending').toList();
  }

  List<ReferralModel> get successfulReferrals {
    return _referrals.where((referral) => referral.status == 'successful').toList();
  }

  List<ReferralModel> getReferralsByMember(String memberId) {
    return _referrals.where((referral) => referral.referringMemberId == memberId).toList();
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setRewardFilter(String reward) {
    _rewardFilter = reward;
    notifyListeners();
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> loadReferrals() async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 1));

    _referrals = [
      ReferralModel(
        id: '1',
        referringMemberId: 'member1',
        referringMemberName: 'John Doe',
        referredMemberId: 'member2',
        referredMemberName: 'Jane Smith',
        referredMemberPhone: '+1234567890',
        referralDate: DateTime.now().subtract(const Duration(days: 5)),
        status: 'successful',
        rewardType: 'membership_extension',
        rewardDetails: '30 days extension',
        rewardDate: DateTime.now().subtract(const Duration(days: 2)),
        assignedBy: 'Admin',
        notes: 'Member successfully joined',
      ),
      ReferralModel(
        id: '2',
        referringMemberId: 'member3',
        referringMemberName: 'Bob Wilson',
        referredMemberId: 'member4',
        referredMemberName: 'Alice Brown',
        referredMemberPhone: '+1234567891',
        referralDate: DateTime.now().subtract(const Duration(days: 3)),
        status: 'pending',
        notes: 'Waiting for member to join',
      ),
      ReferralModel(
        id: '3',
        referringMemberId: 'member5',
        referringMemberName: 'Mike Johnson',
        referredMemberId: 'member6',
        referredMemberName: 'Sarah Davis',
        referredMemberPhone: '+1234567892',
        referralDate: DateTime.now().subtract(const Duration(days: 7)),
        status: 'successful',
        rewardType: 'accessory_gift',
        rewardDetails: 'Protein Shaker',
        rewardDate: DateTime.now().subtract(const Duration(days: 1)),
        assignedBy: 'Staff',
        notes: 'Gift delivered',
      ),
    ];

    _accessoryItems = [
      AccessoryItemModel(
        id: '1',
        name: 'Protein Shaker',
        description: 'High-quality protein shaker bottle',
        price: 15.99,
        stock: 50,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      AccessoryItemModel(
        id: '2',
        name: 'Gym Towel',
        description: 'Premium gym towel',
        price: 12.99,
        stock: 30,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      AccessoryItemModel(
        id: '3',
        name: 'Water Bottle',
        description: 'Insulated water bottle',
        price: 19.99,
        stock: 25,
        isActive: true,
        createdAt: DateTime.now(),
      ),
      AccessoryItemModel(
        id: '4',
        name: 'Gym Bag',
        description: 'Durable gym bag',
        price: 29.99,
        stock: 15,
        isActive: true,
        createdAt: DateTime.now(),
      ),
    ];

    setLoading(false);
  }

  Future<void> addReferral(ReferralModel referral) async {
    _referrals.add(referral);
    notifyListeners();
  }

  Future<void> updateReferral(String id, ReferralModel updatedReferral) async {
    final index = _referrals.indexWhere((referral) => referral.id == id);
    if (index != -1) {
      _referrals[index] = updatedReferral;
      notifyListeners();
    }
  }

  Future<void> markReferralAsSuccessful(String referralId, String rewardType, String rewardDetails, String assignedBy) async {
    final referral = _referrals.firstWhere((r) => r.id == referralId);
    final updatedReferral = referral.copyWith(
      status: 'successful',
      rewardType: rewardType,
      rewardDetails: rewardDetails,
      rewardDate: DateTime.now(),
      assignedBy: assignedBy,
    );
    await updateReferral(referralId, updatedReferral);
  }

  Future<void> assignAccessoryReward(String referralId, String accessoryId, String assignedBy) async {
    final accessory = _accessoryItems.firstWhere((item) => item.id == accessoryId);
    final referral = _referrals.firstWhere((r) => r.id == referralId);
    
    final updatedReferral = referral.copyWith(
      status: 'successful',
      rewardType: 'accessory_gift',
      rewardDetails: accessory.name,
      rewardDate: DateTime.now(),
      assignedBy: assignedBy,
    );
    
    await updateReferral(referralId, updatedReferral);
    
    // Update stock
    final updatedAccessory = accessory.copyWith(stock: accessory.stock - 1);
    final accessoryIndex = _accessoryItems.indexWhere((item) => item.id == accessoryId);
    if (accessoryIndex != -1) {
      _accessoryItems[accessoryIndex] = updatedAccessory;
    }
    
    notifyListeners();
  }

  Future<void> assignMembershipExtension(String referralId, int days, String assignedBy) async {
    final referral = _referrals.firstWhere((r) => r.id == referralId);
    final updatedReferral = referral.copyWith(
      status: 'successful',
      rewardType: 'membership_extension',
      rewardDetails: '$days days extension',
      rewardDate: DateTime.now(),
      assignedBy: assignedBy,
    );
    await updateReferral(referralId, updatedReferral);
  }

  Future<void> addAccessoryItem(AccessoryItemModel item) async {
    _accessoryItems.add(item);
    notifyListeners();
  }

  Future<void> updateAccessoryItem(String id, AccessoryItemModel updatedItem) async {
    final index = _accessoryItems.indexWhere((item) => item.id == id);
    if (index != -1) {
      _accessoryItems[index] = updatedItem;
      notifyListeners();
    }
  }

  Future<void> deleteAccessoryItem(String id) async {
    _accessoryItems.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Map<String, int> getReferralStats() {
    final total = _referrals.length;
    final successful = _referrals.where((r) => r.status == 'successful').length;
    final pending = _referrals.where((r) => r.status == 'pending').length;
    final failed = _referrals.where((r) => r.status == 'failed').length;
    
    return {
      'total': total,
      'successful': successful,
      'pending': pending,
      'failed': failed,
    };
  }

  Map<String, int> getRewardStats() {
    final membershipExtensions = _referrals.where((r) => r.rewardType == 'membership_extension').length;
    final accessoryGifts = _referrals.where((r) => r.rewardType == 'accessory_gift').length;
    
    return {
      'membership_extensions': membershipExtensions,
      'accessory_gifts': accessoryGifts,
    };
  }
}
