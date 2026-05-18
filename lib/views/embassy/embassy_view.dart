import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/embassy_controller.dart';
import '../../data/models/embassy_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/enums.dart';
import '../../utils/helpers.dart';
import '../../widgets/common/app_search_bar.dart';
import '../../widgets/common/paginated_list_view.dart';
import 'widgets/embassy_card.dart';
import 'widgets/embassy_update_sheet.dart';
import 'widgets/upload_report_dialog.dart';

class EmbassyView extends StatelessWidget {
  const EmbassyView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EmbassyController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('نتائج السفارة'),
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
          // ✨ زر رفع Excel
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: _buildUploadSection(context, controller),
          ),

          // Stats
          Obx(() {
            final stats = controller.stats.value;
            if (stats == null) return const SizedBox.shrink();
            return Container(
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      _StatCol(
                        label: 'الكل',
                        value: '${stats.total}',
                        color: AppColors.textPrimary,
                      ),
                      _Sep(),
                      _StatCol(
                        label: 'معلقة',
                        value: '${stats.pending}',
                        color: AppColors.warning,
                      ),
                      _Sep(),
                      _StatCol(
                        label: 'موافق',
                        value: '${stats.approved}',
                        color: AppColors.success,
                      ),
                      _Sep(),
                      _StatCol(
                        label: 'مرفوضة',
                        value: '${stats.rejected}',
                        color: AppColors.error,
                      ),
                    ],
                  ),
                  if (stats.total > 0) ...[
                    const SizedBox(height: 12),
                    Divider(color: AppColors.divider, height: 1),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _ProgressBar(
                            label: 'نسبة القبول',
                            percent: stats.approvalRate,
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _ProgressBar(
                            label: 'نسبة الرفض',
                            percent: stats.rejectionRate,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          }),

          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: AppSearchBar(
              hint: 'بحث باسم المستخدم...',
              onChanged: controller.setSearch,
            ),
          ),

          // Status filter
          SizedBox(
            height: 40,
            child: Obx(
                  () => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _FChip(
                    label: 'الكل',
                    selected: controller.selectedStatus.value == null,
                    onTap: () => controller.setStatus(null),
                  ),
                  const SizedBox(width: 8),
                  _FChip(
                    label: 'معلقة',
                    color: AppColors.warning,
                    selected: controller.selectedStatus.value ==
                        EmbassyStatus.PENDING,
                    onTap: () => controller.setStatus(EmbassyStatus.PENDING),
                  ),
                  const SizedBox(width: 8),
                  _FChip(
                    label: 'موافق عليها',
                    color: AppColors.success,
                    selected: controller.selectedStatus.value ==
                        EmbassyStatus.APPROVED,
                    onTap: () => controller.setStatus(EmbassyStatus.APPROVED),
                  ),
                  const SizedBox(width: 8),
                  _FChip(
                    label: 'مرفوضة',
                    color: AppColors.error,
                    selected: controller.selectedStatus.value ==
                        EmbassyStatus.REJECTED,
                    onTap: () => controller.setStatus(EmbassyStatus.REJECTED),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // List
          Expanded(
            child: PaginatedListView<EmbassyResultModel>(
              controller: controller,
              emptyIcon: Icons.account_balance_outlined,
              emptyTitle: 'لا توجد نتائج سفارة',
              emptySubtitle: 'ارفع ملف Excel لإضافة النتائج',
              itemBuilder: (result, _) => EmbassyCard(
                result: result,
                onTap: () => _showUpdateSheet(context, result, controller),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────
  // ✨ زر رفع Excel
  // ─────────────────────────────────────────────────────
  Widget _buildUploadSection(
      BuildContext context,
      EmbassyController controller,
      ) {
    return Obx(() {
      final isUploading = controller.isUploading.value;
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary,
              AppColors.primary.withOpacity(0.85),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: isUploading ? null : () => _handleUpload(controller),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: isUploading
                        ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                        : const Icon(
                      Icons.upload_file_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isUploading
                              ? 'جاري معالجة الملف...'
                              : 'رفع ملف Excel من السفارة',
                          style: AppTextStyles.h3.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isUploading
                              ? 'يرجى الانتظار'
                              : 'الأسماء + الحالات تُحدّث تلقائياً',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white.withOpacity(0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isUploading)
                    const Icon(Icons.chevron_left_rounded, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Future<void> _handleUpload(EmbassyController controller) async {
    final file = await controller.pickExcelFile();
    if (file == null) return;

    // أكّد قبل الرفع
    final confirmed = await Helpers.confirmDialog(
      title: 'رفع ملف السفارة',
      message:
      'سيتم معالجة الملف وتحديث نتائج السفارة تلقائياً. هل أنت متأكد؟',
      confirmText: 'رفع',
    );
    if (!confirmed) return;

    final report = await controller.uploadExcelFile(file);
    if (report != null) {
      await Get.dialog(
        UploadReportDialog(report: report),
        barrierDismissible: false,
      );
    }
  }

  void _showUpdateSheet(
      BuildContext context,
      EmbassyResultModel result,
      EmbassyController controller,
      ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => EmbassyUpdateSheet(
        result: result,
        onSave: (status, notes, rejectionReason) async {
          await controller.updateResult(
            result.resultId,
            status,
            notes: notes,
            rejectionReason: rejectionReason,
          );
          await controller.loadStats();
        },
      ),
    );
  }
}

// ─── Helper widgets ───
class _StatCol extends StatelessWidget {
  final String label;
  final String value;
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
          Text(value,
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

class _ProgressBar extends StatelessWidget {
  final String label;
  final int percent;
  final Color color;

  const _ProgressBar({
    required this.label,
    required this.percent,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: AppTextStyles.caption),
            const Spacer(),
            Text(
              '$percent%',
              style: AppTextStyles.labelSmall
                  .copyWith(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percent / 100,
            minHeight: 6,
            backgroundColor: AppColors.background,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

class _FChip extends StatelessWidget {
  final String label;
  final Color? color;
  final bool selected;
  final VoidCallback onTap;

  const _FChip({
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