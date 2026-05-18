import 'package:flutter/material.dart';

import '../../../data/models/payment_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';
import '../../../utils/helpers.dart';

class PaymentStatusCard extends StatelessWidget {
  final PaymentSummary summary;
  final List<PaymentModel> payments;

  const PaymentStatusCard({
    super.key,
    required this.summary,
    this.payments = const [],
  });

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
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.payments_outlined,
                      size: 18, color: AppColors.success),
                ),
                const SizedBox(width: 8),
                Text('حالة الدفع', style: AppTextStyles.h3),
                const Spacer(),
                _buildStatusBadge(),
              ],
            ),
          ),
          Divider(color: AppColors.divider, height: 1),

          // Progress + Amounts
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProgressSection(),
                const SizedBox(height: 14),
                _buildAmountsRow(),
                const SizedBox(height: 14),
                _buildPaymentStepsRow(),
              ],
            ),
          ),

          // Payments History
          if (payments.isNotEmpty) ...[
            Divider(color: AppColors.divider, height: 1),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.history_rounded,
                          size: 16, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Text(
                        'تاريخ الدفعات (${payments.length})',
                        style: AppTextStyles.labelLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ...payments.map((p) => _PaymentHistoryTile(payment: p)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color color;
    String label;
    IconData icon;

    if (summary.isFullyPaid) {
      color = AppColors.success;
      label = 'مدفوع بالكامل';
      icon = Icons.verified;
    } else if (summary.depositPaid) {
      color = AppColors.warning;
      label = 'العربون فقط';
      icon = Icons.hourglass_bottom;
    } else {
      color = AppColors.error;
      label = 'غير مدفوع';
      icon = Icons.error_outline;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'التقدّم',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            Text(
              '${summary.progressPercent}%',
              style: AppTextStyles.h3.copyWith(
                color: summary.isFullyPaid
                    ? AppColors.success
                    : AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: summary.progress,
            minHeight: 10,
            backgroundColor: AppColors.divider,
            valueColor: AlwaysStoppedAnimation(
              summary.isFullyPaid ? AppColors.success : AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmountsRow() {
    return Row(
      children: [
        Expanded(
          child: _AmountBox(
            label: 'الإجمالي',
            amount: summary.totalPrice,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _AmountBox(
            label: 'تم دفعه',
            amount: summary.totalPaid,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _AmountBox(
            label: 'المتبقي',
            amount: summary.remaining,
            color: summary.remaining > 0
                ? AppColors.warning
                : AppColors.success,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentStepsRow() {
    return Row(
      children: [
        Expanded(
          child: _PaymentStep(
            label: 'العربون (20%)',
            amount: summary.depositAmount,
            isPaid: summary.depositPaid,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _PaymentStep(
            label: 'الدفعة النهائية (80%)',
            amount: summary.finalAmount,
            isPaid: summary.finalPaid,
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────
// Helper widgets
// ─────────────────────────────────────────────────────
class _AmountBox extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;

  const _AmountBox({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            Helpers.formatPrice(amount),
            style: AppTextStyles.labelMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _PaymentStep extends StatelessWidget {
  final String label;
  final double amount;
  final bool isPaid;

  const _PaymentStep({
    required this.label,
    required this.amount,
    required this.isPaid,
  });

  @override
  Widget build(BuildContext context) {
    final color = isPaid ? AppColors.success : AppColors.warning;
    final icon = isPaid ? Icons.check_circle : Icons.hourglass_empty;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  isPaid ? 'مدفوع' : 'مُعلّق',
                  style: AppTextStyles.caption.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            Helpers.formatPrice(amount),
            style: AppTextStyles.labelMedium.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _PaymentHistoryTile extends StatelessWidget {
  final PaymentModel payment;

  const _PaymentHistoryTile({required this.payment});

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    switch (payment.paymentStatus) {
      case PaymentStatus.COMPLETED:
        statusColor = AppColors.success;
        break;
      case PaymentStatus.PENDING:
        statusColor = AppColors.warning;
        break;
      case PaymentStatus.FAILED:
        statusColor = AppColors.error;
        break;
      case PaymentStatus.REFUNDED:
        statusColor = AppColors.info;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: statusColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  payment.isDeposit
                      ? Icons.payments_outlined
                      : Icons.account_balance_wallet_outlined,
                  size: 16,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment.paymentType.arabicName,
                      style: AppTextStyles.labelMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          payment.paymentMethod.displayName,
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.info,
                          ),
                        ),
                        if (payment.cardLast4 != null) ...[
                          const SizedBox(width: 6),
                          Text(
                            '• •••• ${payment.cardLast4}',
                            style: AppTextStyles.caption.copyWith(
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Helpers.formatPrice(payment.amount),
                    style: AppTextStyles.labelLarge.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      payment.paymentStatus.arabicName,
                      style: AppTextStyles.caption.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (payment.cardHolderName != null) ...[
            const SizedBox(height: 6),
            Divider(color: AppColors.divider, height: 1),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.person_outline,
                    size: 12, color: AppColors.textTertiary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    payment.cardHolderName!,
                    style: AppTextStyles.caption,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (payment.paidAt != null)
                  Text(
                    Helpers.formatDateTime(payment.paidAt),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.tag,
                    size: 12, color: AppColors.textTertiary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    payment.transactionRef,
                    style: AppTextStyles.caption.copyWith(
                      fontFamily: 'monospace',
                      color: AppColors.textTertiary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}