import '../../utils/helpers.dart';

// ─────────────────────────────────────────────────────
// Payment Type
// ─────────────────────────────────────────────────────
enum PaymentType {
  DEPOSIT,
  FINAL,
  FULL;

  String get arabicName {
    switch (this) {
      case PaymentType.DEPOSIT:
        return 'العربون';
      case PaymentType.FINAL:
        return 'الدفعة النهائية';
      case PaymentType.FULL:
        return 'دفع كامل';
    }
  }

  static PaymentType fromString(String? s) {
    if (s == null) return PaymentType.DEPOSIT;
    switch (s.toUpperCase()) {
      case 'DEPOSIT':
        return PaymentType.DEPOSIT;
      case 'FINAL':
        return PaymentType.FINAL;
      case 'FULL':
        return PaymentType.FULL;
      default:
        return PaymentType.DEPOSIT;
    }
  }
}

// ─────────────────────────────────────────────────────
// Payment Status
// ─────────────────────────────────────────────────────
enum PaymentStatus {
  PENDING,
  COMPLETED,
  FAILED,
  REFUNDED;

  String get arabicName {
    switch (this) {
      case PaymentStatus.PENDING:
        return 'معلّق';
      case PaymentStatus.COMPLETED:
        return 'مكتمل';
      case PaymentStatus.FAILED:
        return 'فشل';
      case PaymentStatus.REFUNDED:
        return 'مسترد';
    }
  }

  static PaymentStatus fromString(String? s) {
    if (s == null) return PaymentStatus.PENDING;
    switch (s.toUpperCase()) {
      case 'COMPLETED':
        return PaymentStatus.COMPLETED;
      case 'FAILED':
        return PaymentStatus.FAILED;
      case 'REFUNDED':
        return PaymentStatus.REFUNDED;
      case 'PENDING':
      default:
        return PaymentStatus.PENDING;
    }
  }
}

// ─────────────────────────────────────────────────────
// Payment Method
// ─────────────────────────────────────────────────────
enum PaymentMethod {
  VISA,
  MASTERCARD,
  CASH;

  String get arabicName {
    switch (this) {
      case PaymentMethod.VISA:
        return 'Visa';
      case PaymentMethod.MASTERCARD:
        return 'MasterCard';
      case PaymentMethod.CASH:
        return 'نقداً';
    }
  }

  String get displayName {
    switch (this) {
      case PaymentMethod.VISA:
        return 'VISA';
      case PaymentMethod.MASTERCARD:
        return 'MasterCard';
      case PaymentMethod.CASH:
        return 'CASH';
    }
  }

  static PaymentMethod fromString(String? s) {
    if (s == null) return PaymentMethod.VISA;
    switch (s.toUpperCase()) {
      case 'VISA':
        return PaymentMethod.VISA;
      case 'MASTERCARD':
        return PaymentMethod.MASTERCARD;
      case 'CASH':
        return PaymentMethod.CASH;
      default:
        return PaymentMethod.VISA;
    }
  }
}

// ─────────────────────────────────────────────────────
// Payment Model
// ─────────────────────────────────────────────────────
class PaymentModel {
  final int paymentId;
  final int bookingId;
  final int userId;
  final double amount;
  final PaymentType paymentType;
  final PaymentStatus paymentStatus;
  final PaymentMethod paymentMethod;
  final String? cardLast4;
  final String? cardHolderName;
  final String transactionRef;
  final DateTime? paidAt;
  final DateTime? createdAt;

  PaymentModel({
    required this.paymentId,
    required this.bookingId,
    required this.userId,
    required this.amount,
    required this.paymentType,
    required this.paymentStatus,
    required this.paymentMethod,
    this.cardLast4,
    this.cardHolderName,
    required this.transactionRef,
    this.paidAt,
    this.createdAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      paymentId: Helpers.parseId(json['payment_id']),
      bookingId: Helpers.parseId(json['booking_id']),
      userId: Helpers.parseId(json['user_id']),
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0,
      paymentType: PaymentType.fromString(json['payment_type']),
      paymentStatus: PaymentStatus.fromString(json['payment_status']),
      paymentMethod: PaymentMethod.fromString(json['payment_method']),
      cardLast4: json['card_last_4'],
      cardHolderName: json['card_holder_name'],
      transactionRef: json['transaction_ref'] ?? '',
      paidAt: Helpers.parseDate(json['paid_at']),
      createdAt: Helpers.parseDate(json['created_at']),
    );
  }

  String get maskedCardNumber {
    if (cardLast4 == null) return '••••';
    return '•••• •••• •••• $cardLast4';
  }

  bool get isCompleted => paymentStatus == PaymentStatus.COMPLETED;
  bool get isDeposit => paymentType == PaymentType.DEPOSIT;
  bool get isFinal => paymentType == PaymentType.FINAL;
  bool get isCash => paymentMethod == PaymentMethod.CASH;
}

// ─────────────────────────────────────────────────────
// Payment Summary (في الـ workflow)
// ─────────────────────────────────────────────────────
class PaymentSummary {
  final double totalPrice;
  final double depositAmount;
  final double finalAmount;
  final double totalPaid;
  final double remaining;
  final bool depositPaid;
  final bool finalPaid;
  final bool isFullyPaid;
  final bool needsFinalPayment;

  PaymentSummary({
    required this.totalPrice,
    required this.depositAmount,
    required this.finalAmount,
    required this.totalPaid,
    required this.remaining,
    required this.depositPaid,
    required this.finalPaid,
    required this.isFullyPaid,
    this.needsFinalPayment = false,
  });

  factory PaymentSummary.fromJson(Map<String, dynamic> json) {
    return PaymentSummary(
      totalPrice:
      double.tryParse(json['total_price']?.toString() ?? '0') ?? 0,
      depositAmount:
      double.tryParse(json['deposit_amount']?.toString() ?? '0') ?? 0,
      finalAmount:
      double.tryParse(json['final_amount']?.toString() ?? '0') ?? 0,
      totalPaid:
      double.tryParse(json['total_paid']?.toString() ?? '0') ?? 0,
      remaining:
      double.tryParse(json['remaining']?.toString() ?? '0') ?? 0,
      depositPaid: json['deposit_paid'] ?? false,
      finalPaid: json['final_paid'] ?? false,
      isFullyPaid: json['is_fully_paid'] ?? false,
      needsFinalPayment: json['needs_final_payment'] ?? false,
    );
  }

  /// نسبة المبلغ المدفوع (0.0 - 1.0)
  double get progress {
    if (totalPrice == 0) return 0;
    return (totalPaid / totalPrice).clamp(0.0, 1.0);
  }

  /// النسبة المئوية للعرض (0 - 100)
  int get progressPercent => (progress * 100).round();
}

// ─────────────────────────────────────────────────────
// Payments History Result (مع summary)
// ─────────────────────────────────────────────────────
class PaymentsHistoryResult {
  final List<PaymentModel> payments;
  final PaymentSummary summary;

  PaymentsHistoryResult({
    required this.payments,
    required this.summary,
  });

  factory PaymentsHistoryResult.fromJson(Map<String, dynamic> json) {
    final list = json['payments'] as List? ?? [];
    return PaymentsHistoryResult(
      payments: list
          .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      summary: PaymentSummary.fromJson(
          json['summary'] as Map<String, dynamic>? ?? {}),
    );
  }
}