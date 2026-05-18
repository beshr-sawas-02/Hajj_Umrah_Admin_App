import '../../utils/enums.dart';
import '../../utils/helpers.dart';

class AdminModel {
  final int adminId;
  final String fullName;
  final String email;
  final AdminRole role;
  final bool isActive;
  final DateTime? lastLogin;
  final DateTime? createdAt;

  AdminModel({
    required this.adminId,
    required this.fullName,
    required this.email,
    required this.role,
    required this.isActive,
    this.lastLogin,
    this.createdAt,
  });

  factory AdminModel.fromJson(Map<String, dynamic> json) {
    return AdminModel(
      adminId: Helpers.parseId(json['admin_id']),
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      role: AdminRole.fromString(json['role']),
      isActive: json['is_active'] ?? true,
      lastLogin: Helpers.parseDate(json['last_login']),
      createdAt: Helpers.parseDate(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'admin_id': adminId.toString(),
    'full_name': fullName,
    'email': email,
    'role': role.name,
    'is_active': isActive,
    'last_login': lastLogin?.toIso8601String(),
    'created_at': createdAt?.toIso8601String(),
  };

  bool get isSuperAdmin => role == AdminRole.SUPER_ADMIN;
}

class LoginResponse {
  final String accessToken;
  final AdminModel admin;

  LoginResponse({required this.accessToken, required this.admin});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      accessToken: json['access_token'] ?? '',
      admin: AdminModel.fromJson(json['admin'] ?? {}),
    );
  }
}