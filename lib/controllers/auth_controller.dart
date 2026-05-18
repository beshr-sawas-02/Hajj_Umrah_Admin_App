import 'package:get/get.dart';
import '../data/models/admin_model.dart';
import '../data/repositories/auth_repository.dart';
import '../routes/app_routes.dart';
import '../utils/helpers.dart';

class AuthController extends GetxController {
  final AuthRepository _repo = Get.find<AuthRepository>();

  final isLoading = false.obs;
  final currentAdmin = Rxn<AdminModel>();

  @override
  void onInit() {
    super.onInit();
    currentAdmin.value = _repo.currentAdmin;
  }

  bool get isLoggedIn => _repo.isLoggedIn;
  bool get isSuperAdmin => currentAdmin.value?.isSuperAdmin ?? false;

  Future<void> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      final response = await _repo.adminLogin(email: email, password: password);
      currentAdmin.value = response.admin;
      Get.offAllNamed(AppRoutes.main);
      Helpers.showSuccess('مرحباً ${response.admin.fullName}');
    } catch (e) {
      Helpers.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    final confirmed = await Helpers.confirmDialog(
      title: 'تسجيل الخروج',
      message: 'هل أنت متأكد من تسجيل الخروج؟',
      confirmText: 'خروج',
      isDestructive: true,
    );
    if (!confirmed) return;

    await _repo.logout();
    currentAdmin.value = null;
    Get.offAllNamed(AppRoutes.login);
  }
}