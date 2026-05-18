import 'package:get/get.dart';

import '../../utils/api_endpoints.dart';
import '../models/payment_model.dart';
import '../providers/api_provider.dart';

class PaymentsRepository {
  final ApiProvider _api = Get.find<ApiProvider>();

  /// جلب تاريخ الدفعات + ملخص لحجز معيّن
  Future<PaymentsHistoryResult> getByBooking(int bookingId) async {
    final response = await _api.get(
      ApiEndpoints.paymentsByBooking(bookingId),
    );
    return PaymentsHistoryResult.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}