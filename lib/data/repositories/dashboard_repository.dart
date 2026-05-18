import 'package:get/get.dart' hide Response, FormData, MultipartFile;

import '../../utils/api_endpoints.dart';
import '../models/dashboard_model.dart';
import '../models/inbox_model.dart';
import '../providers/api_provider.dart';

class DashboardRepository {
  final ApiProvider _api = Get.find<ApiProvider>();

  Future<DashboardStats> getDashboardStats() async {
    final response = await _api.get(ApiEndpoints.dashboard);
    return DashboardStats.fromJson(response.data);
  }

  Future<StatsComparison> getStatsComparison() async {
    final response = await _api.get(ApiEndpoints.statsComparison);
    return StatsComparison.fromJson(response.data);
  }

  Future<List<GrowthDataPoint>> getUsersGrowth({String period = 'monthly'}) async {
    final response = await _api.get(
      ApiEndpoints.usersGrowth,
      queryParameters: {'period': period},
    );
    return (response.data as List)
        .map((e) => GrowthDataPoint.fromJson(e))
        .toList();
  }

  Future<List<GrowthDataPoint>> getBookingsGrowth({String period = 'monthly'}) async {
    final response = await _api.get(
      ApiEndpoints.bookingsGrowth,
      queryParameters: {'period': period},
    );
    return (response.data as List)
        .map((e) => GrowthDataPoint.fromJson(e))
        .toList();
  }

  /// ✨ جديد: جلب صندوق الوارد
  Future<InboxData> getInbox() async {
    final response = await _api.get(ApiEndpoints.inbox);
    final data = response.data is Map && response.data['data'] != null
        ? response.data['data']
        : response.data;
    return InboxData.fromJson(data as Map<String, dynamic>);
  }
}