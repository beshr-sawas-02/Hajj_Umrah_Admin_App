class DashboardStats {
  final int totalUsers;
  final int activeUsers;
  final int totalBookings;
  final int pendingBookings;
  final int confirmedBookings;
  final int totalPackages;
  final int pendingPassports;
  final int pendingEmbassy;
  final int pendingFamilyProofs;
  final List<BookingStatusCount> bookingsByStatus;

  DashboardStats({
    required this.totalUsers,
    required this.activeUsers,
    required this.totalBookings,
    required this.pendingBookings,
    required this.confirmedBookings,
    required this.totalPackages,
    required this.pendingPassports,
    required this.pendingEmbassy,
    required this.pendingFamilyProofs,
    this.bookingsByStatus = const [],
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    final users = json['users'] as Map<String, dynamic>? ?? {};
    final bookings = json['bookings'] as Map<String, dynamic>? ?? {};
    final pending = json['pending'] as Map<String, dynamic>? ?? {};
    final byStatus = bookings['byStatus'] as List? ?? [];

    return DashboardStats(
      totalUsers: users['total'] ?? 0,
      activeUsers: users['active'] ?? 0,
      totalBookings: bookings['total'] ?? 0,
      pendingBookings: bookings['pending'] ?? 0,
      confirmedBookings: bookings['confirmed'] ?? 0,
      totalPackages: json['packages'] ?? 0,
      pendingPassports: pending['passports'] ?? 0,
      pendingEmbassy: pending['embassy'] ?? 0,
      pendingFamilyProofs: pending['familyProofs'] ?? 0,
      bookingsByStatus:
      byStatus.map((e) => BookingStatusCount.fromJson(e)).toList(),
    );
  }

  factory DashboardStats.empty() => DashboardStats(
    totalUsers: 0,
    activeUsers: 0,
    totalBookings: 0,
    pendingBookings: 0,
    confirmedBookings: 0,
    totalPackages: 0,
    pendingPassports: 0,
    pendingEmbassy: 0,
    pendingFamilyProofs: 0,
  );
}

class BookingStatusCount {
  final String status;
  final int count;

  BookingStatusCount({required this.status, required this.count});

  factory BookingStatusCount.fromJson(Map<String, dynamic> json) {
    return BookingStatusCount(
      status: json['status'] ?? '',
      count: json['count'] ?? 0,
    );
  }
}

class StatsComparison {
  final ComparisonValue users;
  final ComparisonValue bookings;
  final ComparisonValue revenue;

  StatsComparison({
    required this.users,
    required this.bookings,
    required this.revenue,
  });

  factory StatsComparison.fromJson(Map<String, dynamic> json) {
    return StatsComparison(
      users: ComparisonValue.fromJson(json['users'] ?? {}),
      bookings: ComparisonValue.fromJson(json['bookings'] ?? {}),
      revenue: ComparisonValue.fromJson(json['revenue'] ?? {}),
    );
  }

  factory StatsComparison.empty() => StatsComparison(
    users: ComparisonValue.empty(),
    bookings: ComparisonValue.empty(),
    revenue: ComparisonValue.empty(),
  );
}

class ComparisonValue {
  final num current;
  final num previous;
  final num change;

  ComparisonValue({
    required this.current,
    required this.previous,
    required this.change,
  });

  factory ComparisonValue.fromJson(Map<String, dynamic> json) {
    return ComparisonValue(
      current: json['current'] ?? 0,
      previous: json['previous'] ?? 0,
      change: json['change'] ?? 0,
    );
  }

  factory ComparisonValue.empty() =>
      ComparisonValue(current: 0, previous: 0, change: 0);

  bool get isPositive => change > 0;
  bool get isNegative => change < 0;
}

class GrowthDataPoint {
  final DateTime period;
  final int count;

  GrowthDataPoint({required this.period, required this.count});

  factory GrowthDataPoint.fromJson(Map<String, dynamic> json) {
    return GrowthDataPoint(
      period: DateTime.parse(json['period']),
      count: json['count'] ?? 0,
    );
  }
}