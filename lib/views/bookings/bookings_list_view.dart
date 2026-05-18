import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/bookings_controller.dart';
import '../../data/models/booking_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/enums.dart';
import '../../utils/helpers.dart';
import '../../widgets/common/app_search_bar.dart';
import '../../widgets/common/paginated_list_view.dart';
import 'booking_details_view.dart';
import 'widgets/booking_card.dart';

class BookingsListView extends StatelessWidget {
  const BookingsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BookingsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الحجوزات'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () => _showFiltersSheet(context, controller),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: AppSearchBar(
              hint: 'بحث بالاسم، البريد، الباقة...',
              onChanged: controller.setSearch,
            ),
          ),

          // Active filters chips — wrapped properly in Obx
          Obx(() {
            final status = controller.selectedStatus.value;
            final packageType = controller.selectedPackageType.value;
            final hasFilters = status != null || packageType != null;

            if (!hasFilters) return const SizedBox.shrink();

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    if (status != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: _FilterChip(
                          label: status.arabicName,
                          onRemove: () => controller.setStatusFilter(null),
                        ),
                      ),
                    if (packageType != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: _FilterChip(
                          label: packageType == 'HAJJ' ? 'حج' : 'عمرة',
                          onRemove: () => controller.setPackageTypeFilter(null),
                        ),
                      ),
                    TextButton.icon(
                      onPressed: controller.clearFilters,
                      icon: const Icon(Icons.clear_all, size: 18),
                      label: const Text('مسح الفلاتر'),
                    ),
                  ],
                ),
              ),
            );
          }),

          // Total count — wrapped in Obx watching items
          Obx(() {
            // ✅ نقرأ items.length عشان Obx يلاحظ التغييرات
            final count = controller.items.length;
            final total = controller.totalCount;
            if (count == 0) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  Text(
                    'الإجمالي: $total حجز',
                    style: AppTextStyles.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }),

          // List
          Expanded(
            child: PaginatedListView<BookingModel>(
              controller: controller,
              emptyIcon: Icons.inbox_outlined,
              emptyTitle: 'لا توجد حجوزات',
              emptySubtitle: 'لم يتم العثور على أي حجز يطابق البحث',
              itemBuilder: (booking, index) => BookingCard(
                booking: booking,
                onTap: () => Get.to(
                      () => const BookingDetailsView(),
                  arguments: booking.bookingId,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFiltersSheet(BuildContext context, BookingsController c) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _FiltersSheet(controller: c),
    );
  }
}

// ─────────────────────────────────────────────────────
// Filter chip widget
// ─────────────────────────────────────────────────────
class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _FilterChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTextStyles.labelMedium
                .copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 16, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// Filters bottom sheet
// ─────────────────────────────────────────────────────
class _FiltersSheet extends StatelessWidget {
  final BookingsController controller;
  const _FiltersSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('فلترة الحجوزات', style: AppTextStyles.h2),
          const SizedBox(height: 24),

          // Status filter
          Text('الحالة', style: AppTextStyles.labelLarge),
          const SizedBox(height: 8),
          Obx(() {
            final selected = controller.selectedStatus.value;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: BookingStatus.values.map((s) {
                final isSelected = selected == s;
                return ChoiceChip(
                  label: Text(s.arabicName),
                  selected: isSelected,
                  onSelected: (v) {
                    controller.setStatusFilter(v ? s : null);
                  },
                  selectedColor: Helpers.getBookingStatusColor(s),
                  labelStyle: AppTextStyles.labelMedium.copyWith(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: 20),

          // Package type filter
          Text('نوع الباقة', style: AppTextStyles.labelLarge),
          const SizedBox(height: 8),
          Obx(() {
            final selected = controller.selectedPackageType.value;
            return Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('حج'),
                  selected: selected == 'HAJJ',
                  onSelected: (v) {
                    controller.setPackageTypeFilter(v ? 'HAJJ' : null);
                  },
                  selectedColor: AppColors.primary,
                  labelStyle: AppTextStyles.labelMedium.copyWith(
                    color: selected == 'HAJJ'
                        ? Colors.white
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                ChoiceChip(
                  label: const Text('عمرة'),
                  selected: selected == 'UMRAH',
                  onSelected: (v) {
                    controller.setPackageTypeFilter(v ? 'UMRAH' : null);
                  },
                  selectedColor: AppColors.secondary,
                  labelStyle: AppTextStyles.labelMedium.copyWith(
                    color: selected == 'UMRAH'
                        ? Colors.white
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 32),

          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    controller.clearFilters();
                    Get.back();
                  },
                  child: const Text('مسح الكل'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  child: const Text('تطبيق'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}