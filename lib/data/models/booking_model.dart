import '../../utils/enums.dart';
import '../../utils/helpers.dart';
import 'family_proof_model.dart';
import 'embassy_model.dart';
import 'package_model.dart';
import 'passport_model.dart';
import 'payment_model.dart';

class BookingModel {
  final int bookingId;
  final int userId;
  final int packageId;
  final BookingStatus bookingStatus;
  final double totalPrice;
  final String? rejectionReason;
  final DateTime? sentToEmbassyAt;
  final DateTime? depositDueDate;
  final DateTime? finalPaymentDueDate;
  final DateTime? tripEndDate;
  final DateTime? createdAt;
  final BookingUser? user;
  final PackageModel? package;
  final List<BookingParticipant> participants;
  final List<FamilyProofModel> familyProofs;
  final EmbassyResultModel? embassyResult;
  final List<PaymentModel> payments; // ✨ جديد
  final BookingWorkflow? workflow;
  final int participantsCount;

  BookingModel({
    required this.bookingId,
    required this.userId,
    required this.packageId,
    required this.bookingStatus,
    required this.totalPrice,
    this.rejectionReason,
    this.sentToEmbassyAt,
    this.depositDueDate,
    this.finalPaymentDueDate,
    this.tripEndDate,
    this.createdAt,
    this.user,
    this.package,
    this.participants = const [],
    this.familyProofs = const [],
    this.embassyResult,
    this.payments = const [],
    this.workflow,
    this.participantsCount = 0,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final count = json['_count'] as Map<String, dynamic>?;

    return BookingModel(
      bookingId: Helpers.parseId(json['booking_id']),
      userId: Helpers.parseId(json['user_id']),
      packageId: Helpers.parseId(json['package_id']),
      bookingStatus: BookingStatus.fromString(json['booking_status']),
      totalPrice:
      double.tryParse(json['total_price']?.toString() ?? '0') ?? 0,
      rejectionReason: json['rejection_reason'],
      sentToEmbassyAt: Helpers.parseDate(json['sent_to_embassy_at']),
      depositDueDate: Helpers.parseDate(json['deposit_due_date']),
      finalPaymentDueDate: Helpers.parseDate(json['final_payment_due_date']),
      tripEndDate: Helpers.parseDate(json['trip_end_date']),
      createdAt: Helpers.parseDate(json['created_at']),
      user: json['user'] != null ? BookingUser.fromJson(json['user']) : null,
      package: json['package'] != null
          ? PackageModel.fromJson(json['package'])
          : null,
      participants: (json['booking_participants'] as List? ?? [])
          .map((e) => BookingParticipant.fromJson(e))
          .toList(),
      familyProofs: (json['family_proof_documents'] as List? ?? [])
          .map((e) => FamilyProofModel.fromJson(e))
          .toList(),
      embassyResult: json['embassy_result'] != null
          ? EmbassyResultModel.fromJson(json['embassy_result'])
          : null,
      // ✨ جديد: قراءة الدفعات
      payments: (json['payments'] as List? ?? [])
          .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      workflow: json['workflow'] != null
          ? BookingWorkflow.fromJson(json['workflow'])
          : null,
      participantsCount: count?['booking_participants'] ?? 0,
    );
  }
}

class BookingUser {
  final int userId;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final bool? isActive;

  BookingUser({
    required this.userId,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.isActive,
  });

  factory BookingUser.fromJson(Map<String, dynamic> json) {
    return BookingUser(
      userId: Helpers.parseId(json['user_id']),
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'],
      isActive: json['is_active'],
    );
  }
}

class BookingParticipant {
  final int participantId;
  final int bookingId;
  final String fullName;
  final String relationType;
  final bool isPrimary;
  final int? passportId;
  final PassportModel? passport;
  final FamilyProofModel? familyProof;

  BookingParticipant({
    required this.participantId,
    required this.bookingId,
    required this.fullName,
    required this.relationType,
    required this.isPrimary,
    this.passportId,
    this.passport,
    this.familyProof,
  });

  factory BookingParticipant.fromJson(Map<String, dynamic> json) {
    return BookingParticipant(
      participantId: Helpers.parseId(json['participant_id']),
      bookingId: Helpers.parseId(json['booking_id']),
      fullName: json['full_name'] ?? '',
      relationType: json['relation_type'] ?? 'OTHER',
      isPrimary: json['is_primary'] ?? false,
      passportId: json['passport_id'] != null
          ? Helpers.parseId(json['passport_id'])
          : null,
      passport: json['passport'] != null
          ? PassportModel.fromJson(json['passport'])
          : null,
      familyProof: json['family_proof'] != null
          ? FamilyProofModel.fromJson(json['family_proof'])
          : null,
    );
  }

  String get relationArabic {
    const map = {
      'PRIMARY': 'صاحب الطلب',
      'SPOUSE': 'الزوج/الزوجة',
      'SON': 'ابن',
      'DAUGHTER': 'بنت',
      'MOTHER': 'الأم',
      'FATHER': 'الأب',
      'BROTHER': 'أخ',
      'SISTER': 'أخت',
      'GRANDSON': 'حفيد',
      'GRANDDAUGHTER': 'حفيدة',
      'SON_WIFE': 'زوجة الابن',
      'DAUGHTER_HUSBAND': 'زوج البنت',
      'NEPHEW': 'ابن الأخ/الأخت',
      'NIECE': 'بنت الأخ/الأخت',
      'OTHER': 'أخرى',
    };
    return map[relationType] ?? relationType;
  }

  ParticipantPassportStatus get passportStatus {
    if (passport == null) return ParticipantPassportStatus.notUploaded;
    if (passport!.verifiedByAdmin) return ParticipantPassportStatus.approved;
    if (passport!.rejectionReason != null) {
      return ParticipantPassportStatus.rejected;
    }
    return ParticipantPassportStatus.pending;
  }
}

enum ParticipantPassportStatus {
  notUploaded,
  pending,
  approved,
  rejected;

  String get arabicLabel {
    switch (this) {
      case ParticipantPassportStatus.notUploaded:
        return 'لم يُرفع';
      case ParticipantPassportStatus.pending:
        return 'بانتظار المراجعة';
      case ParticipantPassportStatus.approved:
        return 'موثّق';
      case ParticipantPassportStatus.rejected:
        return 'مرفوض';
    }
  }
}

// ─────────────────────────────────────────────────────
// ✨ Workflow Model — معدّل مع payment summary
// ─────────────────────────────────────────────────────
class BookingWorkflow {
  final WorkflowCounts passports;
  final WorkflowCounts documents;
  final WorkflowEmbassy? embassy;
  final PaymentSummary? payment; // ✨ جديد
  final bool canConfirmBooking;
  final bool canCompleteBooking;
  final List<String> suggestions;
  final List<String> blockReasons;

  BookingWorkflow({
    required this.passports,
    required this.documents,
    this.embassy,
    this.payment,
    required this.canConfirmBooking,
    required this.canCompleteBooking,
    this.suggestions = const [],
    this.blockReasons = const [],
  });

  factory BookingWorkflow.fromJson(Map<String, dynamic> json) {
    return BookingWorkflow(
      passports: WorkflowCounts.fromJson(json['passports'] ?? {}),
      documents: WorkflowCounts.fromJson(json['documents'] ?? {}),
      embassy: json['embassy'] != null
          ? WorkflowEmbassy.fromJson(json['embassy'])
          : null,
      payment: json['payment'] != null
          ? PaymentSummary.fromJson(json['payment'])
          : null,
      canConfirmBooking: json['canConfirmBooking'] ?? false,
      canCompleteBooking: json['canCompleteBooking'] ?? false,
      suggestions: (json['suggestions'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      blockReasons: (json['blockReasons'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class WorkflowCounts {
  final int total;
  final int uploaded;
  final int verified;
  final int approved;
  final int rejected;
  final int pending;

  WorkflowCounts({
    this.total = 0,
    this.uploaded = 0,
    this.verified = 0,
    this.approved = 0,
    this.rejected = 0,
    this.pending = 0,
  });

  factory WorkflowCounts.fromJson(Map<String, dynamic> json) {
    return WorkflowCounts(
      total: json['total'] ?? 0,
      uploaded: json['uploaded'] ?? 0,
      verified: json['verified'] ?? 0,
      approved: json['approved'] ?? 0,
      rejected: json['rejected'] ?? 0,
      pending: json['pending'] ?? 0,
    );
  }
}

class WorkflowEmbassy {
  final EmbassyStatus status;
  final String? rejectionReason;

  WorkflowEmbassy({
    required this.status,
    this.rejectionReason,
  });

  factory WorkflowEmbassy.fromJson(Map<String, dynamic> json) {
    return WorkflowEmbassy(
      status: EmbassyStatus.fromString(json['status']),
      rejectionReason: json['rejection_reason'],
    );
  }

  bool get isPending => status == EmbassyStatus.PENDING;
  bool get isApproved => status == EmbassyStatus.APPROVED;
  bool get isRejected => status == EmbassyStatus.REJECTED;
}