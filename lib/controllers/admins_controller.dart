import 'package:get/get.dart';
import '../data/models/admin_model.dart';
import '../data/models/pagination_model.dart';
import '../data/repositories/admins_repository.dart';
import '../utils/enums.dart';
import '../utils/helpers.dart';
import 'paginated_list_controller.dart';

class AdminsController extends PaginatedListController<AdminModel> {
  final AdminsRepository _repo = Get.find<AdminsRepository>();

  @override
  Future<PaginatedResponse<AdminModel>> fetchPage(int page) {
    return _repo.getAdmins(
      page: page,
      limit: 10,
      search: searchQuery.value.isEmpty ? null : searchQuery.value,
    );
  }

  Future<bool> createAdmin({
    required String fullName,
    required String email,
    required String password,
    required AdminRole role,
  }) async {
    try {
      await _repo.createAdmin(
        fullName: fullName,
        email: email,
        password: password,
        role: role,
      );
      Helpers.showSuccess('تم إضافة الأدمن');
      await refresh();
      return true;
    } catch (e) {
      Helpers.showError(e.toString());
      return false;
    }
  }

  Future<void> toggleActive(int adminId) async {
    try {
      final updated = await _repo.toggleActive(adminId);
      final idx = items.indexWhere((a) => a.adminId == adminId);
      if (idx != -1) {
        items[idx] = updated;
      }
      Helpers.showSuccess(
        updated.isActive ? 'تم تفعيل الأدمن' : 'تم تعطيل الأدمن',
      );
    } catch (e) {
      Helpers.showError(e.toString());
    }
  }

  Future<void> deleteAdmin(int adminId) async {
    final confirmed = await Helpers.confirmDialog(
      title: 'حذف أدمن',
      message: 'هل أنت متأكد من حذف هذا الأدمن؟ هذا الإجراء لا يمكن التراجع عنه.',
      confirmText: 'حذف',
      isDestructive: true,
    );
    if (!confirmed) return;

    try {
      await _repo.deleteAdmin(adminId);
      items.removeWhere((a) => a.adminId == adminId);
      Helpers.showSuccess('تم حذف الأدمن');
    } catch (e) {
      Helpers.showError(e.toString());
    }
  }
}