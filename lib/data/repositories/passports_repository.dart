import 'package:get/get.dart';
import '../../utils/api_endpoints.dart';
import '../../utils/enums.dart';
import '../models/pagination_model.dart';
import '../models/passport_model.dart';
import '../providers/api_provider.dart';

class PassportsRepository {
  final ApiProvider _api = Get.find<ApiProvider>();

  Future<PaginatedResponse<PassportModel>> getPassports({
    int page = 1,
    int limit = 10,
    String? search,
    bool? verified,
    int? bookingId,
  }) async {
    final response = await _api.get(
      ApiEndpoints.passports,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
        if (verified != null) 'verified': verified.toString(),
        if (bookingId != null) 'booking_id': bookingId,
      },
    );
    return PaginatedResponse.fromJson(
      response.data,
          (json) => PassportModel.fromJson(json),
    );
  }

  Future<PaginatedResponse<PassportModel>> getPendingPassports({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _api.get(
      ApiEndpoints.passportsPending,
      queryParameters: {'page': page, 'limit': limit},
    );
    return PaginatedResponse.fromJson(
      response.data,
          (json) => PassportModel.fromJson(json),
    );
  }

  Future<PassportStats> getStats() async {
    final response = await _api.get(ApiEndpoints.passportsStats);
    return PassportStats.fromJson(response.data);
  }

  Future<PassportModel> getPassportById(int id) async {
    final response = await _api.get(ApiEndpoints.passportById(id));
    return PassportModel.fromJson(response.data);
  }

  Future<PassportModel> verifyPassport({
    required int passportId,
    required bool approved,
    String? fullNameEn,
    String? fullNameAr,
    String? passportNumber,
    String? nationality,
    Gender? gender,
    DateTime? dateOfBirth,
    DateTime? issueDate,
    DateTime? expiryDate,
    String? rejectionReason,
  }) async {
    final response = await _api.patch(
      ApiEndpoints.passportVerify(passportId),
      data: {
        'verified_by_admin': approved,
        if (approved) ...{
          if (fullNameEn != null) 'full_name_en': fullNameEn,
          if (fullNameAr != null) 'full_name_ar': fullNameAr,
          if (passportNumber != null) 'passport_number': passportNumber,
          if (nationality != null) 'nationality': nationality,
          if (gender != null) 'gender': gender.name,
          if (dateOfBirth != null)
            'date_of_birth': dateOfBirth.toIso8601String(),
          if (issueDate != null) 'issue_date': issueDate.toIso8601String(),
          if (expiryDate != null) 'expiry_date': expiryDate.toIso8601String(),
        },
        if (!approved && rejectionReason != null)
          'rejection_reason': rejectionReason,
      },
    );
    return PassportModel.fromJson(response.data);
  }
}