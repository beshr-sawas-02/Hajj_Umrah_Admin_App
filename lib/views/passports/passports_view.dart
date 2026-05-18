import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/passports_controller.dart';
import '../../data/models/passport_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/common/app_search_bar.dart';
import '../../widgets/common/paginated_list_view.dart';
import 'passport_verify_view.dart';
import 'widgets/passport_card.dart';
import 'widgets/passport_stats_strip.dart';

class PassportsView extends StatelessWidget {
  const PassportsView({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ سجّل الـ controller إذا مو موجود
    if (!Get.isRegistered<PassportsController>()) {
      Get.put(PassportsController());
    }
    final controller = Get.find<PassportsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الجوازات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              controller.loadFirst();
              controller.loadStats();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats strip
          Obx(() {
            final stats = controller.stats.value;
            if (stats == null) return const SizedBox.shrink();
            return PassportStatsStrip(stats: stats);
          }),

          // Toggle: All vs Pending only
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Obx(
                  () => Row(
                children: [
                  Expanded(
                    child: _ToggleButton(
                      label: 'الكل',
                      icon: Icons.all_inclusive_rounded,
                      selected: !controller.showOnlyPending.value,
                      onTap: () {
                        if (controller.showOnlyPending.value) {
                          controller.togglePendingOnly();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ToggleButton(
                      label: 'بحاجة مراجعة',
                      icon: Icons.warning_amber_rounded,
                      selected: controller.showOnlyPending.value,
                      badgeCount: controller.stats.value?.pending,
                      onTap: () {
                        if (!controller.showOnlyPending.value) {
                          controller.togglePendingOnly();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Search bar (only in "All" mode)
          Obx(() {
            if (controller.showOnlyPending.value) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: AppSearchBar(
                hint: 'بحث برقم الجواز، الاسم...',
                onChanged: controller.setSearch,
              ),
            );
          }),

          const SizedBox(height: 8),

          // List
          Expanded(
            child: PaginatedListView<PassportModel>(
              controller: controller,
              emptyIcon: Icons.badge_outlined,
              emptyTitle: 'لا توجد جوازات',
              emptySubtitle: 'لم يتم العثور على أي جواز',
              itemBuilder: (passport, _) => PassportCard(
                passport: passport,
                onTap: () => Get.to(
                      () => const PassportVerifyView(),
                  arguments: passport.passportId,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// Toggle button (Pill style)
// ─────────────────────────────────────────────────────
class _ToggleButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final int? badgeCount;
  final VoidCallback onTap;

  const _ToggleButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.badgeCount,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badgeCount != null && badgeCount! > 0) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : AppColors.error,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: AppTextStyles.caption.copyWith(
                      color: selected ? AppColors.primary : Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}