import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/embassy_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';

class UploadReportDialog extends StatelessWidget {
  final UploadReportModel report;
  const UploadReportDialog({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: report.isSuccess
                    ? AppColors.success.withOpacity(0.1)
                    : AppColors.warning.withOpacity(0.1),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    report.isSuccess
                        ? Icons.task_alt_rounded
                        : Icons.warning_amber_rounded,
                    color: report.isSuccess
                        ? AppColors.success
                        : AppColors.warning,
                    size: 28,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'تقرير معالجة الملف',
                          style: AppTextStyles.h3,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          report.isSuccess
                              ? 'تمت المعالجة بنجاح'
                              : 'تمت المعالجة مع تنبيهات',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary stats
                    Row(
                      children: [
                        _StatBox(
                          icon: Icons.check_circle_outline,
                          value: report.matched,
                          label: 'مطابق',
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        _StatBox(
                          icon: Icons.thumb_up_outlined,
                          value: report.approved,
                          label: 'مقبول',
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 8),
                        _StatBox(
                          icon: Icons.thumb_down_outlined,
                          value: report.rejected,
                          label: 'مرفوض',
                          color: AppColors.error,
                        ),
                      ],
                    ),

                    // Issues sections
                    if (report.notMatched.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _Section(
                        icon: Icons.person_off_outlined,
                        title: 'لم يُطابق (${report.notMatched.length})',
                        subtitle: 'هذه الأسماء لم تُطابق أي حجز مؤكد',
                        color: AppColors.warning,
                        items: report.notMatched,
                      ),
                    ],
                    if (report.alreadyProcessed.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _Section(
                        icon: Icons.history_rounded,
                        title:
                        'معالج مسبقاً (${report.alreadyProcessed.length})',
                        subtitle:
                        'هذه الحجوزات نزلت نتيجتها من السفارة مسبقاً',
                        color: AppColors.info,
                        items: report.alreadyProcessed,
                      ),
                    ],
                    if (report.errors.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _ErrorSection(errors: report.errors),
                    ],

                    if (!report.hasIssues && report.matched > 0) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle,
                                color: AppColors.success, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'تمت معالجة جميع السجلات بدون أي مشاكل 🎉',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Footer
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  child: const Text('حسناً'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final int value;
  final String label;
  final Color color;

  const _StatBox({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              '$value',
              style: AppTextStyles.h2.copyWith(color: color, fontSize: 22),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final List<String> items;

  const _Section({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.labelLarge.copyWith(color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(subtitle, style: AppTextStyles.caption),
          const SizedBox(height: 8),
          ...items.map((name) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Text('• ', style: TextStyle(color: color)),
                Expanded(
                  child: Text(
                    name,
                    style: AppTextStyles.bodySmall,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

class _ErrorSection extends StatelessWidget {
  final List<ProcessError> errors;
  const _ErrorSection({required this.errors});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.error.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.error.withOpacity(0.2)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline,
                  color: AppColors.error, size: 18),
              const SizedBox(width: 6),
              Text(
                'أخطاء (${errors.length})',
                style: AppTextStyles.labelLarge
                    .copyWith(color: AppColors.error),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...errors.map((e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'صف ${e.row}',
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(e.reason, style: AppTextStyles.bodySmall),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}