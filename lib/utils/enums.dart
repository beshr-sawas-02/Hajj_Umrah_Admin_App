// Enums matching backend Prisma enums

enum BookingStatus {
  PENDING,
  CONFIRMED,
  REJECTED,
  CANCELLED,
  COMPLETED;

  String get arabicName {
    switch (this) {
      case BookingStatus.PENDING:
        return 'قيد المراجعة';
      case BookingStatus.CONFIRMED:
        return 'مؤكد';
      case BookingStatus.REJECTED:
        return 'مرفوض';
      case BookingStatus.CANCELLED:
        return 'ملغى';
      case BookingStatus.COMPLETED:
        return 'مكتمل';
    }
  }

  static BookingStatus fromString(String? value) {
    return BookingStatus.values.firstWhere(
          (e) => e.name == value,
      orElse: () => BookingStatus.PENDING,
    );
  }
}

enum EmbassyStatus {
  PENDING,
  APPROVED,
  REJECTED;

  String get arabicName {
    switch (this) {
      case EmbassyStatus.PENDING:
        return 'قيد المراجعة';
      case EmbassyStatus.APPROVED:
        return 'موافق عليها';
      case EmbassyStatus.REJECTED:
        return 'مرفوضة';
    }
  }

  static EmbassyStatus fromString(String? value) {
    return EmbassyStatus.values.firstWhere(
          (e) => e.name == value,
      orElse: () => EmbassyStatus.PENDING,
    );
  }
}

enum VerificationStatus {
  PENDING,
  APPROVED,
  REJECTED;

  String get arabicName {
    switch (this) {
      case VerificationStatus.PENDING:
        return 'قيد المراجعة';
      case VerificationStatus.APPROVED:
        return 'موافق عليها';
      case VerificationStatus.REJECTED:
        return 'مرفوضة';
    }
  }

  static VerificationStatus fromString(String? value) {
    return VerificationStatus.values.firstWhere(
          (e) => e.name == value,
      orElse: () => VerificationStatus.PENDING,
    );
  }
}

enum AdminRole {
  SUPER_ADMIN,
  ADMIN;

  String get arabicName {
    switch (this) {
      case AdminRole.SUPER_ADMIN:
        return 'مدير عام';
      case AdminRole.ADMIN:
        return 'مدير';
    }
  }

  static AdminRole fromString(String? value) {
    return AdminRole.values.firstWhere(
          (e) => e.name == value,
      orElse: () => AdminRole.ADMIN,
    );
  }
}

enum PackageType {
  HAJJ,
  UMRAH;

  String get arabicName {
    switch (this) {
      case PackageType.HAJJ:
        return 'حج';
      case PackageType.UMRAH:
        return 'عمرة';
    }
  }

  static PackageType fromString(String? value) {
    return PackageType.values.firstWhere(
          (e) => e.name == value,
      orElse: () => PackageType.UMRAH,
    );
  }
}

enum Gender {
  MALE,
  FEMALE;

  String get arabicName {
    switch (this) {
      case Gender.MALE:
        return 'ذكر';
      case Gender.FEMALE:
        return 'أنثى';
    }
  }

  static Gender? fromString(String? value) {
    if (value == null) return null;
    try {
      return Gender.values.firstWhere((e) => e.name == value);
    } catch (_) {
      return null;
    }
  }
}

enum ImageType {
  FRONT,
  BACK;

  String get arabicName {
    switch (this) {
      case ImageType.FRONT:
        return 'الوجه';
      case ImageType.BACK:
        return 'الخلف';
    }
  }
}

enum ConfidenceLevel {
  low,
  medium,
  high;

  String get arabicName {
    switch (this) {
      case ConfidenceLevel.low:
        return 'منخفضة';
      case ConfidenceLevel.medium:
        return 'متوسطة';
      case ConfidenceLevel.high:
        return 'عالية';
    }
  }

  static ConfidenceLevel fromValue(double? confidence) {
    if (confidence == null) return ConfidenceLevel.low;
    if (confidence < 0.6) return ConfidenceLevel.low;
    if (confidence < 0.8) return ConfidenceLevel.medium;
    return ConfidenceLevel.high;
  }
}