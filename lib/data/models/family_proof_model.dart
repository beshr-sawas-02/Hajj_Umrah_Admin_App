import '../../utils/enums.dart';
import '../../utils/helpers.dart';

class FamilyProofModel {
  final int documentId;
  final int uploadedBy;
  final int bookingId;
  final String documentUrl;
  final String documentType;
  final String? fatherName;
  final String? motherName;
  final VerificationStatus verificationStatus;
  final String? rejectionReason;
  final DateTime? createdAt;
  final FamilyProofUploader? uploader;

  FamilyProofModel({
    required this.documentId,
    required this.uploadedBy,
    required this.bookingId,
    required this.documentUrl,
    required this.documentType,
    this.fatherName,
    this.motherName,
    required this.verificationStatus,
    this.rejectionReason,
    this.createdAt,
    this.uploader,
  });

  factory FamilyProofModel.fromJson(Map<String, dynamic> json) {
    return FamilyProofModel(
      documentId: Helpers.parseId(json['document_id']),
      uploadedBy: Helpers.parseId(json['uploaded_by']),
      bookingId: Helpers.parseId(json['booking_id']),
      documentUrl: json['document_url'] ?? '',
      documentType: json['document_type'] ?? '',
      fatherName: json['father_name'],
      motherName: json['mother_name'],
      verificationStatus:
      VerificationStatus.fromString(json['verification_status']),
      rejectionReason: json['rejection_reason'],
      createdAt: Helpers.parseDate(json['created_at']),
      uploader: json['uploader'] != null
          ? FamilyProofUploader.fromJson(json['uploader'])
          : null,
    );
  }

  bool get isPdf => documentUrl.toLowerCase().endsWith('.pdf');
}

class FamilyProofUploader {
  final int userId;
  final String fullName;
  final String email;
  final String? phoneNumber;

  FamilyProofUploader({
    required this.userId,
    required this.fullName,
    required this.email,
    this.phoneNumber,
  });

  factory FamilyProofUploader.fromJson(Map<String, dynamic> json) {
    return FamilyProofUploader(
      userId: Helpers.parseId(json['user_id']),
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'],
    );
  }
}

class FamilyProofStats {
  final int total;
  final int pending;
  final int approved;
  final int rejected;

  FamilyProofStats({
    required this.total,
    required this.pending,
    required this.approved,
    required this.rejected,
  });

  factory FamilyProofStats.fromJson(Map<String, dynamic> json) {
    return FamilyProofStats(
      total: json['total'] ?? 0,
      pending: json['pending'] ?? 0,
      approved: json['approved'] ?? 0,
      rejected: json['rejected'] ?? 0,
    );
  }
}