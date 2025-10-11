class EnquiryModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String whatsappNumber;
  final String enquiryType;
  final String message;
  final String status; // pending, contacted, converted, closed
  final String? assignedCounselorId;
  final String? assignedCounselorName;
  final DateTime createdAt;
  final DateTime? lastContactDate;
  final String? notes;
  final bool isAutoAssigned;
  final String? source; // website, walk-in, referral, etc.

  EnquiryModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.whatsappNumber,
    required this.enquiryType,
    required this.message,
    required this.status,
    this.assignedCounselorId,
    this.assignedCounselorName,
    required this.createdAt,
    this.lastContactDate,
    this.notes,
    required this.isAutoAssigned,
    this.source,
  });

  factory EnquiryModel.fromJson(Map<String, dynamic> json) {
    return EnquiryModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      whatsappNumber: json['whatsappNumber'] ?? '',
      enquiryType: json['enquiryType'] ?? '',
      message: json['message'] ?? '',
      status: json['status'] ?? 'pending',
      assignedCounselorId: json['assignedCounselorId'],
      assignedCounselorName: json['assignedCounselorName'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      lastContactDate: json['lastContactDate'] != null 
          ? DateTime.parse(json['lastContactDate']) 
          : null,
      notes: json['notes'],
      isAutoAssigned: json['isAutoAssigned'] ?? false,
      source: json['source'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'whatsappNumber': whatsappNumber,
      'enquiryType': enquiryType,
      'message': message,
      'status': status,
      'assignedCounselorId': assignedCounselorId,
      'assignedCounselorName': assignedCounselorName,
      'createdAt': createdAt.toIso8601String(),
      'lastContactDate': lastContactDate?.toIso8601String(),
      'notes': notes,
      'isAutoAssigned': isAutoAssigned,
      'source': source,
    };
  }

  EnquiryModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? whatsappNumber,
    String? enquiryType,
    String? message,
    String? status,
    String? assignedCounselorId,
    String? assignedCounselorName,
    DateTime? createdAt,
    DateTime? lastContactDate,
    String? notes,
    bool? isAutoAssigned,
    String? source,
  }) {
    return EnquiryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      enquiryType: enquiryType ?? this.enquiryType,
      message: message ?? this.message,
      status: status ?? this.status,
      assignedCounselorId: assignedCounselorId ?? this.assignedCounselorId,
      assignedCounselorName: assignedCounselorName ?? this.assignedCounselorName,
      createdAt: createdAt ?? this.createdAt,
      lastContactDate: lastContactDate ?? this.lastContactDate,
      notes: notes ?? this.notes,
      isAutoAssigned: isAutoAssigned ?? this.isAutoAssigned,
      source: source ?? this.source,
    );
  }

  @override
  String toString() {
    return 'EnquiryModel(id: $id, name: $name, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EnquiryModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
