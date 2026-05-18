import 'package:get/get.dart';
import '../data/models/pagination_model.dart';
import '../data/models/user_model.dart';
import '../data/repositories/users_repository.dart';
import '../utils/helpers.dart';
import 'paginated_list_controller.dart';

class UsersController extends PaginatedListController<UserModel> {
  final UsersRepository _repo = Get.find<UsersRepository>();

  @override
  Future<PaginatedResponse<UserModel>> fetchPage(int page) {
    return _repo.getUsers(
      page: page,
      limit: 10,
      search: searchQuery.value.isEmpty ? null : searchQuery.value,
    );
  }

  Future<void> toggleActive(int userId) async {
    try {
      final updated = await _repo.toggleActive(userId);
      // Update item in-place
      final idx = items.indexWhere((u) => u.userId == userId);
      if (idx != -1) {
        items[idx] = updated;
      }
      Helpers.showSuccess(
        updated.isActive ? 'تم تفعيل المستخدم' : 'تم تعطيل المستخدم',
      );
    } catch (e) {
      Helpers.showError(e.toString());
    }
  }
}