import 'package:flutter/material.dart';

import '../../../data/models/package_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';
import '../../../utils/enums.dart';
import '../../../utils/helpers.dart';

class PackageCard extends StatelessWidget {
  final PackageModel package;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const PackageCard({
    super.key,
    required this.package,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isHajj = package.packageType == PackageType.HAJJ;
    final color = isHajj ? AppColors.primary : AppColors.secondary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onEdit,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header banner
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isHajj
                          ? Icons.mosque_rounded
                          : Icons.card_travel_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        package.packageTitle,
                        style: AppTextStyles.h3.copyWith(color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        package.packageType.arabicName,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (package.description != null &&
                        package.description!.isNotEmpty) ...[
                      Text(
                        package.description!,
                        style: AppTextStyles.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                    ],

                    // ✨ Supervisor pill
                    if (package.hasSupervisor) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.info.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.info.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.person_pin_rounded,
                              size: 14,
                              color: AppColors.info,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'المشرف: ${package.supervisorName}',
                                style: AppTextStyles.labelSmall.copyWith(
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
                      const SizedBox(height: 10),
                    ],

                    // Stats row
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _StatBadge(
                          icon: Icons.schedule,
                          label: '${package.durationDays} يوم',
                        ),
                        _StatBadge(
                          icon: Icons.group,
                          label: '${package.maxParticipants} مشارك',
                        ),
                        _StatBadge(
                          icon: Icons.hotel_outlined,
                          label: '${package.hotels.length} فندق',
                        ),
                        _StatBadge(
                          icon: Icons.book_online_outlined,
                          label: '${package.bookingsCount} حجز',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(color: AppColors.divider, height: 1),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        const Icon(Icons.payments_outlined,
                            size: 18, color: AppColors.success),
                        const SizedBox(width: 4),
                        Text(
                          Helpers.formatPrice(package.pricePerPerson),
                          style: AppTextStyles.h3
                              .copyWith(color: AppColors.success),
                        ),
                        Text(' / فرد', style: AppTextStyles.bodySmall),
                        const Spacer(),
                        if (onDelete != null)
                          IconButton(
                            onPressed: onDelete,
                            icon: const Icon(Icons.delete_outline,
                                size: 20, color: AppColors.error),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                                minWidth: 32, minHeight: 32),
                          ),
                        const Icon(Icons.edit_outlined,
                            size: 18, color: AppColors.primary),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}