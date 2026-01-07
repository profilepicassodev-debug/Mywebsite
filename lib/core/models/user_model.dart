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
  final bool requiresPasswordChange;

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
    this.requiresPasswordChange = false,
  });
  
  /// Check if user is superadmin with access to all locations
  bool get isSuperAdmin => role == UserRole.superadmin;

  // Helper to parse role from various formats
  static UserRole _parseRole(dynamic roleData) {
    if (roleData == null) return UserRole.member;
    
    String roleStr = roleData.toString().toLowerCase().trim();
    
    // Map common role string variations to enum values
    final roleMap = {
      'superadmin': UserRole.superadmin,
      'super_admin': UserRole.superadmin,
      'admin': UserRole.admin,
      'trainer': UserRole.trainer,
      'nutritionist': UserRole.nutritionist,
      'member': UserRole.member,
      'cafe': UserRole.caffe,
      'caffe': UserRole.caffe,
      'front_desk': UserRole.frontDesk,
      'frontdesk': UserRole.frontDesk,
      'pt_manager': UserRole.ptManager,
      'ptmanager': UserRole.ptManager,
      'floor_supervisor': UserRole.floorSupervisor,
      'floorsupervisor': UserRole.floorSupervisor,
      'operations': UserRole.operations,
      'back_office': UserRole.backOffice,
      'backoffice': UserRole.backOffice,
      'accountant': UserRole.accountant,
      'maintenance': UserRole.maintenance,
      'housekeeping': UserRole.housekeeping,
      'assistant_manager': UserRole.assistantManager,
      'assistantmanager': UserRole.assistantManager,
      'hrm': UserRole.hrm,
    };
    
    // Try direct match first
    if (roleMap.containsKey(roleStr)) {
      return roleMap[roleStr]!;
    }
    
    // Try to find by enum name
    try {
      return UserRole.values.firstWhere(
        (role) => role.name.toLowerCase() == roleStr,
        orElse: () => UserRole.member,
      );
    } catch (e) {
      return UserRole.member;
    }
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Parse dates safely
    DateTime? parseDate(String? dateStr) {
      if (dateStr == null) return null;
      try {
        return DateTime.parse(dateStr);
      } catch (e) {
        return null;
      }
    }
    
    return UserModel(
      id: json['id'] ?? json['uid'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? json['phone_number'] ?? '+0000000000',
      role: _parseRole(json['role']),
      profileImageUrl: json['profileImageUrl'] ?? json['profile_image_url'] ?? json['avatar_url'],
      createdAt: parseDate(json['createdAt'] ?? json['created_at']) ?? DateTime.now(),
      lastLogin: parseDate(json['lastLogin'] ?? json['last_login']),
      isActive: json['isActive'] ?? json['is_active'] ?? true,
      membershipType: json['membershipType'] ?? json['membership_type'] ?? 'basic',
      joinDate: parseDate(json['joinDate'] ?? json['join_date'] ?? json['created_at']) ?? DateTime.now(),
      locationId: json['locationId'] ?? json['location_id'],
      locationName: json['locationName'] ?? json['location_name'],
      additionalData: json['additionalData'] ?? json['permissions'] != null 
        ? {'permissions': json['permissions']} 
        : null,
      requiresPasswordChange: json['requiresPasswordChange'] ?? json['requires_password_change'] ?? false,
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
      'requiresPasswordChange': requiresPasswordChange,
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
    bool? requiresPasswordChange,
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
      requiresPasswordChange: requiresPasswordChange ?? this.requiresPasswordChange,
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
