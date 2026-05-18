import 'package:get/get.dart';
import '../../utils/api_endpoints.dart';
import '../../utils/enums.dart';
import '../models/booking_model.dart';
import '../models/pagination_model.dart';
import '../providers/api_provider.dart';

class BookingsRepository {
  final ApiProvider _api = Get.find<ApiProvider>();

  Future<PaginatedResponse<BookingModel>> getBookings({
    int page = 1,
    int limit = 10,
    String? search,
    BookingStatus? status,
    String? packageType,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final response = await _api.get(
      ApiEndpoints.bookings,
      queryParameters: {
        'page': page,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null) 'status': status.name,
        if (packageType != null) 'package_type': packageType,
        if (fromDate != null) 'from_date': fromDate.toIso8601String(),
        if (toDate != null) 'to_date': toDate.toIso8601String(),
      },
    );
    return PaginatedResponse.fromJson(
      response.data,
          (json) => BookingModel.fromJson(json),
    );
  }

  Future<BookingModel> getBookingById(int id) async {
    final response = await _api.get(ApiEndpoints.bookingById(id));
    return BookingModel.fromJson(response.data);
  }

  Future<BookingModel> updateStatus({
    required int bookingId,
    required BookingStatus status,
    String? rejectionReason,
  }) async {
    final response = await _api.patch(
      ApiEndpoints.bookingStatus(bookingId),
      data: {
        'booking_status': status.name,
        if (rejectionReason != null && rejectionReason.isNotEmpty)
          'rejection_reason': rejectionReason,
      },
    );
    return BookingModel.fromJson(response.data);
  }
}