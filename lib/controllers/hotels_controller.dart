import 'package:get/get.dart';
import '../data/models/hotel_model.dart';
import '../data/repositories/hotels_repository.dart';
import '../utils/helpers.dart';

class HotelsController extends GetxController {
  final HotelsRepository _repo = Get.find<HotelsRepository>();

  final hotels = <HotelModel>[].obs;
  final isLoading = false.obs;
  final searchLocation = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadHotels();
  }

  /// helper: جيب فندق من الـ list بالـ id
  HotelModel? getHotelById(int id) {
    return hotels.firstWhereOrNull((h) => h.hotelId == id);
  }

  Future<void> loadHotels() async {
    try {
      isLoading.value = true;
      final result = await _repo.getHotels(
        location: searchLocation.value.isEmpty ? null : searchLocation.value,
      );
      hotels.assignAll(result);
    } catch (e) {
      Helpers.showError(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refresh() async {
    await loadHotels();
  }

  void setSearch(String location) {
    searchLocation.value = location;
    loadHotels();
  }

  Future<bool> createHotel({
    required String hotelName,
    required int stars,
    required String location,
    String? roomTypes,
    String? description,
    double? latitude,
    double? longitude,
  }) async {
    try {
      await _repo.createHotel(
        hotelName: hotelName,
        stars: stars,
        location: location,
        roomTypes: roomTypes,
        description: description,
        latitude: latitude,
        longitude: longitude,
      );
      Helpers.showSuccess('تم إضافة الفندق');
      await refresh();
      return true;
    } catch (e) {
      Helpers.showError(e.toString());
      return false;
    }
  }

  Future<bool> updateHotel(int id, Map<String, dynamic> data) async {
    try {
      await _repo.updateHotel(id, data);
      Helpers.showSuccess('تم تحديث الفندق');
      await refresh();
      return true;
    } catch (e) {
      Helpers.showError(e.toString());
      return false;
    }
  }

  Future<void> deleteHotel(int id) async {
    final confirmed = await Helpers.confirmDialog(
      title: 'حذف الفندق',
      message: 'هل أنت متأكد من حذف هذا الفندق؟',
      confirmText: 'حذف',
      isDestructive: true,
    );
    if (!confirmed) return;

    try {
      await _repo.deleteHotel(id);
      hotels.removeWhere((h) => h.hotelId == id);
      Helpers.showSuccess('تم حذف الفندق');
    } catch (e) {
      Helpers.showError(e.toString());
    }
  }

  Future<void> uploadImage(int hotelId, String filePath) async {
    try {
      await _repo.uploadImage(hotelId: hotelId, filePath: filePath);
      Helpers.showSuccess('تم رفع الصورة');
      await refresh();
    } catch (e) {
      Helpers.showError(e.toString());
    }
  }
}