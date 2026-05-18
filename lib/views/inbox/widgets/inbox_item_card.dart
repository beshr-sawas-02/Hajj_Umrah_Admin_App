import 'package:flutter/material.dart';

import '../../../data/models/inbox_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';
import '../../../utils/helpers.dart';

class InboxItemCard extends StatelessWidget {
  final InboxItem item;
  final VoidCallback onTap;

  const InboxItemCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (color, icon, typeLabel) = _getTypeInfo(item.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: item.priority == InboxPriority.urgent
              ? AppColors.error.withOpacity(0.3)
              : AppColors.border,
          width: item.priority == InboxPriority.urgent ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: color, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  typeLabel,
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: color,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              if (item.createdAt != null)
                                Text(
                                  Helpers.formatRelativeTime(item.createdAt),
                                  style: AppTextStyles.caption,
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.title,
                            style: AppTextStyles.h3.copyWith(fontSize: 15),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (item.subtitle.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                item.subtitle,
                                style: AppTextStyles.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_left_rounded,
                      color: AppColors.textTertiary,
                    ),
                  ],
                ),

                // Booking context
                if (item.bookingId != null ||
                    item.userFullName != null ||
                    item.packageTitle != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (item.bookingId != null)
                          _ContextRow(
                            icon: Icons.confirmation_number_outlined,
                            text: 'حجز رقم #${item.bookingId}',
                            isPrimary: true,
                          ),
                        if (item.userFullName != null) ...[
                          if (item.bookingId != null)
                            const SizedBox(height: 4),
                          _ContextRow(
                            icon: Icons.person_outline,
                            text: item.userFullName!,
                          ),
                        ],
                        if (item.packageTitle != null) ...[
                          const SizedBox(height: 4),
                          _ContextRow(
                            icon: Icons.card_travel_rounded,
                            text: item.packageTitle!,
                          ),
                        ],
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

  (Color, IconData, String) _getTypeInfo(InboxItemType type) {
    switch (type) {
      case InboxItemType.passport:
        return (AppColors.primary, Icons.badge_rounded, 'جواز');
      case InboxItemType.document:
        return (AppColors.secondary, Icons.description_rounded, 'وثيقة');
      case InboxItemType.embassy:
        return (AppColors.info, Icons.account_balance_rounded, 'سفارة');
    }
  }
}

class _ContextRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isPrimary;

  const _ContextRow({
    required this.icon,
    required this.text,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 13,
          color: isPrimary ? AppColors.primary : AppColors.textSecondary,
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: isPrimary ? AppColors.primary : AppColors.textPrimary,
              fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}