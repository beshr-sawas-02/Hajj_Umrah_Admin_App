import '../../utils/enums.dart';
import '../../utils/helpers.dart';

// ─────────────────────────────────────────────────────
// ✨ Embassy Result — معدّل: واحد لكل حجز
// ─────────────────────────────────────────────────────
class EmbassyResultModel {
  final int resultId;
  final int bookingId;
  final EmbassyStatus embassyStatus;
  final String? notes;
  final String? rejectionReason;
  final String? matchedName; // ✨ جديد: الاسم اللي طابقناه من Excel
  final DateTime? uploadedAt;
  final DateTime? updatedAt;
  final EmbassyBookingInfo? booking;

  EmbassyResultModel({
    required this.resultId,
    required this.bookingId,
    required this.embassyStatus,
    this.notes,
    this.rejectionReason,
    this.matchedName,
    this.uploadedAt,
    this.updatedAt,
    this.booking,
  });

  factory EmbassyResultModel.fromJson(Map<String, dynamic> json) {
    return EmbassyResultModel(
      resultId: Helpers.parseId(json['result_id']),
      bookingId: Helpers.parseId(json['booking_id']),
      embassyStatus: EmbassyStatus.fromString(json['embassy_status']),
      notes: json['notes'],
      rejectionReason: json['rejection_reason'],
      matchedName: json['matched_name'],
      uploadedAt: Helpers.parseDate(json['uploaded_at']),
      updatedAt: Helpers.parseDate(json['updated_at']),
      booking: json['booking'] != null
          ? EmbassyBookingInfo.fromJson(json['booking'])
          : null,
    );
  }
}

// ─────────────────────────────────────────────────────
// Booking info (للعرض في صفحة السفارة)
// ─────────────────────────────────────────────────────
class EmbassyBookingInfo {
  final int bookingId;
  final String? userFullName;
  final String? userEmail;
  final String? userPhone;
  final String? packageTitle;
  final String? packageType;
  final List<EmbassyParticipantInfo> participants;

  EmbassyBookingInfo({
    required this.bookingId,
    this.userFullName,
    this.userEmail,
    this.userPhone,
    this.packageTitle,
    this.packageType,
    this.participants = const [],
  });

  factory EmbassyBookingInfo.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;
    final pkg = json['package'] as Map<String, dynamic>?;
    return EmbassyBookingInfo(
      bookingId: Helpers.parseId(json['booking_id']),
      userFullName: user?['full_name'],
      userEmail: user?['email'],
      userPhone: user?['phone_number'],
      packageTitle: pkg?['package_title'],
      packageType: pkg?['package_type'],
      participants: (json['booking_participants'] as List? ?? [])
          .map((e) => EmbassyParticipantInfo.fromJson(e))
          .toList(),
    );
  }
}

class EmbassyParticipantInfo {
  final int participantId;
  final String fullName;
  final bool isPrimary;

  EmbassyParticipantInfo({
    required this.participantId,
    required this.fullName,
    required this.isPrimary,
  });

  factory EmbassyParticipantInfo.fromJson(Map<String, dynamic> json) {
    return EmbassyParticipantInfo(
      participantId: Helpers.parseId(json['participant_id']),
      fullName: json['full_name'] ?? '',
      isPrimary: json['is_primary'] ?? false,
    );
  }
}

// ─────────────────────────────────────────────────────
// Stats (بدون تغيير)
// ─────────────────────────────────────────────────────
class EmbassyStats {
  final int total;
  final int pending;
  final int approved;
  final int rejected;
  final int approvalRate;
  final int rejectionRate;

  EmbassyStats({
    required this.total,
    required this.pending,
    required this.approved,
    required this.rejected,
    required this.approvalRate,
    required this.rejectionRate,
  });

  factory EmbassyStats.fromJson(Map<String, dynamic> json) {
    return EmbassyStats(
      total: json['total'] ?? 0,
      pending: json['pending'] ?? 0,
      approved: json['approved'] ?? 0,
      rejected: json['rejected'] ?? 0,
      approvalRate: json['approvalRate'] ?? 0,
      rejectionRate: json['rejectionRate'] ?? 0,
    );
  }
}

// ─────────────────────────────────────────────────────
// ✨ جديد: تقرير رفع Excel
// ─────────────────────────────────────────────────────
class UploadReportModel {
  final int matched;
  final int approved;
  final int rejected;
  final List<String> notMatched;
  final List<String> alreadyProcessed;
  final List<ProcessError> errors;

  UploadReportModel({
    required this.matched,
    required this.approved,
    required this.rejected,
    this.notMatched = const [],
    this.alreadyProcessed = const [],
    this.errors = const [],
  });

  factory UploadReportModel.fromJson(Map<String, dynamic> json) {
    return UploadReportModel(
      matched: json['matched'] ?? 0,
      approved: json['approved'] ?? 0,
      rejected: json['rejected'] ?? 0,
      notMatched:
      (json['notMatched'] as List? ?? []).map((e) => e.toString()).toList(),
      alreadyProcessed: (json['alreadyProcessed'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      errors: (json['errors'] as List? ?? [])
          .map((e) => ProcessError.fromJson(e))
          .toList(),
    );
  }

  bool get hasIssues =>
      notMatched.isNotEmpty || alreadyProcessed.isNotEmpty || errors.isNotEmpty;

  bool get isSuccess => matched > 0 && errors.isEmpty;
}

class ProcessError {
  final int row;
  final String reason;

  ProcessError({required this.row, required this.reason});

  factory ProcessError.fromJson(Map<String, dynamic> json) {
    return ProcessError(
      row: json['row'] ?? 0,
      reason: json['reason'] ?? '',
    );
  }
}