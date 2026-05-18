import '../../utils/enums.dart';
import '../../utils/helpers.dart';
import 'hotel_model.dart';

class PackageModel {
  final int packageId;
  final String packageTitle;
  final PackageType packageType;
  final String category;
  final String? description;
  final int durationDays;
  final double pricePerPerson;
  final int maxParticipants;
  final List<HotelModel> hotels;
  final int bookingsCount;
  final DateTime? createdAt;

  // ✨ بيانات المشرف على الباقة (اختياري)
  final String? supervisorName;
  final String? supervisorPhone;
  final String? supervisorEmail;

  PackageModel({
    required this.packageId,
    required this.packageTitle,
    required this.packageType,
    required this.category,
    this.description,
    required this.durationDays,
    required this.pricePerPerson,
    required this.maxParticipants,
    this.hotels = const [],
    this.bookingsCount = 0,
    this.createdAt,
    this.supervisorName,
    this.supervisorPhone,
    this.supervisorEmail,
  });

  factory PackageModel.fromJson(Map<String, dynamic> json) {
    final hotelsList =
        json['package_hotels'] as List? ?? json['hotels'] as List? ?? [];
    final count = json['_count'] as Map<String, dynamic>?;

    return PackageModel(
      packageId: Helpers.parseId(json['package_id']),
      packageTitle: json['package_title'] ?? '',
      packageType: PackageType.fromString(json['package_type']),
      category: json['category'] ?? '',
      description: json['description'],
      durationDays: json['duration_days'] ?? 0,
      pricePerPerson:
      double.tryParse(json['price_per_person']?.toString() ?? '0') ?? 0,
      maxParticipants: json['max_participants'] ?? 0,
      hotels: hotelsList.map((h) {
        final hotel = h is Map<String, dynamic> && h['hotel'] != null
            ? h['hotel']
            : h;
        return HotelModel.fromJson(hotel);
      }).toList(),
      bookingsCount: count?['bookings'] ?? 0,
      createdAt: Helpers.parseDate(json['created_at']),
      supervisorName: json['supervisor_name'],
      supervisorPhone: json['supervisor_phone'],
      supervisorEmail: json['supervisor_email'],
    );
  }

  /// هل الباقة عندها مشرف معيّن؟
  bool get hasSupervisor =>
      supervisorName != null && supervisorName!.trim().isNotEmpty;
}