import 'package:get/get.dart';
import '../../utils/api_endpoints.dart';
import '../models/pagination_model.dart';
import '../models/user_model.dart';
import '../providers/api_provider.dart';

class UsersRepository {
  final ApiProvider _api = Get.find<ApiProvider>();

  Future<PaginatedResponse<UserModel>> getUsers({
    int page = 1,
    int limit = 10,
    String? search,
  }) async {
    final response = await _api.get(
      ApiEndpoints.users,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return PaginatedResponse.fromJson(
      response.data,
          (json) => UserModel.fromJson(json),
    );
  }

  Future<UserModel> getUserById(int id) async {
    final response = await _api.get(ApiEndpoints.userById(id));
    return UserModel.fromJson(response.data);
  }

  Future<UserModel> toggleActive(int id) async {
    final response = await _api.patch(ApiEndpoints.userToggleActive(id));
    return UserModel.fromJson(response.data);
  }
}