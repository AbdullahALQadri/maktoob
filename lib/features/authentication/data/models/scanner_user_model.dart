part of 'auth_response_model.dart';

/// Scanner user model
class ScannerUserModel extends Equatable {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final int activeAssignmentsCount;

  const ScannerUserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    this.activeAssignmentsCount = 0,
  });

  factory ScannerUserModel.fromJson(Map<String, dynamic> json) {
    return ScannerUserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      avatar: json['avatar'],
      activeAssignmentsCount: json['active_assignments_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'active_assignments_count': activeAssignmentsCount,
    };
  }

  @override
  List<Object?> get props => [id, name, email, phone, avatar, activeAssignmentsCount];
}

/// Admin user model
class AdminUserModel extends Equatable {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final List<String> roles;
  final List<String> permissions;
  final bool isSuperAdmin;

  const AdminUserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    this.roles = const [],
    this.permissions = const [],
    this.isSuperAdmin = false,
  });

  factory AdminUserModel.fromJson(Map<String, dynamic> json) {
    return AdminUserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      avatar: json['avatar'],
      roles: (json['roles'] as List?)?.cast<String>() ?? [],
      permissions: (json['permissions'] as List?)?.cast<String>() ?? [],
      isSuperAdmin: json['is_super_admin'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'roles': roles,
      'permissions': permissions,
      'is_super_admin': isSuperAdmin,
    };
  }

  @override
  List<Object?> get props => [id, name, email, phone, avatar, roles, permissions, isSuperAdmin];
}
