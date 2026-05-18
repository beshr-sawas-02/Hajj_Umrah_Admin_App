import 'package:flutter/material.dart';

import '../../../data/models/passport_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';

class PassportStatsStrip extends StatelessWidget {
  final PassportStats stats;
  const PassportStatsStrip({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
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
          _StatItem(
            label: 'الكل',
            value: stats.total,
            color: AppColors.textPrimary,
          ),
          _Divider(),
          _StatItem(
            label: 'موثّقة',
            value: stats.verified,
            color: AppColors.success,
          ),
          _Divider(),
          _StatItem(
            label: 'معلقة',
            value: stats.pending,
            color: AppColors.warning,
          ),
          _Divider(),
          _StatItem(
            label: 'مرفوضة',
            value: stats.rejected,
            color: AppColors.error,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: AppTextStyles.h2.copyWith(color: color, fontSize: 20),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 28, color: AppColors.divider);
  }
}