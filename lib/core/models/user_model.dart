class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String membershipType;
  final DateTime joinDate;
  final String profileImage;
  final bool isActive;
  final String? whatsappNumber;
  final String? assignedTrainerId;
  final String? assignedNutritionistId;
  final Map<String, dynamic>? medicalDetails;
  final Map<String, dynamic>? preferences;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.membershipType,
    required this.joinDate,
    required this.profileImage,
    required this.isActive,
    this.whatsappNumber,
    this.assignedTrainerId,
    this.assignedNutritionistId,
    this.medicalDetails,
    this.preferences,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      role: json['role'] ?? '',
      membershipType: json['membershipType'] ?? '',
      joinDate: DateTime.parse(json['joinDate'] ?? DateTime.now().toIso8601String()),
      profileImage: json['profileImage'] ?? '',
      isActive: json['isActive'] ?? true,
      whatsappNumber: json['whatsappNumber'],
      assignedTrainerId: json['assignedTrainerId'],
      assignedNutritionistId: json['assignedNutritionistId'],
      medicalDetails: json['medicalDetails'],
      preferences: json['preferences'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'membershipType': membershipType,
      'joinDate': joinDate.toIso8601String(),
      'profileImage': profileImage,
      'isActive': isActive,
      'whatsappNumber': whatsappNumber,
      'assignedTrainerId': assignedTrainerId,
      'assignedNutritionistId': assignedNutritionistId,
      'medicalDetails': medicalDetails,
      'preferences': preferences,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? membershipType,
    DateTime? joinDate,
    String? profileImage,
    bool? isActive,
    String? whatsappNumber,
    String? assignedTrainerId,
    String? assignedNutritionistId,
    Map<String, dynamic>? medicalDetails,
    Map<String, dynamic>? preferences,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      membershipType: membershipType ?? this.membershipType,
      joinDate: joinDate ?? this.joinDate,
      profileImage: profileImage ?? this.profileImage,
      isActive: isActive ?? this.isActive,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      assignedTrainerId: assignedTrainerId ?? this.assignedTrainerId,
      assignedNutritionistId: assignedNutritionistId ?? this.assignedNutritionistId,
      medicalDetails: medicalDetails ?? this.medicalDetails,
      preferences: preferences ?? this.preferences,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
