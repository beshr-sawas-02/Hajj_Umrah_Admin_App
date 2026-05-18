import 'package:get/get.dart';
import 'bookings_controller.dart';
import 'dashboard_controller.dart';
import 'embassy_controller.dart';
import 'inbox_controller.dart';

class MainController extends GetxController {
  final currentIndex = 0.obs;

  // ترتيب الـ tabs:
  // 0 = الرئيسية، 1 = الحجوزات، 2 = بانتظارك، 3 = السفارة، 4 = المزيد
  static const _dashboardTabIndex = 0;
  static const _bookingsTabIndex = 1;
  static const _inboxTabIndex = 2;
  static const _embassyTabIndex = 3;

  void changeTab(int index) {
    switch (index) {
      case _dashboardTabIndex:
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().silentRefresh();
        }
        break;
      case _bookingsTabIndex:
        if (Get.isRegistered<BookingsController>()) {
          Get.find<BookingsController>().refresh();
        }
        break;
      case _inboxTabIndex:
        if (Get.isRegistered<InboxController>()) {
          Get.find<InboxController>().loadInbox(silent: true);
        }
        break;
      case _embassyTabIndex:
        if (Get.isRegistered<EmbassyController>()) {
          final c = Get.find<EmbassyController>();
          c.refresh();
          c.loadStats();
        }
        break;
    }
    currentIndex.value = index;
  }
}