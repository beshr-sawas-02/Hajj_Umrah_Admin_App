import 'package:flutter/material.dart';

import '../../../data/models/booking_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';
import '../../../utils/enums.dart';
import '../../../utils/helpers.dart';
import '../../../widgets/common/status_chip.dart';

class BookingCard extends StatelessWidget {
  final BookingModel booking;
  final VoidCallback? onTap;

  const BookingCard({super.key, required this.booking, this.onTap});

  @override
  Widget build(BuildContext context) {
    final statusColor = Helpers.getBookingStatusColor(booking.bookingStatus);
    final statusIcon = Helpers.getBookingStatusIcon(booking.bookingStatus);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: ID + Payment Badge + Status
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '#${booking.bookingId}',
                        style: AppTextStyles.labelSmall.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    // ✨ Payment badge
                    if (booking.workflow?.payment != null) ...[
                      const SizedBox(width: 6),
                      _PaymentBadge(payment: booking.workflow!.payment!),
                    ],
                    const Spacer(),
                    StatusChip(
                      label: booking.bookingStatus.arabicName,
                      color: statusColor,
                      icon: statusIcon,
                      small: true,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // User info
                if (booking.user != null) ...[
                  Row(
                    children: [
                      Icon(Icons.person_outline_rounded,
                          size: 18, color: AppColors.textSecondary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          booking.user!.fullName,
                          style: AppTextStyles.h3,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],

                // Package info
                if (booking.package != null) ...[
                  Row(
                    children: [
                      Icon(
                        booking.package!.packageType.name == 'HAJJ'
                            ? Icons.mosque_rounded
                            : Icons.card_travel_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          booking.package!.packageTitle,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          booking.package!.packageType.arabicName,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],

                // Workflow indicator
                if (booking.workflow != null) ...[
                  Divider(color: AppColors.divider, height: 1),
                  const SizedBox(height: 10),
                  _buildWorkflowIndicator(booking),
                  const SizedBox(height: 10),
                ],

                Divider(color: AppColors.divider, height: 1),
                const SizedBox(height: 10),

                // Footer: participants, price, date
                Row(
                  children: [
                    _IconText(
                      icon: Icons.group_rounded,
                      text: '${booking.participants.length} مشارك',
                    ),
                    const SizedBox(width: 16),
                    _IconText(
                      icon: Icons.payments_outlined,
                      text: Helpers.formatPrice(booking.totalPrice),
                      color: AppColors.success,
                    ),
                    const Spacer(),
                    Text(
                      Helpers.formatRelativeTime(booking.createdAt),
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────
  // Workflow indicator
  // ─────────────────────────────────────────────────────
  Widget _buildWorkflowIndicator(BookingModel booking) {
    final wf = booking.workflow!;
    final pendingActions = <_WorkflowAction>[];

    // ✨ الدفع (أولوية)
    if (wf.payment != null) {
      if (!wf.payment!.depositPaid) {
        pendingActions.add(_WorkflowAction(
          icon: Icons.payments_outlined,
          text: 'العربون غير مدفوع',
          color: AppColors.error,
        ));
      } else if (booking.bookingStatus == BookingStatus.CONFIRMED &&
          !wf.payment!.finalPaid) {
        pendingActions.add(_WorkflowAction(
          icon: Icons.account_balance_wallet_outlined,
          text: 'بانتظار الدفعة النهائية',
          color: AppColors.warning,
        ));
      }
    }

    // الجوازات
    if (wf.passports.pending > 0) {
      pendingActions.add(_WorkflowAction(
        icon: Icons.badge_rounded,
        text: '${wf.passports.pending} جواز بانتظار المراجعة',
        color: AppColors.warning,
      ));
    }
    if (wf.passports.rejected > 0) {
      pendingActions.add(_WorkflowAction(
        icon: Icons.error_outline,
        text: '${wf.passports.rejected} جواز مرفوض',
        color: AppColors.error,
      ));
    }
    final notUploaded = wf.passports.total - wf.passports.uploaded;
    if (notUploaded > 0 && booking.bookingStatus == BookingStatus.PENDING) {
      pendingActions.add(_WorkflowAction(
        icon: Icons.cloud_off_outlined,
        text: '$notUploaded جواز غير مرفوع',
        color: AppColors.textTertiary,
      ));
    }

    // الوثائق
    if (wf.documents.pending > 0) {
      pendingActions.add(_WorkflowAction(
        icon: Icons.description_rounded,
        text: '${wf.documents.pending} وثيقة بانتظار',
        color: AppColors.warning,
      ));
    }
    if (wf.documents.rejected > 0) {
      pendingActions.add(_WorkflowAction(
        icon: Icons.error_outline,
        text: '${wf.documents.rejected} وثيقة مرفوضة',
        color: AppColors.error,
      ));
    }

    // السفارة
    if (wf.embassy != null) {
      switch (wf.embassy!.status) {
        case EmbassyStatus.PENDING:
          pendingActions.add(_WorkflowAction(
            icon: Icons.account_balance_rounded,
            text: 'بانتظار نتيجة السفارة',
            color: AppColors.warning,
          ));
          break;
        case EmbassyStatus.APPROVED:
          pendingActions.add(_WorkflowAction(
            icon: Icons.verified,
            text: 'السفارة وافقت',
            color: AppColors.success,
          ));
          break;
        case EmbassyStatus.REJECTED:
          pendingActions.add(_WorkflowAction(
            icon: Icons.cancel,
            text: 'السفارة رفضت',
            color: AppColors.error,
          ));
          break;
      }
    } else if (booking.bookingStatus == BookingStatus.CONFIRMED) {
      pendingActions.add(_WorkflowAction(
        icon: Icons.hourglass_empty,
        text: 'بانتظار رفع ملف السفارة',
        color: AppColors.info,
      ));
    }

    // جاهز للقبول
    if (booking.bookingStatus == BookingStatus.PENDING &&
        wf.canConfirmBooking) {
      pendingActions.add(_WorkflowAction(
        icon: Icons.check_circle_outline,
        text: 'جاهز للقبول',
        color: AppColors.success,
      ));
    }

    // جاهز للإكمال
    if (booking.bookingStatus == BookingStatus.CONFIRMED &&
        wf.canCompleteBooking) {
      pendingActions.add(_WorkflowAction(
        icon: Icons.task_alt_rounded,
        text: 'جاهز للإكمال',
        color: AppColors.success,
      ));
    }

    if (pendingActions.isEmpty) {
      if (booking.bookingStatus == BookingStatus.COMPLETED) {
        return Row(
          children: [
            const Icon(Icons.verified_outlined,
                size: 14, color: AppColors.success),
            const SizedBox(width: 4),
            Text(
              'الرحلة مكتملة',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        );
      }
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: pendingActions
          .map((a) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: a.color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(a.icon, size: 12, color: a.color),
            const SizedBox(width: 4),
            Text(
              a.text,
              style: AppTextStyles.caption.copyWith(
                color: a.color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ))
          .toList(),
    );
  }
}

// ─────────────────────────────────────────────────────
// ✨ Payment Badge
// ─────────────────────────────────────────────────────
class _PaymentBadge extends StatelessWidget {
  final dynamic payment; // PaymentSummary

  const _PaymentBadge({required this.payment});

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;
    String label;

    if (payment.isFullyPaid) {
      color = AppColors.success;
      icon = Icons.verified;
      label = 'مدفوع كامل';
    } else if (payment.depositPaid) {
      color = AppColors.warning;
      icon = Icons.hourglass_bottom;
      label = 'عربون فقط';
    } else {
      color = AppColors.error;
      icon = Icons.error_outline;
      label = 'غير مدفوع';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _IconText extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;

  const _IconText({required this.icon, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color ?? AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: AppTextStyles.bodySmall.copyWith(
            color: color ?? AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _WorkflowAction {
  final IconData icon;
  final String text;
  final Color color;

  _WorkflowAction({
    required this.icon,
    required this.text,
    required this.color,
  });
}