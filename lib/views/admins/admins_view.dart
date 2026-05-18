import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/admins_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../data/models/admin_model.dart';
import '../../utils/app_colors.dart';
import '../../widgets/common/app_search_bar.dart';
import '../../widgets/common/paginated_list_view.dart';
import 'admin_form_view.dart';
import 'widgets/admin_card.dart';

class AdminsView extends StatelessWidget {
  const AdminsView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(AdminsController());
    final controller = Get.find<AdminsController>();
    final auth = Get.find<AuthController>();
    final currentAdminId = auth.currentAdmin.value?.adminId;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الأدمنز'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: controller.refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: AppSearchBar(
              hint: 'بحث بالاسم أو البريد...',
              onChanged: controller.setSearch,
            ),
          ),

          // Info banner (Super Admin only)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.info.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline,
                    size: 18, color: AppColors.info),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'يمكن للـ Super Admin فقط إضافة/حذف/تعطيل الأدمنز',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.info,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: PaginatedListView<AdminModel>(
              controller: controller,
              emptyIcon: Icons.admin_panel_settings_outlined,
              emptyTitle: 'لا يوجد أدمنز',
              itemBuilder: (admin, _) => AdminCard(
                admin: admin,
                isSelf: admin.adminId.toString() == currentAdminId,
                onToggleActive: () => controller.toggleActive(admin.adminId),
                onDelete: () => controller.deleteAdmin(admin.adminId),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Get.to<bool>(() => const AdminFormView());
          if (result == true) controller.refresh();
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'إضافة أدمن',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}