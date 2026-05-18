import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/family_proof_controller.dart';
import '../../data/models/family_proof_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/enums.dart';
import '../../widgets/common/app_search_bar.dart';
import '../../widgets/common/paginated_list_view.dart';
import 'family_proof_details_view.dart';
import 'widgets/family_proof_card.dart';

class FamilyProofView extends StatelessWidget {
  const FamilyProofView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FamilyProofController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الوثائق العائلية'),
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
            return Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  _StatCol(
                    label: 'الكل',
                    value: stats.total,
                    color: AppColors.textPrimary,
                  ),
                  _Sep(),
                  _StatCol(
                    label: 'معلقة',
                    value: stats.pending,
                    color: AppColors.warning,
                  ),
                  _Sep(),
                  _StatCol(
                    label: 'مقبولة',
                    value: stats.approved,
                    color: AppColors.success,
                  ),
                  _Sep(),
                  _StatCol(
                    label: 'مرفوضة',
                    value: stats.rejected,
                    color: AppColors.error,
                  ),
                ],
              ),
            );
          }),

          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: AppSearchBar(
              hint: 'بحث باسم الأب، الأم، نوع الوثيقة...',
              onChanged: controller.setSearch,
            ),
          ),

          // Status filter chips
          SizedBox(
            height: 40,
            child: Obx(
                  () => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _StatusChip(
                    label: 'الكل',
                    selected: controller.selectedStatus.value == null,
                    onTap: () => controller.setStatus(null),
                  ),
                  const SizedBox(width: 8),
                  _StatusChip(
                    label: 'معلقة',
                    color: AppColors.warning,
                    selected: controller.selectedStatus.value ==
                        VerificationStatus.PENDING,
                    onTap: () =>
                        controller.setStatus(VerificationStatus.PENDING),
                  ),
                  const SizedBox(width: 8),
                  _StatusChip(
                    label: 'مقبولة',
                    color: AppColors.success,
                    selected: controller.selectedStatus.value ==
                        VerificationStatus.APPROVED,
                    onTap: () =>
                        controller.setStatus(VerificationStatus.APPROVED),
                  ),
                  const SizedBox(width: 8),
                  _StatusChip(
                    label: 'مرفوضة',
                    color: AppColors.error,
                    selected: controller.selectedStatus.value ==
                        VerificationStatus.REJECTED,
                    onTap: () =>
                        controller.setStatus(VerificationStatus.REJECTED),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // List
          Expanded(
            child: PaginatedListView<FamilyProofModel>(
              controller: controller,
              emptyIcon: Icons.description_outlined,
              emptyTitle: 'لا توجد وثائق',
              emptySubtitle: 'لم يتم العثور على أي وثيقة',
              itemBuilder: (doc, _) => FamilyProofCard(
                document: doc,
                onTap: () async {
                  final result = await Get.to<bool>(
                        () => const FamilyProofDetailsView(),
                    arguments: doc.documentId,
                  );
                  if (result == true) {
                    controller.refresh();
                    controller.loadStats();
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────
class _StatCol extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatCol({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text('$value',
              style: AppTextStyles.h2.copyWith(color: color, fontSize: 20)),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _Sep extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 28, color: AppColors.divider);
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color? color;
  final bool selected;
  final VoidCallback onTap;

  const _StatusChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.primary;
    return Material(
      color: selected ? c : c.withOpacity(0.1),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTextStyles.labelMedium.copyWith(
              color: selected ? Colors.white : c,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}