import 'package:get/get.dart';
import '../data/models/booking_model.dart';
import '../data/models/pagination_model.dart';
import '../data/repositories/bookings_repository.dart';
import '../utils/enums.dart';
import '../utils/helpers.dart';
import 'paginated_list_controller.dart';

class BookingsController extends PaginatedListController<BookingModel> {
  final BookingsRepository _repo = Get.find<BookingsRepository>();

  final selectedStatus = Rxn<BookingStatus>();
  final selectedPackageType = RxnString();

  @override
  Future<PaginatedResponse<BookingModel>> fetchPage(int page) {
    return _repo.getBookings(
      page: page,
      limit: 10,
      search: searchQuery.value.isEmpty ? null : searchQuery.value,
      status: selectedStatus.value,
      packageType: selectedPackageType.value,
    );
  }

  void setStatusFilter(BookingStatus? status) {
    selectedStatus.value = status;
    loadFirst();
  }

  void setPackageTypeFilter(String? type) {
    selectedPackageType.value = type;
    loadFirst();
  }

  void clearFilters() {
    selectedStatus.value = null;
    selectedPackageType.value = null;
    searchQuery.value = '';
    loadFirst();
  }

  Future<void> updateStatus(
      int bookingId,
      BookingStatus newStatus, {
        String? rejectionReason,
      }) async {
    try {
      await _repo.updateStatus(
        bookingId: bookingId,
        status: newStatus,
        rejectionReason: rejectionReason,
      );
      Helpers.showSuccess('تم تحديث حالة الحجز');
      await refresh();
    } catch (e) {
      Helpers.showError(e.toString());
    }
  }
}

/// Controller for booking details screen
class BookingDetailsController extends GetxController {
  final BookingsRepository _repo = Get.find<BookingsRepository>();

  final booking = Rxn<BookingModel>();
  final isLoading = false.obs;
  final isProcessing = false.obs;
  final bookingId = 0.obs;

  @override
  void onInit() {
    super.onInit();
    final id = Get.arguments as int?;
    if (id != null) {
      bookingId.value = id;
      loadBooking();
    }
  }

  Future<void> loadBooking() async {
    if (bookingId.value == 0) return;
    try {
      isLoading.value = true;
      booking.value = await _repo.getBookingById(bookingId.value);
    } catch (e) {
      Helpers.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateStatus(BookingStatus status, {String? reason}) async {
    try {
      isProcessing.value = true;
      await _repo.updateStatus(
        bookingId: bookingId.value,
        status: status,
        rejectionReason: reason,
      );
      Helpers.showSuccess('تم تحديث الحالة');
      await loadBooking();
    } catch (e) {
      Helpers.showError(e.toString());
    } finally {
      isProcessing.value = false;
    }
  }
}