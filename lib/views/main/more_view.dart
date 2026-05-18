import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/helpers.dart';
import '../admins/admins_view.dart';
import '../family_proof/family_proof_view.dart';
import '../hotels/hotels_view.dart';
import '../packages/packages_view.dart';
import '../passports/passports_view.dart';
import '../users/users_view.dart';

class MoreView extends StatelessWidget {
  const MoreView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('المزيد'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile card
          Obx(() {
            final admin = auth.currentAdmin.value;
            if (admin == null) return const SizedBox.shrink();

            final isSuper = admin.role.name == 'SUPER_ADMIN';

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: Icon(
                      isSuper
                          ? Icons.shield_rounded
                          : Icons.admin_panel_settings_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          admin.fullName,
                          style: AppTextStyles.h2.copyWith(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          admin.email,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white.withOpacity(0.85),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isSuper ? 'مدير عام' : 'مدير',
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 24),

          // ────────── إدارة المحتوى ──────────
          _SectionTitle(title: 'إدارة المحتوى'),
          _MenuTile(
            icon: Icons.card_travel_rounded,
            title: 'الباقات',
            subtitle: 'إضافة وتعديل باقات الحج والعمرة',
            color: AppColors.primary,
            onTap: () => Get.to(() => const PackagesView()),
          ),
          _MenuTile(
            icon: Icons.hotel_rounded,
            title: 'الفنادق',
            subtitle: 'إدارة الفنادق ومواقعها',
            color: AppColors.secondary,
            onTap: () => Get.to(() => const HotelsView()),
          ),

          const SizedBox(height: 16),

          // ────────── البحث المتقدم ──────────
          _SectionTitle(title: 'البحث المتقدم'),
          _MenuTile(
            icon: Icons.badge_rounded,
            title: 'الجوازات',
            subtitle: 'البحث وعرض كل الجوازات والإحصائيات',
            color: AppColors.info,
            onTap: () => Get.to(() => const PassportsView()),
          ),
          _MenuTile(
            icon: Icons.description_rounded,
            title: 'الوثائق العائلية',
            subtitle: 'البحث وعرض كل الوثائق',
            color: AppColors.warning,
            onTap: () => Get.to(() => const FamilyProofView()),
          ),

          const SizedBox(height: 16),

          // ────────── المستخدمون والأدمنز ──────────
          _SectionTitle(title: 'المستخدمون'),
          _MenuTile(
            icon: Icons.people_rounded,
            title: 'المستخدمون',
            subtitle: 'إدارة المستخدمين وحساباتهم',
            color: AppColors.info,
            onTap: () => Get.to(() => const UsersView()),
          ),
          Obx(() {
            final admin = auth.currentAdmin.value;
            if (admin?.role.name != 'SUPER_ADMIN') return const SizedBox.shrink();
            return _MenuTile(
              icon: Icons.admin_panel_settings_rounded,
              title: 'الأدمنز',
              subtitle: 'إدارة حسابات الأدمنز',
              color: AppColors.warning,
              onTap: () => Get.to(() => const AdminsView()),
            );
          }),

          const SizedBox(height: 24),

          // ────────── تسجيل الخروج ──────────
          Container(
            decoration: BoxDecoration(
              color: AppColors.errorBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.error.withOpacity(0.2)),
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _handleLogout(auth),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.logout_rounded,
                          color: AppColors.error,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'تسجيل الخروج',
                        style: AppTextStyles.h3.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // App version
          Center(
            child: Text(
              'الإصدار 1.0.0',
              style: AppTextStyles.caption,
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Future<void> _handleLogout(AuthController auth) async {
    final confirmed = await Helpers.confirmDialog(
      title: 'تسجيل الخروج',
      message: 'هل أنت متأكد من تسجيل الخروج؟',
      confirmText: 'خروج',
      isDestructive: true,
    );
    if (!confirmed) return;
    await auth.logout();
  }
}

// ─────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Text(
        title,
        style: AppTextStyles.labelLarge.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.h3.copyWith(fontSize: 15)),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppTextStyles.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
          ),
        ),
      ),
    );
  }
}