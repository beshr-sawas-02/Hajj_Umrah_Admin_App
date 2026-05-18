import 'dart:async';
import 'package:get/get.dart';

import '../data/models/inbox_model.dart';
import '../data/repositories/dashboard_repository.dart';
import '../utils/helpers.dart';

class InboxController extends GetxController {
  final DashboardRepository _repo = Get.find<DashboardRepository>();

  final inbox = Rxn<InboxData>();
  final isLoading = false.obs;
  final selectedFilter = Rx<InboxFilter>(InboxFilter.all);

  Timer? _pollTimer;
  static const _pollInterval = Duration(seconds: 15);

  @override
  void onInit() {
    super.onInit();
    loadInbox();
    _startPolling();
  }

  @override
  void onClose() {
    _pollTimer?.cancel();
    super.onClose();
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(
      _pollInterval,
          (_) => loadInbox(silent: true),
    );
  }

  Future<void> loadInbox({bool silent = false}) async {
    try {
      if (!silent) isLoading.value = true;
      inbox.value = await _repo.getInbox();
    } catch (e) {
      if (!silent) Helpers.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void setFilter(InboxFilter filter) {
    selectedFilter.value = filter;
  }

  /// إجمالي العناصر بانتظار المراجعة
  int get totalCount => inbox.value?.counts.total ?? 0;

  /// عناصر مفلترة حسب الـ filter النشط
  List<InboxItem> get filteredItems {
    final data = inbox.value;
    if (data == null) return [];

    final all = data.allItems;
    switch (selectedFilter.value) {
      case InboxFilter.all:
        return all;
      case InboxFilter.passports:
        return all.where((i) => i.type == InboxItemType.passport).toList();
      case InboxFilter.documents:
        return all.where((i) => i.type == InboxItemType.document).toList();
      case InboxFilter.embassy:
        return all.where((i) => i.type == InboxItemType.embassy).toList();
    }
  }

  /// تجميع العناصر حسب الأولوية
  Map<InboxPriority, List<InboxItem>> get itemsByPriority {
    final result = <InboxPriority, List<InboxItem>>{
      InboxPriority.urgent: [],
      InboxPriority.high: [],
      InboxPriority.normal: [],
    };
    for (final item in filteredItems) {
      result[item.priority]!.add(item);
    }
    return result;
  }
}

enum InboxFilter {
  all,
  passports,
  documents,
  embassy;

  String get arabicLabel {
    switch (this) {
      case InboxFilter.all:
        return 'الكل';
      case InboxFilter.passports:
        return 'جوازات';
      case InboxFilter.documents:
        return 'وثائق';
      case InboxFilter.embassy:
        return 'سفارة';
    }
  }
}