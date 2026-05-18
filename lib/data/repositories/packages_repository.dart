import 'package:get/get.dart' hide Response, FormData, MultipartFile;

import '../../utils/api_endpoints.dart';
import '../../utils/enums.dart';
import '../models/package_model.dart';
import '../providers/api_provider.dart';

class PackagesRepository {
  final ApiProvider _api = Get.find<ApiProvider>();

  Future<List<PackageModel>> getPackages({String? type}) async {
    final response = await _api.get(
      ApiEndpoints.packages,
      queryParameters: {if (type != null) 'type': type},
    );

    final data = response.data;
    final list = data is List
        ? data
        : (data is Map && data['data'] is List
        ? data['data'] as List
        : <dynamic>[]);

    return list.map((e) => PackageModel.fromJson(e)).toList();
  }

  Future<PackageModel> getById(int id) async {
    final response = await _api.get('${ApiEndpoints.packages}/$id');
    final data = response.data is Map && response.data['data'] != null
        ? response.data['data']
        : response.data;
    return PackageModel.fromJson(data);
  }

  Future<PackageModel> create({
    required String packageTitle,
    required PackageType packageType,
    required String category,
    String? description,
    required int durationDays,
    required double pricePerPerson,
    required int maxParticipants,
    required List<int> hotelIds,
    String? supervisorName,
    String? supervisorPhone,
    String? supervisorEmail,
  }) async {
    final response = await _api.post(
      ApiEndpoints.packages,
      data: {
        'package_title': packageTitle,
        'package_type': packageType.name,
        'category': category,
        if (description != null && description.isNotEmpty)
          'description': description,
        'duration_days': durationDays,
        'price_per_person': pricePerPerson,
        'max_participants': maxParticipants,
        'hotel_ids': hotelIds,
        // ✨ المشرف — نرسل فقط لو فيه قيمة
        if (supervisorName != null && supervisorName.isNotEmpty)
          'supervisor_name': supervisorName,
        if (supervisorPhone != null && supervisorPhone.isNotEmpty)
          'supervisor_phone': supervisorPhone,
        if (supervisorEmail != null && supervisorEmail.isNotEmpty)
          'supervisor_email': supervisorEmail,
      },
    );

    final data = response.data is Map && response.data['data'] != null
        ? response.data['data']
        : response.data;
    return PackageModel.fromJson(data);
  }

  Future<PackageModel> update(int id, Map<String, dynamic> data) async {
    final response = await _api.patch(
      '${ApiEndpoints.packages}/$id',
      data: data,
    );
    final result = response.data is Map && response.data['data'] != null
        ? response.data['data']
        : response.data;
    return PackageModel.fromJson(result);
  }

  Future<void> delete(int id) async {
    await _api.delete('${ApiEndpoints.packages}/$id');
  }

  Future<void> addHotel(int packageId, int hotelId) async {
    await _api.post('${ApiEndpoints.packages}/$packageId/hotels/$hotelId');
  }

  Future<void> removeHotel(int packageId, int hotelId) async {
    await _api.delete('${ApiEndpoints.packages}/$packageId/hotels/$hotelId');
  }
}