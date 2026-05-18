import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../utils/api_endpoints.dart';
import '../../utils/constants.dart';
import '../models/admin_model.dart';
import '../providers/api_provider.dart';

class AuthRepository {
  final ApiProvider _api = Get.find<ApiProvider>();
  final _storage = GetStorage();

  Future<LoginResponse> adminLogin({
    required String email,
    required String password,
  }) async {
    final response = await _api.post(
      ApiEndpoints.adminLogin,
      data: {'email': email, 'password': password},
    );
    final loginResponse = LoginResponse.fromJson(response.data);
    await _persistSession(loginResponse);
    return loginResponse;
  }

  Future<void> _persistSession(LoginResponse response) async {
    await _storage.write(StorageKeys.accessToken, response.accessToken);
    await _storage.write(StorageKeys.adminData, response.admin.toJson());
    await _storage.write(StorageKeys.isLoggedIn, true);
  }

  Future<void> logout() async {
    await _storage.remove(StorageKeys.accessToken);
    await _storage.remove(StorageKeys.adminData);
    await _storage.write(StorageKeys.isLoggedIn, false);
  }

  bool get isLoggedIn {
    final token = _storage.read<String>(StorageKeys.accessToken);
    final flag = _storage.read<bool>(StorageKeys.isLoggedIn) ?? false;
    return token != null && token.isNotEmpty && flag;
  }

  AdminModel? get currentAdmin {
    final data = _storage.read<Map>(StorageKeys.adminData);
    if (data == null) return null;
    try {
      return AdminModel.fromJson(Map<String, dynamic>.from(data));
    } catch (_) {
      return null;
    }
  }
}