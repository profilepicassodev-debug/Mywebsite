class MembershipFreezeModel {
  final String id;
  final String memberId;
  final String memberName;
  final String membershipId;
  final String reason;
  final String? description;
  final DateTime startDate;
  final DateTime endDate;
  final String status; // pending, approved, active, expired, rejected
  final String? uploadedDocumentPath;
  final String? uploadedDocumentName;
  final String? comments;
  final String? approvedBy;
  final DateTime? approvedAt;
  final DateTime createdAt;
  final int freezeDurationDays;

  MembershipFreezeModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.membershipId,
    required this.reason,
    this.description,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.uploadedDocumentPath,
    this.uploadedDocumentName,
    this.comments,
    this.approvedBy,
    this.approvedAt,
    required this.createdAt,
    required this.freezeDurationDays,
  });

  factory MembershipFreezeModel.fromJson(Map<String, dynamic> json) {
    return MembershipFreezeModel(
      id: json['id'] ?? '',
      memberId: json['memberId'] ?? '',
      memberName: json['memberName'] ?? '',
      membershipId: json['membershipId'] ?? '',
      reason: json['reason'] ?? '',
      description: json['description'],
      startDate: DateTime.parse(json['startDate'] ?? DateTime.now().toIso8601String()),
      endDate: DateTime.parse(json['endDate'] ?? DateTime.now().toIso8601String()),
      status: json['status'] ?? 'pending',
      uploadedDocumentPath: json['uploadedDocumentPath'],
      uploadedDocumentName: json['uploadedDocumentName'],
      comments: json['comments'],
      approvedBy: json['approvedBy'],
      approvedAt: json['approvedAt'] != null 
          ? DateTime.parse(json['approvedAt']) 
          : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      freezeDurationDays: json['freezeDurationDays'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'memberId': memberId,
      'memberName': memberName,
      'membershipId': membershipId,
      'reason': reason,
      'description': description,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'status': status,
      'uploadedDocumentPath': uploadedDocumentPath,
      'uploadedDocumentName': uploadedDocumentName,
      'comments': comments,
      'approvedBy': approvedBy,
      'approvedAt': approvedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'freezeDurationDays': freezeDurationDays,
    };
  }

  MembershipFreezeModel copyWith({
    String? id,
    String? memberId,
    String? memberName,
    String? membershipId,
    String? reason,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    String? uploadedDocumentPath,
    String? uploadedDocumentName,
    String? comments,
    String? approvedBy,
    DateTime? approvedAt,
    DateTime? createdAt,
    int? freezeDurationDays,
  }) {
    return MembershipFreezeModel(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      memberName: memberName ?? this.memberName,
      membershipId: membershipId ?? this.membershipId,
      reason: reason ?? this.reason,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      uploadedDocumentPath: uploadedDocumentPath ?? this.uploadedDocumentPath,
      uploadedDocumentName: uploadedDocumentName ?? this.uploadedDocumentName,
      comments: comments ?? this.comments,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      createdAt: createdAt ?? this.createdAt,
      freezeDurationDays: freezeDurationDays ?? this.freezeDurationDays,
    );
  }

  @override
  String toString() {
    return 'MembershipFreezeModel(id: $id, memberName: $memberName, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MembershipFreezeModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
