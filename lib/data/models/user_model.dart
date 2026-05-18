import '../../utils/helpers.dart';

class UserModel {
  final int userId;
  final String email;
  final String fullName;
  final String? phoneNumber;
  final bool emailVerified;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int bookingsCount;
  final int passportsCount;

  UserModel({
    required this.userId,
    required this.email,
    required this.fullName,
    this.phoneNumber,
    required this.emailVerified,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
    this.bookingsCount = 0,
    this.passportsCount = 0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final count = json['_count'] as Map<String, dynamic>?;
    return UserModel(
      userId: Helpers.parseId(json['user_id']),
      email: json['email'] ?? '',
      fullName: json['full_name'] ?? '',
      phoneNumber: json['phone_number'],
      emailVerified: json['email_verified'] ?? false,
      isActive: json['is_active'] ?? true,
      createdAt: Helpers.parseDate(json['created_at']),
      updatedAt: Helpers.parseDate(json['updated_at']),
      bookingsCount: count?['bookings'] ?? 0,
      passportsCount: count?['passports'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId.toString(),
    'email': email,
    'full_name': fullName,
    'phone_number': phoneNumber,
    'email_verified': emailVerified,
    'is_active': isActive,
  };
}