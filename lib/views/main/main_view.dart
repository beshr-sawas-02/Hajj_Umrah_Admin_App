import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/inbox_controller.dart';
import '../../controllers/main_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../bookings/bookings_list_view.dart';
import '../dashboard/dashboard_view.dart';
import '../embassy/embassy_view.dart';
import '../inbox/inbox_view.dart';
import 'more_view.dart';

class MainView extends StatelessWidget {
  const MainView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MainController>();

    // ترتيب الـ tabs:
    // 0 = الرئيسية (Dashboard)
    // 1 = الحجوزات
    // 2 = بانتظارك (Inbox)
    // 3 = السفارة
    // 4 = المزيد
    final pages = const [
      DashboardView(),
      BookingsListView(),
      InboxView(),
      EmbassyView(),
      MoreView(),
    ];

    return Scaffold(
      body: Obx(
            () => IndexedStack(
          index: controller.currentIndex.value,
          children: pages,
        ),
      ),
      bottomNavigationBar: Obx(
            () => Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: controller.currentIndex.value,
              onTap: controller.changeTab,
              backgroundColor: AppColors.surface,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: AppColors.textTertiary,
              showSelectedLabels: true,
              showUnselectedLabels: true,
              selectedLabelStyle: AppTextStyles.labelSmall.copyWith(
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: AppTextStyles.labelSmall,
              elevation: 0,
              items: [
                const BottomNavigationBarItem(
                  icon: Icon(Icons.dashboard_outlined),
                  activeIcon: Icon(Icons.dashboard_rounded),
                  label: 'الرئيسية',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.book_online_outlined),
                  activeIcon: Icon(Icons.book_online_rounded),
                  label: 'الحجوزات',
                ),
                BottomNavigationBarItem(
                  icon: _InboxIcon(isActive: false),
                  activeIcon: _InboxIcon(isActive: true),
                  label: 'بانتظارك',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.account_balance_outlined),
                  activeIcon: Icon(Icons.account_balance_rounded),
                  label: 'السفارة',
                ),
                const BottomNavigationBarItem(
                  icon: Icon(Icons.more_horiz),
                  activeIcon: Icon(Icons.more_horiz),
                  label: 'المزيد',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// ✨ Inbox icon with badge counter
// ─────────────────────────────────────────────────────
class _InboxIcon extends StatelessWidget {
  final bool isActive;

  const _InboxIcon({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = Get.isRegistered<InboxController>()
          ? Get.find<InboxController>().totalCount
          : 0;

      return Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            isActive ? Icons.inbox_rounded : Icons.inbox_outlined,
          ),
          if (count > 0)
            Positioned(
              right: -6,
              top: -4,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 5,
                  vertical: 1,
                ),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.surface, width: 1.5),
                ),
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                child: Text(
                  count > 99 ? '99+' : '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
        ],
      );
    });
  }
}