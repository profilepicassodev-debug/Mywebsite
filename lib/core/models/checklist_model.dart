class ChecklistItemModel {
  final String id;
  final String name;
  final String description;
  final bool isCompleted;
  final DateTime? completedAt;
  final String? completedBy;
  final String? notes;
  final DateTime createdAt;

  ChecklistItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.isCompleted,
    this.completedAt,
    this.completedBy,
    this.notes,
    required this.createdAt,
  });

  factory ChecklistItemModel.fromJson(Map<String, dynamic> json) {
    return ChecklistItemModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
      completedAt: json['completedAt'] != null 
          ? DateTime.parse(json['completedAt']) 
          : null,
      completedBy: json['completedBy'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
      'completedBy': completedBy,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  ChecklistItemModel copyWith({
    String? id,
    String? name,
    String? description,
    bool? isCompleted,
    DateTime? completedAt,
    String? completedBy,
    String? notes,
    DateTime? createdAt,
  }) {
    return ChecklistItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      completedBy: completedBy ?? this.completedBy,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'ChecklistItemModel(id: $id, name: $name, isCompleted: $isCompleted)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChecklistItemModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class PremiumChecklistModel {
  final String id;
  final String? memberName;
  final String? membershipId;
  final String? memberId;
  final List<ChecklistItemModel> items;
  final String? status;
  final bool isCompleted;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;
  final int daysSinceStart;

  PremiumChecklistModel({
    required this.id,
    this.memberName,
    this.membershipId,
    this.memberId,
    required this.items,
    this.status,
    this.isCompleted = false,
    this.createdAt,
    this.updatedAt,
    this.completedAt,
    this.daysSinceStart = 0,
  });

  factory PremiumChecklistModel.fromJson(Map<String, dynamic> json) {
    return PremiumChecklistModel(
      id: json['id'] ?? '',
      memberName: json['memberName'],
      membershipId: json['membershipId'],
      memberId: json['memberId'],
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => ChecklistItemModel.fromJson(item))
          .toList() ?? [],
      status: json['status'],
      isCompleted: json['isCompleted'] ?? false,
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : null,
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt']) 
          : null,
      completedAt: json['completedAt'] != null 
          ? DateTime.parse(json['completedAt']) 
          : null,
      daysSinceStart: json['daysSinceStart'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'memberName': memberName,
      'membershipId': membershipId,
      'memberId': memberId,
      'items': items.map((item) => item.toJson()).toList(),
      'status': status,
      'isCompleted': isCompleted,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'daysSinceStart': daysSinceStart,
    };
  }

  PremiumChecklistModel copyWith({
    String? id,
    String? memberName,
    String? membershipId,
    String? memberId,
    List<ChecklistItemModel>? items,
    String? status,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    int? daysSinceStart,
  }) {
    return PremiumChecklistModel(
      id: id ?? this.id,
      memberName: memberName ?? this.memberName,
      membershipId: membershipId ?? this.membershipId,
      memberId: memberId ?? this.memberId,
      items: items ?? this.items,
      status: status ?? this.status,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      daysSinceStart: daysSinceStart ?? this.daysSinceStart,
    );
  }

  @override
  String toString() {
    return 'PremiumChecklistModel(id: $id, memberName: $memberName, isCompleted: $isCompleted)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PremiumChecklistModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
