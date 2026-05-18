import 'package:flutter/material.dart';

import '../../../data/models/user_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_text_styles.dart';
import '../../../utils/helpers.dart';

class UserCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback? onToggleActive;

  const UserCard({super.key, required this.user, this.onToggleActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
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
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: user.isActive
                          ? AppColors.primary
                          : AppColors.textTertiary,
                      child: Text(
                        user.fullName.isNotEmpty
                            ? user.fullName.substring(0, 1)
                            : '؟',
                        style: AppTextStyles.h2.copyWith(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    if (!user.isActive)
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
                              user.fullName,
                              style: AppTextStyles.h3,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (user.emailVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.verified,
                                size: 16, color: AppColors.success),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user.email,
                        style: AppTextStyles.bodySmall,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.start,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (user.phoneNumber != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          user.phoneNumber!,
                          style: AppTextStyles.bodySmall,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.start,
                        ),
                      ],
                    ],
                  ),
                ),

                // Status indicator
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: user.isActive
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    user.isActive ? 'نشط' : 'معطّل',
                    style: AppTextStyles.caption.copyWith(
                      color: user.isActive
                          ? AppColors.success
                          : AppColors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            Divider(color: AppColors.divider, height: 1),
            const SizedBox(height: 10),

            Row(
              children: [
                Icon(Icons.book_online_outlined,
                    size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  '${user.bookingsCount} حجز',
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.calendar_today_outlined,
                    size: 13, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  Helpers.formatRelativeTime(user.createdAt),
                  style: AppTextStyles.caption,
                ),
                const Spacer(),

                // Toggle button
                Switch.adaptive(
                  value: user.isActive,
                  activeColor: AppColors.success,
                  onChanged: (_) async {
                    final action = user.isActive ? 'تعطيل' : 'تفعيل';
                    final confirmed = await Helpers.confirmDialog(
                      title: '$action المستخدم',
                      message:
                      'هل أنت متأكد من $action حساب ${user.fullName}؟',
                      confirmText: action,
                      isDestructive: user.isActive,
                    );
                    if (confirmed && onToggleActive != null) {
                      onToggleActive!();
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}