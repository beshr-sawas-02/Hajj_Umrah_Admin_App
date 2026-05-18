import 'package:get/get.dart';
import '../../utils/api_endpoints.dart';
import '../../utils/enums.dart';
import '../models/family_proof_model.dart';
import '../models/pagination_model.dart';
import '../providers/api_provider.dart';

class FamilyProofRepository {
  final ApiProvider _api = Get.find<ApiProvider>();

  Future<PaginatedResponse<FamilyProofModel>> getDocuments({
    int page = 1,
    int limit = 10,
    String? search,
    VerificationStatus? status,
    int? bookingId,
  }) async {
    final response = await _api.get(
      ApiEndpoints.familyProof,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null) 'status': status.name,
        if (bookingId != null) 'booking_id': bookingId,
      },
    );
    return PaginatedResponse.fromJson(
      response.data,
          (json) => FamilyProofModel.fromJson(json),
    );
  }

  Future<PaginatedResponse<FamilyProofModel>> getPending({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _api.get(
      ApiEndpoints.familyProofPending,
      queryParameters: {'page': page, 'limit': limit},
    );
    return PaginatedResponse.fromJson(
      response.data,
          (json) => FamilyProofModel.fromJson(json),
    );
  }

  Future<FamilyProofStats> getStats() async {
    final response = await _api.get(ApiEndpoints.familyProofStats);
    return FamilyProofStats.fromJson(response.data);
  }

  Future<FamilyProofModel> getById(int id) async {
    final response = await _api.get(ApiEndpoints.familyProofById(id));
    return FamilyProofModel.fromJson(response.data);
  }

  Future<FamilyProofModel> verify({
    required int documentId,
    required VerificationStatus status,
    String? rejectionReason,
  }) async {
    final response = await _api.patch(
      ApiEndpoints.familyProofVerify(documentId),
      data: {
        'status': status.name,
        if (status == VerificationStatus.REJECTED && rejectionReason != null)
          'rejection_reason': rejectionReason,
      },
    );
    return FamilyProofModel.fromJson(response.data);
  }
}