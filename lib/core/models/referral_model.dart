class ReferralModel {
  final String id;
  final String? referrerName;
  final String? referrerPhone;
  final String? referrerEmail;
  final String? referredName;
  final String? referredPhone;
  final String? referredEmail;
  final String? referralType;
  final String status; // pending, successful, failed
  final String? notes;
  final double? rewardAmount;
  final String? rewardStatus;
  final String? rewardType;
  final String? rewardDetails;
  final DateTime? rewardDate;
  final String? assignedBy;
  final String? referringMemberId;
  final String? referringMemberName;
  final String? referredMemberId;
  final String? referredMemberName;
  final String? referredMemberPhone;
  final DateTime? referralDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ReferralModel({
    required this.id,
    this.referrerName,
    this.referrerPhone,
    this.referrerEmail,
    this.referredName,
    this.referredPhone,
    this.referredEmail,
    this.referralType,
    required this.status,
    this.notes,
    this.rewardAmount,
    this.rewardStatus,
    this.rewardType,
    this.rewardDetails,
    this.rewardDate,
    this.assignedBy,
    this.referringMemberId,
    this.referringMemberName,
    this.referredMemberId,
    this.referredMemberName,
    this.referredMemberPhone,
    this.referralDate,
    this.createdAt,
    this.updatedAt,
  });

  factory ReferralModel.fromJson(Map<String, dynamic> json) {
    return ReferralModel(
      id: json['id'] ?? '',
      referrerName: json['referrerName'],
      referrerPhone: json['referrerPhone'],
      referrerEmail: json['referrerEmail'],
      referredName: json['referredName'],
      referredPhone: json['referredPhone'],
      referredEmail: json['referredEmail'],
      referralType: json['referralType'],
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      rewardAmount: json['rewardAmount']?.toDouble(),
      rewardStatus: json['rewardStatus'],
      rewardType: json['rewardType'],
      rewardDetails: json['rewardDetails'],
      rewardDate: json['rewardDate'] != null 
          ? DateTime.parse(json['rewardDate']) 
          : null,
      assignedBy: json['assignedBy'],
      referringMemberId: json['referringMemberId'],
      referringMemberName: json['referringMemberName'],
      referredMemberId: json['referredMemberId'],
      referredMemberName: json['referredMemberName'],
      referredMemberPhone: json['referredMemberPhone'],
      referralDate: json['referralDate'] != null 
          ? DateTime.parse(json['referralDate']) 
          : null,
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : null,
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'referrerName': referrerName,
      'referrerPhone': referrerPhone,
      'referrerEmail': referrerEmail,
      'referredName': referredName,
      'referredPhone': referredPhone,
      'referredEmail': referredEmail,
      'referralType': referralType,
      'status': status,
      'notes': notes,
      'rewardAmount': rewardAmount,
      'rewardStatus': rewardStatus,
      'rewardType': rewardType,
      'rewardDetails': rewardDetails,
      'rewardDate': rewardDate?.toIso8601String(),
      'assignedBy': assignedBy,
      'referringMemberId': referringMemberId,
      'referringMemberName': referringMemberName,
      'referredMemberId': referredMemberId,
      'referredMemberName': referredMemberName,
      'referredMemberPhone': referredMemberPhone,
      'referralDate': referralDate?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  ReferralModel copyWith({
    String? id,
    String? referrerName,
    String? referrerPhone,
    String? referrerEmail,
    String? referredName,
    String? referredPhone,
    String? referredEmail,
    String? referralType,
    String? status,
    String? notes,
    double? rewardAmount,
    String? rewardStatus,
    String? rewardType,
    String? rewardDetails,
    DateTime? rewardDate,
    String? assignedBy,
    String? referringMemberId,
    String? referringMemberName,
    String? referredMemberId,
    String? referredMemberName,
    String? referredMemberPhone,
    DateTime? referralDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReferralModel(
      id: id ?? this.id,
      referrerName: referrerName ?? this.referrerName,
      referrerPhone: referrerPhone ?? this.referrerPhone,
      referrerEmail: referrerEmail ?? this.referrerEmail,
      referredName: referredName ?? this.referredName,
      referredPhone: referredPhone ?? this.referredPhone,
      referredEmail: referredEmail ?? this.referredEmail,
      referralType: referralType ?? this.referralType,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      rewardAmount: rewardAmount ?? this.rewardAmount,
      rewardStatus: rewardStatus ?? this.rewardStatus,
      rewardType: rewardType ?? this.rewardType,
      rewardDetails: rewardDetails ?? this.rewardDetails,
      rewardDate: rewardDate ?? this.rewardDate,
      assignedBy: assignedBy ?? this.assignedBy,
      referringMemberId: referringMemberId ?? this.referringMemberId,
      referringMemberName: referringMemberName ?? this.referringMemberName,
      referredMemberId: referredMemberId ?? this.referredMemberId,
      referredMemberName: referredMemberName ?? this.referredMemberName,
      referredMemberPhone: referredMemberPhone ?? this.referredMemberPhone,
      referralDate: referralDate ?? this.referralDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
