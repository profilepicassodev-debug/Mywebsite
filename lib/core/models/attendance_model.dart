class AttendanceModel {
  final String id;
  final String userId;
  final String userName;
  final DateTime date;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String status; // present, absent, late, excused
  final int duration; // in minutes
  final String? notes;
  final String? location;
  final Map<String, dynamic>? metadata;
  
  // Additional properties for follow-up system
  final String? memberId;
  final String? memberName;
  final String? membershipId;
  final DateTime? lastAttendanceDate;
  final String? assignedCounselor;

  AttendanceModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    required this.status,
    required this.duration,
    this.notes,
    this.location,
    this.metadata,
    this.memberId,
    this.memberName,
    this.membershipId,
    this.lastAttendanceDate,
    this.assignedCounselor,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      checkInTime: json['checkInTime'] != null 
          ? DateTime.parse(json['checkInTime']) 
          : null,
      checkOutTime: json['checkOutTime'] != null 
          ? DateTime.parse(json['checkOutTime']) 
          : null,
      status: json['status'] ?? 'present',
      duration: json['duration'] ?? 0,
      notes: json['notes'],
      location: json['location'],
      metadata: json['metadata'],
      memberId: json['memberId'],
      memberName: json['memberName'],
      membershipId: json['membershipId'],
      lastAttendanceDate: json['lastAttendanceDate'] != null 
          ? DateTime.parse(json['lastAttendanceDate']) 
          : null,
      assignedCounselor: json['assignedCounselor'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'date': date.toIso8601String(),
      'checkInTime': checkInTime?.toIso8601String(),
      'checkOutTime': checkOutTime?.toIso8601String(),
      'status': status,
      'duration': duration,
      'notes': notes,
      'location': location,
      'metadata': metadata,
      'memberId': memberId,
      'memberName': memberName,
      'membershipId': membershipId,
      'lastAttendanceDate': lastAttendanceDate?.toIso8601String(),
      'assignedCounselor': assignedCounselor,
    };
  }

  AttendanceModel copyWith({
    String? id,
    String? userId,
    String? userName,
    DateTime? date,
    DateTime? checkInTime,
    DateTime? checkOutTime,
    String? status,
    int? duration,
    String? notes,
    String? location,
    Map<String, dynamic>? metadata,
    String? memberId,
    String? memberName,
    String? membershipId,
    DateTime? lastAttendanceDate,
    String? assignedCounselor,
  }) {
    return AttendanceModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      date: date ?? this.date,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      status: status ?? this.status,
      duration: duration ?? this.duration,
      notes: notes ?? this.notes,
      location: location ?? this.location,
      metadata: metadata ?? this.metadata,
      memberId: memberId ?? this.memberId,
      memberName: memberName ?? this.memberName,
      membershipId: membershipId ?? this.membershipId,
      lastAttendanceDate: lastAttendanceDate ?? this.lastAttendanceDate,
      assignedCounselor: assignedCounselor ?? this.assignedCounselor,
    );
  }

  // Check if user is currently checked in
  bool get isCheckedIn => checkInTime != null && checkOutTime == null;

  // Get formatted duration
  String get formattedDuration {
    final hours = duration ~/ 60;
    final minutes = duration % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  // Get formatted check-in time
  String get formattedCheckInTime {
    if (checkInTime == null) return 'Not checked in';
    return '${checkInTime!.hour.toString().padLeft(2, '0')}:${checkInTime!.minute.toString().padLeft(2, '0')}';
  }

  // Get formatted check-out time
  String get formattedCheckOutTime {
    if (checkOutTime == null) return 'Not checked out';
    return '${checkOutTime!.hour.toString().padLeft(2, '0')}:${checkOutTime!.minute.toString().padLeft(2, '0')}';
  }

  @override
  String toString() {
    return 'AttendanceModel(id: $id, userName: $userName, date: $date, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AttendanceModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
