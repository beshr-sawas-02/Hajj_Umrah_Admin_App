import 'dart:async';
import 'package:get/get.dart';
import '../data/models/pagination_model.dart';
import '../utils/helpers.dart';

/// Base controller for paginated list screens.
/// Handles pagination, search, refresh, loading more, and auto-refresh (polling).
abstract class PaginatedListController<T> extends GetxController {
  // Data
  final items = <T>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final isRefreshing = false.obs;
  final errorMessage = ''.obs;

  // Pagination
  PaginationMeta? meta;
  final currentPage = 1.obs;

  // Search
  final searchQuery = ''.obs;

  // ─── Polling ───
  Timer? _pollingTimer;
  bool _isSilentRefreshing = false;

  /// فترة التحديث التلقائي. عدّلها بالـ subclass إذا بدك.
  Duration get pollingInterval => const Duration(seconds: 15);

  /// هل يدعم الـ polling؟ بعض الشاشات ممكن ما تحتاجه.
  bool get pollingEnabled => true;

  /// Override this to fetch a specific page from the API.
  Future<PaginatedResponse<T>> fetchPage(int page);

  @override
  void onInit() {
    super.onInit();
    loadFirst();
  }

  @override
  void onClose() {
    stopPolling();
    super.onClose();
  }

  Future<void> loadFirst() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      currentPage.value = 1;
      final response = await fetchPage(1);
      items.assignAll(response.data);
      meta = response.meta;
    } catch (e) {
      errorMessage.value = e.toString();
      Helpers.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refresh() async {
    isRefreshing.value = true;
    try {
      currentPage.value = 1;
      final response = await fetchPage(1);
      items.assignAll(response.data);
      meta = response.meta;
    } catch (e) {
      Helpers.showError(e.toString());
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value) return;
    if (meta == null || !meta!.hasNextPage) return;

    try {
      isLoadingMore.value = true;
      final nextPage = currentPage.value + 1;
      final response = await fetchPage(nextPage);
      items.addAll(response.data);
      meta = response.meta;
      currentPage.value = nextPage;
    } catch (e) {
      Helpers.showError(e.toString());
    } finally {
      isLoadingMore.value = false;
    }
  }

  void setSearch(String query) {
    searchQuery.value = query;
    loadFirst();
  }

  void clearSearch() {
    searchQuery.value = '';
    loadFirst();
  }

  bool get hasMore => meta?.hasNextPage ?? false;
  int get totalCount => meta?.total ?? 0;

  // ─────────────────────────────────────────────────────
  // ✨ Polling — Auto-refresh
  // ─────────────────────────────────────────────────────

  /// شغّل التحديث التلقائي. آمن لو استدعيته أكثر من مرة.
  void startPolling() {
    if (!pollingEnabled) return;
    if (_pollingTimer?.isActive == true) return;
    _pollingTimer = Timer.periodic(pollingInterval, (_) => _silentRefresh());
  }

  /// أوقف التحديث التلقائي.
  void stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  /// تحديث صامت — بدون loading indicator، بدون مسح الـ list.
  Future<void> _silentRefresh() async {
    if (_isSilentRefreshing) return;
    if (isLoading.value || isRefreshing.value || isLoadingMore.value) return;

    _isSilentRefreshing = true;
    try {
      final response = await fetchPage(1);
      // assignAll أنعم من value= ما يعمل flicker ولا يخسر الـ scroll position
      items.assignAll(response.data);
      meta = response.meta;
      currentPage.value = 1;
      // Hook اختياري للـ subclass (مثلاً تحديث stats)
      onSilentRefreshComplete();
    } catch (_) {
      // تجاهل بصمت — التحديث التلقائي ما يلازمه يزعج المستخدم
    } finally {
      _isSilentRefreshing = false;
    }
  }

  /// hook يُستدعى بعد كل polling refresh ناجح.
  /// override لتحديث بيانات إضافية (مثل stats).
  void onSilentRefreshComplete() {}
}