import 'dart:async';
import 'package:get/get.dart';
import '../data/models/dashboard_model.dart';
import '../data/repositories/dashboard_repository.dart';
import '../utils/helpers.dart';

class DashboardController extends GetxController {
  final DashboardRepository _repo = Get.find<DashboardRepository>();

  final stats = DashboardStats.empty().obs;
  final comparison = StatsComparison.empty().obs;
  final usersGrowth = <GrowthDataPoint>[].obs;
  final bookingsGrowth = <GrowthDataPoint>[].obs;

  final isLoading = false.obs;
  final isRefreshing = false.obs;
  final errorMessage = ''.obs;

  Timer? _pollingTimer;
  static const _pollingInterval = Duration(seconds: 15);

  @override
  void onInit() {
    super.onInit();
    loadAll();
    _startPolling();
  }

  @override
  void onClose() {
    _pollingTimer?.cancel();
    super.onClose();
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(
      _pollingInterval,
          (_) => silentRefresh(),
    );
  }

  Future<void> loadAll() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      await Future.wait([
        _loadStats(),
        _loadComparison(),
        _loadUsersGrowth(),
        _loadBookingsGrowth(),
      ]);
    } catch (e) {
      errorMessage.value = e.toString();
      Helpers.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refresh() async {
    isRefreshing.value = true;
    await loadAll();
    isRefreshing.value = false;
  }

  /// تحديث صامت — للـ polling والـ tab tap
  Future<void> silentRefresh() async {
    try {
      await Future.wait([
        _loadStats(),
        _loadComparison(),
      ]);
    } catch (_) {
      // silent — لا نُظهر خطأ
    }
  }

  Future<void> _loadStats() async {
    final result = await _repo.getDashboardStats();
    stats.value = result;
  }

  Future<void> _loadComparison() async {
    final result = await _repo.getStatsComparison();
    comparison.value = result;
  }

  Future<void> _loadUsersGrowth() async {
    final result = await _repo.getUsersGrowth();
    usersGrowth.assignAll(result);
  }

  Future<void> _loadBookingsGrowth() async {
    final result = await _repo.getBookingsGrowth();
    bookingsGrowth.assignAll(result);
  }
}