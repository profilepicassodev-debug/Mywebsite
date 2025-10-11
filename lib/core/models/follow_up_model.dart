class FollowUpModel {
  final String id;
  final String memberId;
  final String memberName;
  final String? membershipId;
  final String? type;
  final String status; // pending, completed, overdue
  final String? outcome; // followed, not_followed, no_answer, etc.
  final String? notes;
  final String? comments;
  final DateTime? date;
  final DateTime? promisedRejoinDate;
  final String? assignedCounselor;
  final String? counselorName;
  final String? counselorId;
  final String? callingNumber;
  final DateTime? followUpDate;
  final DateTime createdAt;
  final DateTime? completedAt;

  FollowUpModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    this.membershipId,
    this.type,
    required this.status,
    this.outcome,
    this.notes,
    this.comments,
    this.date,
    this.promisedRejoinDate,
    this.assignedCounselor,
    this.counselorName,
    this.counselorId,
    this.callingNumber,
    this.followUpDate,
    required this.createdAt,
    this.completedAt,
  });

  factory FollowUpModel.fromJson(Map<String, dynamic> json) {
    return FollowUpModel(
      id: json['id'] ?? '',
      memberId: json['memberId'] ?? '',
      memberName: json['memberName'] ?? '',
      membershipId: json['membershipId'],
      type: json['type'],
      status: json['status'] ?? 'pending',
      outcome: json['outcome'],
      notes: json['notes'],
      comments: json['comments'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      promisedRejoinDate: json['promisedRejoinDate'] != null 
          ? DateTime.parse(json['promisedRejoinDate']) 
          : null,
      assignedCounselor: json['assignedCounselor'],
      counselorName: json['counselorName'],
      counselorId: json['counselorId'],
      callingNumber: json['callingNumber'],
      followUpDate: json['followUpDate'] != null 
          ? DateTime.parse(json['followUpDate']) 
          : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      completedAt: json['completedAt'] != null 
          ? DateTime.parse(json['completedAt']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'memberId': memberId,
      'memberName': memberName,
      'membershipId': membershipId,
      'type': type,
      'status': status,
      'outcome': outcome,
      'notes': notes,
      'comments': comments,
      'date': date?.toIso8601String(),
      'promisedRejoinDate': promisedRejoinDate?.toIso8601String(),
      'assignedCounselor': assignedCounselor,
      'counselorName': counselorName,
      'counselorId': counselorId,
      'callingNumber': callingNumber,
      'followUpDate': followUpDate?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  FollowUpModel copyWith({
    String? id,
    String? memberId,
    String? memberName,
    String? membershipId,
    String? type,
    String? status,
    String? outcome,
    String? notes,
    String? comments,
    DateTime? date,
    DateTime? promisedRejoinDate,
    String? assignedCounselor,
    String? counselorName,
    String? counselorId,
    String? callingNumber,
    DateTime? followUpDate,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return FollowUpModel(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      memberName: memberName ?? this.memberName,
      membershipId: membershipId ?? this.membershipId,
      type: type ?? this.type,
      status: status ?? this.status,
      outcome: outcome ?? this.outcome,
      notes: notes ?? this.notes,
      comments: comments ?? this.comments,
      date: date ?? this.date,
      promisedRejoinDate: promisedRejoinDate ?? this.promisedRejoinDate,
      assignedCounselor: assignedCounselor ?? this.assignedCounselor,
      counselorName: counselorName ?? this.counselorName,
      counselorId: counselorId ?? this.counselorId,
      callingNumber: callingNumber ?? this.callingNumber,
      followUpDate: followUpDate ?? this.followUpDate,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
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
