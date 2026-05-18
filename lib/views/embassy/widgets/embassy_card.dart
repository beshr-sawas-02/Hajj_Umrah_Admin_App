import 'package:flutter/material.dart';

import '../../../data/models/embassy_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';
import '../../../utils/enums.dart';
import '../../../utils/helpers.dart';
import '../../../widgets/common/status_chip.dart';

class EmbassyCard extends StatelessWidget {
  final EmbassyResultModel result;
  final VoidCallback? onTap;

  const EmbassyCard({super.key, required this.result, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: اسم المستخدم + حالة
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _getColor().withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.account_balance_rounded,
                        color: _getColor(),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            result.booking?.userFullName ??
                                result.matchedName ??
                                'غير محدد',
                            style: AppTextStyles.h3,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.confirmation_number_outlined,
                                size: 12,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'حجز #${result.bookingId}',
                                style: AppTextStyles.bodySmall.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    StatusChip(
                      label: result.embassyStatus.arabicName,
                      color: _getColor(),
                      icon: _getIcon(),
                      small: true,
                    ),
                  ],
                ),

                // Booking context
                if (result.booking != null) ...[
                  const SizedBox(height: 10),
                  Divider(color: AppColors.divider, height: 1),
                  const SizedBox(height: 8),
                  if (result.booking!.packageTitle != null)
                    Row(
                      children: [
                        Icon(Icons.card_travel_rounded,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            result.booking!.packageTitle!,
                            style: AppTextStyles.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          Helpers.formatRelativeTime(result.uploadedAt),
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  if (result.booking!.participants.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.group_outlined,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          '${result.booking!.participants.length} مشارك',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ],

                // Matched name (إذا اختلف عن اسم المستخدم)
                if (result.matchedName != null &&
                    result.matchedName != result.booking?.userFullName) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.info.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.fact_check_outlined,
                            size: 12, color: AppColors.info),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'اسم Excel: ${result.matchedName}',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.info,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Rejection reason
                if (result.embassyStatus == EmbassyStatus.REJECTED &&
                    result.rejectionReason != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.errorBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 14, color: AppColors.error),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            result.rejectionReason!,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.error,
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
      ),
    );
  }

  Color _getColor() {
    switch (result.embassyStatus) {
      case EmbassyStatus.PENDING:
        return AppColors.warning;
      case EmbassyStatus.APPROVED:
        return AppColors.success;
      case EmbassyStatus.REJECTED:
        return AppColors.error;
    }
  }

  IconData _getIcon() {
    switch (result.embassyStatus) {
      case EmbassyStatus.PENDING:
        return Icons.access_time;
      case EmbassyStatus.APPROVED:
        return Icons.verified;
      case EmbassyStatus.REJECTED:
        return Icons.cancel;
    }
  }
}