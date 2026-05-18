import 'package:flutter/material.dart';

import '../../../data/models/booking_model.dart';
import '../../../data/models/payment_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';
import '../../../utils/enums.dart';
import '../../../utils/helpers.dart';

class BookingWorkflowCard extends StatelessWidget {
  final BookingWorkflow workflow;

  const BookingWorkflowCard({super.key, required this.workflow});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                Icon(Icons.timeline_rounded,
                    size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Text('سير العمل', style: AppTextStyles.h3),
              ],
            ),
          ),
          Divider(color: AppColors.divider, height: 1),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                // ✨ خطوة الدفع (أول خطوة)
                if (workflow.payment != null) ...[
                  _PaymentStep(payment: workflow.payment!),
                  const SizedBox(height: 12),
                ],
                _WorkflowStep(
                  icon: Icons.badge_rounded,
                  title: 'الجوازات',
                  total: workflow.passports.total,
                  completed: workflow.passports.verified,
                  rejected: workflow.passports.rejected,
                  pending: workflow.passports.pending,
                  notUploaded: workflow.passports.total -
                      workflow.passports.uploaded,
                ),
                const SizedBox(height: 12),
                _WorkflowStep(
                  icon: Icons.description_rounded,
                  title: 'الوثائق العائلية',
                  total: workflow.documents.total,
                  completed: workflow.documents.approved,
                  rejected: workflow.documents.rejected,
                  pending: workflow.documents.pending,
                ),
                const SizedBox(height: 12),
                _EmbassyStep(embassy: workflow.embassy),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// ✨ جديد: خطوة الدفع
// ─────────────────────────────────────────────────────
class _PaymentStep extends StatelessWidget {
  final PaymentSummary payment;

  const _PaymentStep({required this.payment});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData statusIcon;
    String statusLabel;
    String description;

    if (payment.isFullyPaid) {
      color = AppColors.success;
      statusIcon = Icons.check_circle;
      statusLabel = 'مدفوع بالكامل';
      description = 'تم دفع جميع المستحقات';
    } else if (payment.depositPaid && !payment.finalPaid) {
      color = AppColors.warning;
      statusIcon = Icons.hourglass_bottom;
      statusLabel = 'العربون فقط';
      description = 'متبقي: ${Helpers.formatPrice(payment.remaining)}';
    } else {
      color = AppColors.error;
      statusIcon = Icons.error_outline;
      statusLabel = 'غير مدفوع';
      description = 'العربون غير مدفوع';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.payments_outlined,
                    size: 16, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'الدفع',
                  style: AppTextStyles.h3.copyWith(fontSize: 15),
                ),
              ),
              Icon(statusIcon, size: 18, color: color),
            ],
          ),
          const SizedBox(height: 10),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: payment.progress,
              minHeight: 6,
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${payment.progressPercent}% • $statusLabel',
                  style: AppTextStyles.caption.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                description,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// خطوة workflow (للجوازات والوثائق)
// ─────────────────────────────────────────────────────
class _WorkflowStep extends StatelessWidget {
  final IconData icon;
  final String title;
  final int total;
  final int completed;
  final int rejected;
  final int pending;
  final int? notUploaded;

  const _WorkflowStep({
    required this.icon,
    required this.title,
    required this.total,
    required this.completed,
    required this.rejected,
    required this.pending,
    this.notUploaded,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : completed / total;
    final isComplete = total > 0 && completed == total;
    final hasRejected = rejected > 0;

    Color color;
    IconData statusIcon;
    if (isComplete) {
      color = AppColors.success;
      statusIcon = Icons.check_circle;
    } else if (hasRejected) {
      color = AppColors.error;
      statusIcon = Icons.error;
    } else if (total == 0) {
      color = AppColors.textTertiary;
      statusIcon = Icons.circle_outlined;
    } else {
      color = AppColors.warning;
      statusIcon = Icons.access_time;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title,
                    style: AppTextStyles.h3.copyWith(fontSize: 15)),
              ),
              Icon(statusIcon, size: 18, color: color),
            ],
          ),
          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _StatPill(
                label: 'مقبول',
                value: completed,
                color: AppColors.success,
              ),
              if (pending > 0)
                _StatPill(
                  label: 'بالانتظار',
                  value: pending,
                  color: AppColors.warning,
                ),
              if (rejected > 0)
                _StatPill(
                  label: 'مرفوض',
                  value: rejected,
                  color: AppColors.error,
                ),
              if (notUploaded != null && notUploaded! > 0)
                _StatPill(
                  label: 'غير مرفوع',
                  value: notUploaded!,
                  color: AppColors.textTertiary,
                ),
              _StatPill(
                label: 'الإجمالي',
                value: total,
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// خطوة السفارة
// ─────────────────────────────────────────────────────
class _EmbassyStep extends StatelessWidget {
  final WorkflowEmbassy? embassy;

  const _EmbassyStep({required this.embassy});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData statusIcon;
    String statusLabel;
    String description;

    if (embassy == null) {
      color = AppColors.textTertiary;
      statusIcon = Icons.circle_outlined;
      statusLabel = 'لم تصل بعد';
      description = 'بانتظار رفع ملف السفارة';
    } else {
      switch (embassy!.status) {
        case EmbassyStatus.APPROVED:
          color = AppColors.success;
          statusIcon = Icons.check_circle;
          statusLabel = 'موافق عليها';
          description = 'تمت الموافقة من السفارة';
          break;
        case EmbassyStatus.REJECTED:
          color = AppColors.error;
          statusIcon = Icons.cancel;
          statusLabel = 'مرفوضة';
          description = embassy!.rejectionReason ?? 'تم الرفض من السفارة';
          break;
        case EmbassyStatus.PENDING:
          color = AppColors.warning;
          statusIcon = Icons.access_time;
          statusLabel = 'بانتظار النتيجة';
          description = 'في انتظار تحديث السفارة';
          break;
      }
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.account_balance_rounded,
                    size: 16, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'السفارة',
                  style: AppTextStyles.h3.copyWith(fontSize: 15),
                ),
              ),
              Icon(statusIcon, size: 18, color: color),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(statusIcon, size: 14, color: color),
                const SizedBox(width: 6),
                Text(
                  statusLabel,
                  style: AppTextStyles.labelMedium.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: AppTextStyles.bodySmall.copyWith(
              color: embassy?.isRejected == true
                  ? AppColors.error
                  : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$value',
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}