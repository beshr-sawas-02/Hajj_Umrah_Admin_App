import 'package:get/get.dart';
import '../../utils/api_endpoints.dart';
import '../../utils/enums.dart';
import '../models/admin_model.dart';
import '../models/pagination_model.dart';
import '../providers/api_provider.dart';

class AdminsRepository {
  final ApiProvider _api = Get.find<ApiProvider>();

  Future<PaginatedResponse<AdminModel>> getAdmins({
    int page = 1,
    int limit = 10,
    String? search,
  }) async {
    final response = await _api.get(
      ApiEndpoints.admins,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return PaginatedResponse.fromJson(
      response.data,
          (json) => AdminModel.fromJson(json),
    );
  }

  Future<AdminModel> getAdminById(int id) async {
    final response = await _api.get(ApiEndpoints.adminById(id));
    return AdminModel.fromJson(response.data);
  }

  Future<AdminModel> createAdmin({
    required String fullName,
    required String email,
    required String password,
    required AdminRole role,
  }) async {
    final response = await _api.post(
      ApiEndpoints.admins,
      data: {
        'full_name': fullName,
        'email': email,
        'password': password,
        'role': role.name,
      },
    );
    return AdminModel.fromJson(response.data);
  }

  Future<AdminModel> toggleActive(int id) async {
    final response = await _api.patch(ApiEndpoints.adminToggleActive(id));
    return AdminModel.fromJson(response.data);
  }

  Future<void> deleteAdmin(int id) async {
    await _api.delete(ApiEndpoints.adminById(id));
  }
}