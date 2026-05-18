import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/users_controller.dart';
import '../../data/models/user_model.dart';
import '../../utils/app_colors.dart';
import '../../widgets/common/app_search_bar.dart';
import '../../widgets/common/paginated_list_view.dart';
import 'widgets/user_card.dart';

class UsersView extends StatelessWidget {
  const UsersView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(UsersController());
    final controller = Get.find<UsersController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('المستخدمون'),
        actions: [
          // ✅ نقرأ items.length عشان Obx يلاحظ التغييرات
          Obx(() {
            final count = controller.items.length;
            final total = controller.totalCount;
            if (count == 0) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$total',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: AppSearchBar(
              hint: 'بحث بالاسم، البريد، الهاتف...',
              onChanged: controller.setSearch,
            ),
          ),
          Expanded(
            child: PaginatedListView<UserModel>(
              controller: controller,
              emptyIcon: Icons.people_outline,
              emptyTitle: 'لا يوجد مستخدمون',
              emptySubtitle: 'لم يتم العثور على أي مستخدم',
              itemBuilder: (user, _) => UserCard(
                user: user,
                onToggleActive: () => controller.toggleActive(user.userId),
              ),
            ),
          ),
        ],
      ),
    );
  }
}