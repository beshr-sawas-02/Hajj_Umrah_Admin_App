import '../../utils/enums.dart';
import '../../utils/helpers.dart';

class PassportModel {
  final int passportId;
  final int userId;
  final int? participantId;
  final String? fullNameEn;
  final String? fullNameAr;
  final String passportNumber;
  final String? nationality;
  final Gender? gender;
  final DateTime? dateOfBirth;
  final DateTime? issueDate;
  final DateTime? expiryDate;
  final bool verifiedByAdmin;
  final String? rejectionReason;
  final bool sentToEmbassy;
  final List<PassportImage> images;
  final DateTime? createdAt;

  // معلومات سياق الحجز (من participant.booking)
  final int? bookingId;
  final String? userFullName;
  final String? userEmail;
  final String? packageTitle;

  PassportModel({
    required this.passportId,
    required this.userId,
    this.participantId,
    this.fullNameEn,
    this.fullNameAr,
    required this.passportNumber,
    this.nationality,
    this.gender,
    this.dateOfBirth,
    this.issueDate,
    this.expiryDate,
    required this.verifiedByAdmin,
    this.rejectionReason,
    required this.sentToEmbassy,
    this.images = const [],
    this.createdAt,
    this.bookingId,
    this.userFullName,
    this.userEmail,
    this.packageTitle,
  });

  factory PassportModel.fromJson(Map<String, dynamic> json) {
    final participant = json['participant'] as Map<String, dynamic>?;
    final booking = participant?['booking'] as Map<String, dynamic>?;
    final bookingUser = booking?['user'] as Map<String, dynamic>?;
    final bookingPackage = booking?['package'] as Map<String, dynamic>?;

    return PassportModel(
      passportId: Helpers.parseId(json['passport_id']),
      userId: Helpers.parseId(json['user_id']),
      participantId: json['participant_id'] != null
          ? Helpers.parseId(json['participant_id'])
          : null,
      fullNameEn: json['full_name_en'],
      fullNameAr: json['full_name_ar'],
      passportNumber: json['passport_number'] ?? '',
      nationality: json['nationality'],
      gender: Gender.fromString(json['gender']),
      dateOfBirth: Helpers.parseDate(json['date_of_birth']),
      issueDate: Helpers.parseDate(json['issue_date']),
      expiryDate: Helpers.parseDate(json['expiry_date']),
      verifiedByAdmin: json['verified_by_admin'] ?? false,
      rejectionReason: json['rejection_reason'],
      sentToEmbassy: json['sent_to_embassy'] ?? false,
      images: (json['passport_images'] as List? ?? [])
          .map((e) => PassportImage.fromJson(e))
          .toList(),
      createdAt: Helpers.parseDate(json['created_at']),
      bookingId:
      booking != null ? Helpers.parseId(booking['booking_id']) : null,
      userFullName: bookingUser?['full_name'],
      userEmail: bookingUser?['email'],
      packageTitle: bookingPackage?['package_title'],
    );
  }

  PassportImage? get frontImage => images.firstWhere(
        (i) => i.imageType == ImageType.FRONT,
    orElse: () => PassportImage.empty(),
  );

  String get displayName => fullNameEn ?? fullNameAr ?? passportNumber;

  bool get needsReview => !verifiedByAdmin && rejectionReason == null;
  bool get isRejected => rejectionReason != null;
  bool get isApproved => verifiedByAdmin;

  bool get hasBookingContext => bookingId != null;
}

class PassportImage {
  final int imageId;
  final int passportId;
  final String imageUrl;
  final ImageType imageType;
  final DateTime? uploadedAt;

  PassportImage({
    required this.imageId,
    required this.passportId,
    required this.imageUrl,
    required this.imageType,
    this.uploadedAt,
  });

  factory PassportImage.fromJson(Map<String, dynamic> json) {
    return PassportImage(
      imageId: Helpers.parseId(json['image_id']),
      passportId: Helpers.parseId(json['passport_id']),
      imageUrl: json['image_url'] ?? '',
      imageType:
      json['image_type'] == 'BACK' ? ImageType.BACK : ImageType.FRONT,
      uploadedAt: Helpers.parseDate(json['uploaded_at']),
    );
  }

  factory PassportImage.empty() => PassportImage(
    imageId: 0,
    passportId: 0,
    imageUrl: '',
    imageType: ImageType.FRONT,
  );

  bool get isEmpty => imageUrl.isEmpty;
}

class PassportStats {
  final int total;
  final int verified;
  final int pending;
  final int rejected;
  final int sentToEmbassy;

  PassportStats({
    required this.total,
    required this.verified,
    required this.pending,
    required this.rejected,
    required this.sentToEmbassy,
  });

  factory PassportStats.fromJson(Map<String, dynamic> json) {
    return PassportStats(
      total: json['total'] ?? 0,
      verified: json['verified'] ?? 0,
      pending: json['pending'] ?? 0,
      rejected: json['rejected'] ?? 0,
      sentToEmbassy: json['sentToEmbassy'] ?? 0,
    );
  }
}