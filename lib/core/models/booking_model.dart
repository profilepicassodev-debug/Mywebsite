class BookingModel {
  final String id;
  final String userId;
  final String userName;
  final String type;
  final DateTime date;
  final String time;
  final int duration; // in minutes
  final String status;
  final String? notes;
  final DateTime createdAt;
  final String? assignedStaffId;
  final String? assignedStaffName;
  final double? price;
  final String? paymentStatus;

  BookingModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.type,
    required this.date,
    required this.time,
    required this.duration,
    required this.status,
    this.notes,
    required this.createdAt,
    this.assignedStaffId,
    this.assignedStaffName,
    this.price,
    this.paymentStatus,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] ?? '',
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? '',
      type: json['type'] ?? '',
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      time: json['time'] ?? '',
      duration: json['duration'] ?? 60,
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      assignedStaffId: json['assignedStaffId'],
      assignedStaffName: json['assignedStaffName'],
      price: json['price']?.toDouble(),
      paymentStatus: json['paymentStatus'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'type': type,
      'date': date.toIso8601String(),
      'time': time,
      'duration': duration,
      'status': status,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'assignedStaffId': assignedStaffId,
      'assignedStaffName': assignedStaffName,
      'price': price,
      'paymentStatus': paymentStatus,
    };
  }

  BookingModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? type,
    DateTime? date,
    String? time,
    int? duration,
    String? status,
    String? notes,
    DateTime? createdAt,
    String? assignedStaffId,
    String? assignedStaffName,
    double? price,
    String? paymentStatus,
  }) {
    return BookingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      type: type ?? this.type,
      date: date ?? this.date,
      time: time ?? this.time,
      duration: duration ?? this.duration,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      assignedStaffId: assignedStaffId ?? this.assignedStaffId,
      assignedStaffName: assignedStaffName ?? this.assignedStaffName,
      price: price ?? this.price,
      paymentStatus: paymentStatus ?? this.paymentStatus,
    );
  }

  @override
  String toString() {
    return 'BookingModel(id: $id, userName: $userName, type: $type, date: $date)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BookingModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
