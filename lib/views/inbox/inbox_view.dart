import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/inbox_controller.dart';
import '../../data/models/inbox_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/common/state_widgets.dart';
import '../bookings/booking_details_view.dart';
import '../family_proof/family_proof_details_view.dart';
import '../passports/passport_verify_view.dart';
import 'widgets/inbox_item_card.dart';

class InboxView extends StatelessWidget {
  const InboxView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<InboxController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('بانتظار مراجعتك'),
        actions: [
          Obx(() {
            if (controller.isLoading.value) {
              return const Padding(
                padding: EdgeInsetsDirectional.only(end: 16),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            }
            return IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () => controller.loadInbox(),
            );
          }),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.inbox.value == null) {
          return const LoadingState();
        }

        final data = controller.inbox.value;
        if (data == null) {
          return const ErrorState(message: 'تعذّر تحميل البيانات');
        }

        return RefreshIndicator(
          onRefresh: () => controller.loadInbox(),
          color: AppColors.primary,
          child: Column(
            children: [
              _buildSummaryCard(data.counts),
              _buildFilterChips(controller),
              const SizedBox(height: 8),
              Expanded(child: _buildList(controller, context)),
            ],
          ),
        );
      }),
    );
  }

  // ─────────────────────────────────────────────────────
  // Summary Card
  // ─────────────────────────────────────────────────────
  Widget _buildSummaryCard(InboxCounts counts) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: counts.total == 0
              ? [
            AppColors.success.withOpacity(0.15),
            AppColors.success.withOpacity(0.05),
          ]
              : [
            AppColors.primary,
            AppColors.primary.withOpacity(0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: counts.total == 0
          ? Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_outline,
              color: AppColors.success,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'كل شي تمام! 🎉',
                  style: AppTextStyles.h3.copyWith(
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'لا يوجد عناصر بانتظار المراجعة',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
        ],
      )
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    '${counts.total}',
                    style: AppTextStyles.h2.copyWith(
                      color: Colors.white,
                      fontSize: 22,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'عنصر بحاجة مراجعة',
                      style: AppTextStyles.h3.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'مرتّبة حسب الأقدم أولاً',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white.withOpacity(0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _MiniStat(
                icon: Icons.badge_rounded,
                value: counts.passports,
                label: 'جوازات',
              ),
              _MiniStat(
                icon: Icons.description_rounded,
                value: counts.documents,
                label: 'وثائق',
              ),
              _MiniStat(
                icon: Icons.account_balance_rounded,
                value: counts.embassy,
                label: 'سفارة',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────
  // Filter chips
  // ─────────────────────────────────────────────────────
  Widget _buildFilterChips(InboxController controller) {
    return SizedBox(
      height: 44,
      child: Obx(() {
        final selected = controller.selectedFilter.value;
        return ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: InboxFilter.values.map((f) {
            final isSelected = selected == f;
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Material(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: () => controller.setFilter(f),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      f.arabicLabel,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: isSelected
                            ? Colors.white
                            : AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      }),
    );
  }

  // ─────────────────────────────────────────────────────
  // ✨ List with priority sections (مبسّط)
  // ─────────────────────────────────────────────────────
  Widget _buildList(InboxController controller, BuildContext context) {
    return Obx(() {
      // قراءة reactive
      final items = controller.filteredItems;
      final filter = controller.selectedFilter.value;

      if (items.isEmpty) {
        return ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.5,
              child: EmptyState(
                icon: Icons.inbox_outlined,
                title: 'لا يوجد عناصر',
                subtitle: filter == InboxFilter.all
                    ? 'كل شي تمت مراجعته'
                    : 'لا توجد ${filter.arabicLabel} بانتظار المراجعة',
              ),
            ),
          ],
        );
      }

      // ✨ تجميع حسب الأولوية مباشرة من العناصر المفلترة
      final urgent = <InboxItem>[];
      final high = <InboxItem>[];
      final normal = <InboxItem>[];

      for (final item in items) {
        switch (item.priority) {
          case InboxPriority.urgent:
            urgent.add(item);
            break;
          case InboxPriority.high:
            high.add(item);
            break;
          case InboxPriority.normal:
            normal.add(item);
            break;
        }
      }

      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (urgent.isNotEmpty) ...[
            _SectionHeader(
              icon: Icons.priority_high_rounded,
              title: 'عاجل',
              count: urgent.length,
              color: AppColors.error,
              subtitle: 'أكثر من 48 ساعة',
            ),
            const SizedBox(height: 8),
            ...urgent.map((item) => InboxItemCard(
              item: item,
              onTap: () => _handleItemTap(item, controller, context),
            )),
            const SizedBox(height: 16),
          ],
          if (high.isNotEmpty) ...[
            _SectionHeader(
              icon: Icons.access_time,
              title: 'مهم',
              count: high.length,
              color: AppColors.warning,
              subtitle: 'منذ يوم كامل',
            ),
            const SizedBox(height: 8),
            ...high.map((item) => InboxItemCard(
              item: item,
              onTap: () => _handleItemTap(item, controller, context),
            )),
            const SizedBox(height: 16),
          ],
          if (normal.isNotEmpty) ...[
            _SectionHeader(
              icon: Icons.fiber_new_rounded,
              title: 'جديد',
              count: normal.length,
              color: AppColors.primary,
              subtitle: 'خلال 24 ساعة',
            ),
            const SizedBox(height: 8),
            ...normal.map((item) => InboxItemCard(
              item: item,
              onTap: () => _handleItemTap(item, controller, context),
            )),
          ],
        ],
      );
    });
  }

  // ─────────────────────────────────────────────────────
  // Item tap handler
  // ─────────────────────────────────────────────────────
  Future<void> _handleItemTap(
      InboxItem item,
      InboxController controller,
      BuildContext context,
      ) async {
    bool? result;

    switch (item.type) {
      case InboxItemType.passport:
        result = await Get.to<bool>(
              () => const PassportVerifyView(),
          arguments: item.id,
        );
        break;
      case InboxItemType.document:
        result = await Get.to<bool>(
              () => const FamilyProofDetailsView(),
          arguments: item.id,
        );
        break;
      case InboxItemType.embassy:
        if (item.bookingId != null) {
          result = await Get.to<bool>(
                () => const BookingDetailsView(),
            arguments: item.bookingId,
          );
        }
        break;
    }

    if (result == true) {
      await controller.loadInbox();
    }
  }
}

// ─────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────
class _MiniStat extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;

  const _MiniStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        margin: const EdgeInsetsDirectional.only(end: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(height: 4),
            Text(
              '$value',
              style: AppTextStyles.h3.copyWith(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: Colors.white.withOpacity(0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;
  final Color color;
  final String subtitle;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.count,
    required this.color,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Text(title, style: AppTextStyles.h3.copyWith(color: color)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: AppTextStyles.labelSmall.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Spacer(),
          Text(subtitle, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}