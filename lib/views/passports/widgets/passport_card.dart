import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../data/models/passport_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';
import '../../../widgets/common/status_chip.dart';

class PassportCard extends StatelessWidget {
  final PassportModel passport;
  final VoidCallback? onTap;

  const PassportCard({super.key, required this.passport, this.onTap});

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
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _buildThumbnail(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        passport.displayName,
                        style: AppTextStyles.h3,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.tag,
                              size: 13, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            passport.passportNumber,
                            style: AppTextStyles.bodySmall.copyWith(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      if (passport.nationality != null) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.flag_outlined,
                                size: 13, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              passport.nationality!,
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 8),
                      _buildStatusChip(),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_left_rounded,
                  color: AppColors.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    final image = passport.frontImage;
    if (image == null || image.isEmpty) {
      return Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.badge_outlined,
          color: AppColors.textTertiary,
          size: 28,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: CachedNetworkImage(
        imageUrl: image.imageUrl,
        width: 60,
        height: 60,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          color: AppColors.background,
          child: const Center(
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
        errorWidget: (_, __, ___) => Container(
          color: AppColors.background,
          child: const Icon(Icons.broken_image,
              color: AppColors.textTertiary, size: 24),
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    if (passport.isApproved) {
      return StatusChip(
        label: 'موثّق',
        color: AppColors.success,
        icon: Icons.verified,
        small: true,
      );
    }
    if (passport.isRejected) {
      return StatusChip(
        label: 'مرفوض',
        color: AppColors.error,
        icon: Icons.cancel,
        small: true,
      );
    }
    return StatusChip(
      label: 'بانتظار المراجعة',
      color: AppColors.warning,
      icon: Icons.access_time,
      small: true,
    );
  }
}