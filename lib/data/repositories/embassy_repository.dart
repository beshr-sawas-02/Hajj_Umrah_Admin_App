import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;

import '../../utils/api_endpoints.dart';
import '../../utils/enums.dart';
import '../models/embassy_model.dart';
import '../models/pagination_model.dart';
import '../providers/api_provider.dart';

class EmbassyRepository {
  final ApiProvider _api = Get.find<ApiProvider>();

  Future<PaginatedResponse<EmbassyResultModel>> getResults({
    int page = 1,
    int limit = 10,
    String? search,
    EmbassyStatus? status,
  }) async {
    final response = await _api.get(
      ApiEndpoints.embassy,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null) 'status': status.name,
      },
    );
    return PaginatedResponse.fromJson(
      response.data,
          (json) => EmbassyResultModel.fromJson(json),
    );
  }

  Future<EmbassyStats> getStats() async {
    final response = await _api.get(ApiEndpoints.embassyStats);
    return EmbassyStats.fromJson(response.data);
  }

  Future<EmbassyResultModel> getById(int id) async {
    final response = await _api.get(ApiEndpoints.embassyById(id));
    return EmbassyResultModel.fromJson(response.data);
  }

  /// ✨ معدّل: يرجع نتيجة واحدة (أو null) بدل List
  Future<EmbassyResultModel?> getByBooking(int bookingId) async {
    final response = await _api.get(ApiEndpoints.embassyByBooking(bookingId));
    if (response.data == null) return null;
    return EmbassyResultModel.fromJson(response.data);
  }

  Future<EmbassyResultModel> updateResult({
    required int resultId,
    required EmbassyStatus status,
    String? notes,
    String? rejectionReason,
  }) async {
    final response = await _api.patch(
      ApiEndpoints.embassyResultUpdate(resultId),
      data: {
        'embassy_status': status.name,
        if (notes != null) 'notes': notes,
        if (status == EmbassyStatus.REJECTED && rejectionReason != null)
          'rejection_reason': rejectionReason,
      },
    );
    return EmbassyResultModel.fromJson(response.data);
  }

  /// ✨ جديد: رفع ملف Excel
  Future<UploadReportModel> uploadExcel(File file) async {
    final fileName = file.path.split(Platform.pathSeparator).last;
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: fileName,
      ),
    });

    final response = await _api.post(
      ApiEndpoints.embassyUploadExcel,
      data: formData,
    );
    return UploadReportModel.fromJson(response.data);
  }
}