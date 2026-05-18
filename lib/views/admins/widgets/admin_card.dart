import 'package:flutter/material.dart';

import '../../../data/models/admin_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';
import '../../../utils/enums.dart';
import '../../../utils/helpers.dart';

class AdminCard extends StatelessWidget {
  final AdminModel admin;
  final bool isSelf;
  final VoidCallback? onToggleActive;
  final VoidCallback? onDelete;

  const AdminCard({
    super.key,
    required this.admin,
    this.isSelf = false,
    this.onToggleActive,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isSuper = admin.role == AdminRole.SUPER_ADMIN;
    final accentColor = isSuper ? AppColors.warning : AppColors.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSelf
              ? AppColors.primary.withOpacity(0.4)
              : AppColors.border,
          width: isSelf ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar
                Stack(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: admin.isActive
                            ? accentColor
                            : AppColors.textTertiary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Icon(
                          isSuper
                              ? Icons.shield_rounded
                              : Icons.admin_panel_settings_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                    if (!admin.isActive)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.block,
                            size: 14,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              admin.fullName,
                              style: AppTextStyles.h3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isSelf) ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'أنت',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        admin.email,
                        style: AppTextStyles.bodySmall,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.start,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  isSuper
                                      ? Icons.shield
                                      : Icons.admin_panel_settings,
                                  size: 12,
                                  color: accentColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  admin.role.arabicName,
                                  style: AppTextStyles.caption.copyWith(
                                    color: accentColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            Divider(color: AppColors.divider, height: 1),
            const SizedBox(height: 8),

            Row(
              children: [
                if (admin.lastLogin != null) ...[
                  Icon(Icons.login_rounded,
                      size: 13, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    'آخر دخول: ${Helpers.formatRelativeTime(admin.lastLogin)}',
                    style: AppTextStyles.caption,
                  ),
                ] else
                  Text(
                    'لم يسجل دخول بعد',
                    style: AppTextStyles.caption,
                  ),
                const Spacer(),

                if (!isSelf) ...[
                  // Delete button
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.error, size: 20),
                    padding: EdgeInsets.zero,
                    constraints:
                    const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),

                  // Toggle active
                  Switch.adaptive(
                    value: admin.isActive,
                    activeColor: AppColors.success,
                    onChanged: (_) async {
                      final action = admin.isActive ? 'تعطيل' : 'تفعيل';
                      final confirmed = await Helpers.confirmDialog(
                        title: '$action الأدمن',
                        message:
                        'هل أنت متأكد من $action حساب ${admin.fullName}؟',
                        confirmText: action,
                        isDestructive: admin.isActive,
                      );
                      if (confirmed && onToggleActive != null) {
                        onToggleActive!();
                      }
                    },
                  ),
                ] else
                  Text(
                    'لا يمكن تعديل حسابك',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textTertiary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}