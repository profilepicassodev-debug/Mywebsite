class FollowUpModel {
  final String id;
  final String memberId;
  final String memberName;
  final String counselorId;
  final String counselorName;
  final String callingNumber;
  final DateTime followUpDate;
  final String status; // pending, completed, overdue
  final String? comments;
  final DateTime? promisedRejoinDate;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? outcome; // followed, not_followed, no_answer, etc.

  FollowUpModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.counselorId,
    required this.counselorName,
    required this.callingNumber,
    required this.followUpDate,
    required this.status,
    this.comments,
    this.promisedRejoinDate,
    required this.createdAt,
    this.completedAt,
    this.outcome,
  });

  factory FollowUpModel.fromJson(Map<String, dynamic> json) {
    return FollowUpModel(
      id: json['id'] ?? '',
      memberId: json['memberId'] ?? '',
      memberName: json['memberName'] ?? '',
      counselorId: json['counselorId'] ?? '',
      counselorName: json['counselorName'] ?? '',
      callingNumber: json['callingNumber'] ?? '',
      followUpDate: DateTime.parse(json['followUpDate'] ?? DateTime.now().toIso8601String()),
      status: json['status'] ?? 'pending',
      comments: json['comments'],
      promisedRejoinDate: json['promisedRejoinDate'] != null 
          ? DateTime.parse(json['promisedRejoinDate']) 
          : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      completedAt: json['completedAt'] != null 
          ? DateTime.parse(json['completedAt']) 
          : null,
      outcome: json['outcome'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'memberId': memberId,
      'memberName': memberName,
      'counselorId': counselorId,
      'counselorName': counselorName,
      'callingNumber': callingNumber,
      'followUpDate': followUpDate.toIso8601String(),
      'status': status,
      'comments': comments,
      'promisedRejoinDate': promisedRejoinDate?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'outcome': outcome,
    };
  }

  FollowUpModel copyWith({
    String? id,
    String? memberId,
    String? memberName,
    String? counselorId,
    String? counselorName,
    String? callingNumber,
    DateTime? followUpDate,
    String? status,
    String? comments,
    DateTime? promisedRejoinDate,
    DateTime? createdAt,
    DateTime? completedAt,
    String? outcome,
  }) {
    return FollowUpModel(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      memberName: memberName ?? this.memberName,
      counselorId: counselorId ?? this.counselorId,
      counselorName: counselorName ?? this.counselorName,
      callingNumber: callingNumber ?? this.callingNumber,
      followUpDate: followUpDate ?? this.followUpDate,
      status: status ?? this.status,
      comments: comments ?? this.comments,
      promisedRejoinDate: promisedRejoinDate ?? this.promisedRejoinDate,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      outcome: outcome ?? this.outcome,
    );
  }

  @override
  String toString() {
    return 'FollowUpModel(id: $id, memberName: $memberName, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FollowUpModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
