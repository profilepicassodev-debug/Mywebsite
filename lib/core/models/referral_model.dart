class ReferralModel {
  final String id;
  final String referringMemberId;
  final String referringMemberName;
  final String referredMemberId;
  final String referredMemberName;
  final String referredMemberPhone;
  final DateTime referralDate;
  final String status; // pending, successful, failed
  final String? rewardType; // membership_extension, accessory_gift
  final String? rewardDetails;
  final DateTime? rewardDate;
  final String? assignedBy;
  final String? notes;

  ReferralModel({
    required this.id,
    required this.referringMemberId,
    required this.referringMemberName,
    required this.referredMemberId,
    required this.referredMemberName,
    required this.referredMemberPhone,
    required this.referralDate,
    required this.status,
    this.rewardType,
    this.rewardDetails,
    this.rewardDate,
    this.assignedBy,
    this.notes,
  });

  factory ReferralModel.fromJson(Map<String, dynamic> json) {
    return ReferralModel(
      id: json['id'] ?? '',
      referringMemberId: json['referringMemberId'] ?? '',
      referringMemberName: json['referringMemberName'] ?? '',
      referredMemberId: json['referredMemberId'] ?? '',
      referredMemberName: json['referredMemberName'] ?? '',
      referredMemberPhone: json['referredMemberPhone'] ?? '',
      referralDate: DateTime.parse(json['referralDate'] ?? DateTime.now().toIso8601String()),
      status: json['status'] ?? 'pending',
      rewardType: json['rewardType'],
      rewardDetails: json['rewardDetails'],
      rewardDate: json['rewardDate'] != null 
          ? DateTime.parse(json['rewardDate']) 
          : null,
      assignedBy: json['assignedBy'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'referringMemberId': referringMemberId,
      'referringMemberName': referringMemberName,
      'referredMemberId': referredMemberId,
      'referredMemberName': referredMemberName,
      'referredMemberPhone': referredMemberPhone,
      'referralDate': referralDate.toIso8601String(),
      'status': status,
      'rewardType': rewardType,
      'rewardDetails': rewardDetails,
      'rewardDate': rewardDate?.toIso8601String(),
      'assignedBy': assignedBy,
      'notes': notes,
    };
  }

  ReferralModel copyWith({
    String? id,
    String? referringMemberId,
    String? referringMemberName,
    String? referredMemberId,
    String? referredMemberName,
    String? referredMemberPhone,
    DateTime? referralDate,
    String? status,
    String? rewardType,
    String? rewardDetails,
    DateTime? rewardDate,
    String? assignedBy,
    String? notes,
  }) {
    return ReferralModel(
      id: id ?? this.id,
      referringMemberId: referringMemberId ?? this.referringMemberId,
      referringMemberName: referringMemberName ?? this.referringMemberName,
      referredMemberId: referredMemberId ?? this.referredMemberId,
      referredMemberName: referredMemberName ?? this.referredMemberName,
      referredMemberPhone: referredMemberPhone ?? this.referredMemberPhone,
      referralDate: referralDate ?? this.referralDate,
      status: status ?? this.status,
      rewardType: rewardType ?? this.rewardType,
      rewardDetails: rewardDetails ?? this.rewardDetails,
      rewardDate: rewardDate ?? this.rewardDate,
      assignedBy: assignedBy ?? this.assignedBy,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() {
    return 'ReferralModel(id: $id, referringMemberName: $referringMemberName, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReferralModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class AccessoryItemModel {
  final String id;
  final String name;
  final String description;
  final double? price;
  final int stock;
  final bool isActive;
  final DateTime createdAt;

  AccessoryItemModel({
    required this.id,
    required this.name,
    required this.description,
    this.price,
    required this.stock,
    required this.isActive,
    required this.createdAt,
  });

  factory AccessoryItemModel.fromJson(Map<String, dynamic> json) {
    return AccessoryItemModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: json['price']?.toDouble(),
      stock: json['stock'] ?? 0,
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  AccessoryItemModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    int? stock,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return AccessoryItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'AccessoryItemModel(id: $id, name: $name, stock: $stock)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AccessoryItemModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
