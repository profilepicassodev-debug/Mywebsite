import 'user_role.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String? profileImageUrl;
  final DateTime createdAt;
  final DateTime? lastLogin;
  final bool isActive;
  final String membershipType;
  final DateTime joinDate;
  final String? locationId;
  final String? locationName;
  final Map<String, dynamic>? additionalData;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.profileImageUrl,
    required this.createdAt,
    this.lastLogin,
    this.isActive = true,
    this.membershipType = 'basic',
    required this.joinDate,
    this.locationId,
    this.locationName,
    this.additionalData,
  });
  
  /// Check if user is superadmin with access to all locations
  bool get isSuperAdmin => role == UserRole.superadmin;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      role: UserRole.values.firstWhere(
        (role) => role.name == json['role'],
        orElse: () => UserRole.member,
      ),
      profileImageUrl: json['profileImageUrl'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      lastLogin: json['lastLogin'] != null ? DateTime.parse(json['lastLogin']) : null,
      isActive: json['isActive'] ?? true,
      membershipType: json['membershipType'] ?? 'basic',
      joinDate: DateTime.parse(json['joinDate'] ?? DateTime.now().toIso8601String()),
      locationId: json['locationId'] ?? json['location_id'],
      locationName: json['locationName'] ?? json['location_name'],
      additionalData: json['additionalData'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role.name,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt.toIso8601String(),
      'lastLogin': lastLogin?.toIso8601String(),
      'isActive': isActive,
      'membershipType': membershipType,
      'joinDate': joinDate.toIso8601String(),
      'locationId': locationId,
      'locationName': locationName,
      'additionalData': additionalData,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    String? profileImageUrl,
    DateTime? createdAt,
    DateTime? lastLogin,
    bool? isActive,
    String? membershipType,
    DateTime? joinDate,
    String? locationId,
    String? locationName,
    Map<String, dynamic>? additionalData,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      isActive: isActive ?? this.isActive,
      membershipType: membershipType ?? this.membershipType,
      joinDate: joinDate ?? this.joinDate,
      locationId: locationId ?? this.locationId,
      locationName: locationName ?? this.locationName,
      additionalData: additionalData ?? this.additionalData,
    );
  }

  bool hasPermission(String permission) {
    return role.hasPermission(permission);
  }

  bool canAccessMember(String memberId) {
    switch (role) {
      case UserRole.superadmin:
        return true; // Superadmin can access all members across all locations
      case UserRole.admin:
        return true; // Admin can access all members in their location
      case UserRole.trainer:
      case UserRole.nutritionist:
        // In a real app, you'd check if this member is assigned to this trainer/nutritionist
        // For now, we'll allow access to all members in their location
        return true;
      case UserRole.member:
        return id == memberId; // Members can only access their own data
      case UserRole.frontDesk:
        return true; // Front desk can access all members in their location
      case UserRole.caffe:
        return true; // Café staff can access member data for diet management
      case UserRole.ptManager:
      case UserRole.floorSupervisor:
      case UserRole.operations:
      case UserRole.backOffice:
      case UserRole.accountant:
      case UserRole.maintenance:
      case UserRole.housekeeping:
      case UserRole.assistantManager:
      case UserRole.hrm:
        return true;
    }
  }

  bool canEditDietPlan(String planId) {
    switch (role) {
      case UserRole.superadmin:
      case UserRole.admin:
      case UserRole.nutritionist:
        return true;
      case UserRole.trainer:
      case UserRole.member:
      case UserRole.frontDesk:
        return false;
      case UserRole.caffe:
        return true; // Café staff can edit diet plans
      case UserRole.ptManager:
      case UserRole.floorSupervisor:
      case UserRole.operations:
      case UserRole.backOffice:
      case UserRole.accountant:
      case UserRole.maintenance:
      case UserRole.housekeeping:
      case UserRole.assistantManager:
      case UserRole.hrm:
        return false;
    }
  }

  bool canViewStatistics() {
    switch (role) {
      case UserRole.superadmin:
      case UserRole.admin:
      case UserRole.trainer:
      case UserRole.nutritionist:
        return true;
      case UserRole.member:
        return true; // Members can view their own statistics
      case UserRole.frontDesk:
        return true; // Front desk can view statistics
      case UserRole.caffe:
        return true; // Café staff can view statistics
      case UserRole.ptManager:
      case UserRole.floorSupervisor:
      case UserRole.operations:
      case UserRole.backOffice:
      case UserRole.accountant:
      case UserRole.maintenance:
      case UserRole.housekeeping:
      case UserRole.assistantManager:
      case UserRole.hrm:
        return true;
    }
  }
}
