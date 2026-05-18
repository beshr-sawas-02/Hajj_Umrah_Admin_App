import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/dashboard_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/helpers.dart';
import '../../widgets/cards/kpi_card.dart';
import '../../widgets/charts/growth_line_chart.dart';
import '../../widgets/common/state_widgets.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DashboardController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة التحكم'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: controller.refresh,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.stats.value.totalUsers == 0) {
          return const LoadingState();
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.stats.value.totalUsers == 0) {
          return ErrorState(
            message: controller.errorMessage.value,
            onRetry: controller.loadAll,
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refresh,
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAlertsRow(controller),
                const SizedBox(height: 24),
                _buildSectionTitle('المؤشرات الرئيسية'),
                const SizedBox(height: 12),
                _buildKpiGrid(controller),
                const SizedBox(height: 24),
                _buildSectionTitle('نمو المستخدمين'),
                const SizedBox(height: 12),
                GrowthLineChart(
                  title: 'المستخدمون الجدد (آخر 12 شهر)',
                  data: controller.usersGrowth,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 16),
                _buildSectionTitle('نمو الحجوزات'),
                const SizedBox(height: 12),
                GrowthLineChart(
                  title: 'الحجوزات (آخر 12 شهر)',
                  data: controller.bookingsGrowth,
                  color: AppColors.info,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(text, style: AppTextStyles.h2),
    );
  }

  Widget _buildAlertsRow(DashboardController c) {
    final stats = c.stats.value;
    final hasAlerts = stats.pendingPassports > 0 ||
        stats.pendingFamilyProofs > 0 ||
        stats.pendingEmbassy > 0;
    if (!hasAlerts) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.warning,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.notifications_active_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('عناصر تنتظر مراجعتك',
                    style: AppTextStyles.h3
                        .copyWith(color: AppColors.warning)),
                const SizedBox(height: 4),
                Text(
                  '${stats.pendingPassports} جواز • '
                      '${stats.pendingFamilyProofs} وثيقة • '
                      '${stats.pendingEmbassy} طلب سفارة',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiGrid(DashboardController c) {
    final stats = c.stats.value;
    final cmp = c.comparison.value;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.05,
      children: [
        KpiCard(
          title: 'إجمالي المستخدمين',
          value: Helpers.formatNumber(stats.totalUsers),
          icon: Icons.people_alt_rounded,
          color: AppColors.info,
          changePercent: cmp.users.change,
          subtitle: '${stats.activeUsers} نشط',
        ),
        KpiCard(
          title: 'إجمالي الحجوزات',
          value: Helpers.formatNumber(stats.totalBookings),
          icon: Icons.book_online_rounded,
          color: AppColors.primary,
          changePercent: cmp.bookings.change,
          subtitle: '${stats.confirmedBookings} مؤكد',
        ),
        KpiCard(
          title: 'حجوزات معلقة',
          value: Helpers.formatNumber(stats.pendingBookings),
          icon: Icons.access_time_rounded,
          color: AppColors.warning,
          subtitle: 'تنتظر المراجعة',
        ),
        KpiCard(
          title: 'الباقات',
          value: Helpers.formatNumber(stats.totalPackages),
          icon: Icons.card_travel_rounded,
          color: AppColors.secondary,
          subtitle: 'باقة متاحة',
        ),
        KpiCard(
          title: 'جوازات معلقة',
          value: Helpers.formatNumber(stats.pendingPassports),
          icon: Icons.badge_rounded,
          color: AppColors.error,
          subtitle: 'تحتاج مراجعة',
        ),
        KpiCard(
          title: 'طلبات السفارة',
          value: Helpers.formatNumber(stats.pendingEmbassy),
          icon: Icons.account_balance_rounded,
          color: AppColors.statusCompleted,
          subtitle: 'قيد المراجعة',
        ),
      ],
    );
  }
}