import 'embassy_model.dart';
import 'family_proof_model.dart';
import 'passport_model.dart';

class InboxData {
  final InboxCounts counts;
  final List<PassportModel> passports;
  final List<FamilyProofModel> documents;
  final List<EmbassyResultModel> embassy;

  InboxData({
    required this.counts,
    this.passports = const [],
    this.documents = const [],
    this.embassy = const [],
  });

  factory InboxData.fromJson(Map<String, dynamic> json) {
    return InboxData(
      counts: InboxCounts.fromJson(json['counts'] ?? {}),
      passports: (json['passports'] as List? ?? [])
          .map((e) => PassportModel.fromJson(e))
          .toList(),
      documents: (json['documents'] as List? ?? [])
          .map((e) => FamilyProofModel.fromJson(e))
          .toList(),
      embassy: (json['embassy'] as List? ?? [])
          .map((e) => EmbassyResultModel.fromJson(e))
          .toList(),
    );
  }

  /// كل العناصر مرتّبة حسب القدم (الأقدم أولاً = الأكثر إلحاحاً)
  List<InboxItem> get allItems {
    final items = <InboxItem>[];

    for (final p in passports) {
      items.add(InboxItem(
        type: InboxItemType.passport,
        id: p.passportId,
        title: p.displayName,
        subtitle: '#${p.passportNumber}',
        bookingId: p.bookingId,
        userFullName: p.userFullName,
        packageTitle: p.packageTitle,
        createdAt: p.createdAt,
        passport: p,
      ));
    }

    for (final d in documents) {
      items.add(InboxItem(
        type: InboxItemType.document,
        id: d.documentId,
        title: d.documentType,
        subtitle: d.uploader?.fullName ?? '',
        bookingId: d.bookingId,
        userFullName: d.uploader?.fullName,
        packageTitle: null,
        createdAt: d.createdAt,
        document: d,
      ));
    }

    // ✨ معدّل: السفارة صارت على مستوى الحجز (بدون passport)
    for (final e in embassy) {
      items.add(InboxItem(
        type: InboxItemType.embassy,
        id: e.resultId,
        title: e.booking?.userFullName ?? e.matchedName ?? 'غير محدد',
        subtitle: 'حجز #${e.bookingId}',
        bookingId: e.bookingId,
        userFullName: e.booking?.userFullName,
        packageTitle: e.booking?.packageTitle,
        createdAt: e.uploadedAt,
        embassyResult: e,
      ));
    }

    // مرتّب حسب الأقدم
    items.sort((a, b) {
      if (a.createdAt == null) return 1;
      if (b.createdAt == null) return -1;
      return a.createdAt!.compareTo(b.createdAt!);
    });

    return items;
  }
}

class InboxCounts {
  final int passports;
  final int documents;
  final int embassy;
  final int total;

  InboxCounts({
    this.passports = 0,
    this.documents = 0,
    this.embassy = 0,
    this.total = 0,
  });

  factory InboxCounts.fromJson(Map<String, dynamic> json) {
    return InboxCounts(
      passports: json['passports'] ?? 0,
      documents: json['documents'] ?? 0,
      embassy: json['embassy'] ?? 0,
      total: json['total'] ?? 0,
    );
  }
}

enum InboxItemType {
  passport,
  document,
  embassy;

  String get arabicLabel {
    switch (this) {
      case InboxItemType.passport:
        return 'جواز';
      case InboxItemType.document:
        return 'وثيقة';
      case InboxItemType.embassy:
        return 'سفارة';
    }
  }
}

class InboxItem {
  final InboxItemType type;
  final int id;
  final String title;
  final String subtitle;
  final int? bookingId;
  final String? userFullName;
  final String? packageTitle;
  final DateTime? createdAt;

  // المرجع الأصلي
  final PassportModel? passport;
  final FamilyProofModel? document;
  final EmbassyResultModel? embassyResult;

  InboxItem({
    required this.type,
    required this.id,
    required this.title,
    required this.subtitle,
    this.bookingId,
    this.userFullName,
    this.packageTitle,
    this.createdAt,
    this.passport,
    this.document,
    this.embassyResult,
  });

  /// أولوية حسب القدم
  InboxPriority get priority {
    if (createdAt == null) return InboxPriority.normal;
    final hours = DateTime.now().difference(createdAt!).inHours;
    if (hours >= 48) return InboxPriority.urgent;
    if (hours >= 24) return InboxPriority.high;
    return InboxPriority.normal;
  }
}

enum InboxPriority {
  normal,
  high,
  urgent;

  String get arabicLabel {
    switch (this) {
      case InboxPriority.urgent:
        return 'عاجل';
      case InboxPriority.high:
        return 'مهم';
      case InboxPriority.normal:
        return 'جديد';
    }
  }
}