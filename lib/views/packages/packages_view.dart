import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/packages_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/enums.dart';
import '../../widgets/common/state_widgets.dart';
import 'package_form_view.dart';
import 'widgets/package_card.dart';

class PackagesView extends StatelessWidget {
  const PackagesView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(PackagesController());
    final controller = Get.find<PackagesController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الباقات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: controller.refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          // Type filter
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Obx(
                  () => Row(
                children: [
                  Expanded(
                    child: _TypeChip(
                      label: 'الكل',
                      icon: Icons.all_inclusive,
                      selected: controller.selectedType.value == null,
                      color: AppColors.primary,
                      onTap: () => controller.setType(null),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TypeChip(
                      label: 'حج',
                      icon: Icons.mosque_rounded,
                      selected:
                      controller.selectedType.value == PackageType.HAJJ,
                      color: AppColors.primary,
                      onTap: () => controller.setType(PackageType.HAJJ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TypeChip(
                      label: 'عمرة',
                      icon: Icons.card_travel_rounded,
                      selected:
                      controller.selectedType.value == PackageType.UMRAH,
                      color: AppColors.secondary,
                      onTap: () => controller.setType(PackageType.UMRAH),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.packages.isEmpty) {
                return const LoadingState();
              }
              if (controller.packages.isEmpty) {
                return RefreshIndicator(
                  onRefresh: controller.refresh,
                  color: AppColors.primary,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: const EmptyState(
                        icon: Icons.card_travel_outlined,
                        title: 'لا توجد باقات',
                        subtitle: 'اضغط + لإضافة باقة جديدة',
                      ),
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.refresh,
                color: AppColors.primary,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: controller.packages.length,
                  itemBuilder: (_, i) {
                    final pkg = controller.packages[i];
                    return PackageCard(
                      package: pkg,
                      onEdit: () => Get.to(() => PackageFormView(package: pkg)),
                      onDelete: () => controller.deletePackage(pkg.packageId),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const PackageFormView()),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'إضافة باقة',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? color : color.withOpacity(0.08),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : color.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 18, color: selected ? Colors.white : color),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: selected ? Colors.white : color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}