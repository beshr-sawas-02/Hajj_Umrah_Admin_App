import 'package:flutter/material.dart';

import '../../../data/models/family_proof_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';
import '../../../utils/enums.dart';
import '../../../utils/helpers.dart';
import '../../../widgets/common/status_chip.dart';

class FamilyProofCard extends StatelessWidget {
  final FamilyProofModel document;
  final VoidCallback? onTap;

  const FamilyProofCard({super.key, required this.document, this.onTap});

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
                // Header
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
                        document.isPdf
                            ? Icons.picture_as_pdf_rounded
                            : Icons.image_outlined,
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
                            document.documentType,
                            style: AppTextStyles.h3,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '#${document.documentId}  •  حجز رقم ${document.bookingId}',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    _buildStatusChip(),
                  ],
                ),

                const SizedBox(height: 12),
                Divider(color: AppColors.divider, height: 1),
                const SizedBox(height: 10),

                // Names extracted
                if (document.fatherName != null) ...[
                  _InfoLine(
                    icon: Icons.person_outline,
                    label: 'الأب',
                    value: document.fatherName!,
                  ),
                  const SizedBox(height: 4),
                ],
                if (document.motherName != null) ...[
                  _InfoLine(
                    icon: Icons.person_outline,
                    label: 'الأم',
                    value: document.motherName!,
                  ),
                  const SizedBox(height: 4),
                ],

                // Uploader
                if (document.uploader != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.upload_rounded,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'بواسطة: ${document.uploader!.fullName}',
                          style: AppTextStyles.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        Helpers.formatRelativeTime(document.createdAt),
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ],

                // Rejection reason if rejected
                if (document.verificationStatus == VerificationStatus.REJECTED &&
                    document.rejectionReason != null) ...[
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
                            document.rejectionReason!,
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

  Widget _buildStatusChip() {
    Color color;
    IconData icon;
    switch (document.verificationStatus) {
      case VerificationStatus.PENDING:
        color = AppColors.warning;
        icon = Icons.access_time;
        break;
      case VerificationStatus.APPROVED:
        color = AppColors.success;
        icon = Icons.verified;
        break;
      case VerificationStatus.REJECTED:
        color = AppColors.error;
        icon = Icons.cancel;
        break;
    }
    return StatusChip(
      label: document.verificationStatus.arabicName,
      color: color,
      icon: icon,
      small: true,
    );
  }

  Color _getColor() {
    switch (document.verificationStatus) {
      case VerificationStatus.PENDING:
        return AppColors.warning;
      case VerificationStatus.APPROVED:
        return AppColors.success;
      case VerificationStatus.REJECTED:
        return AppColors.error;
    }
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          '$label: ',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}