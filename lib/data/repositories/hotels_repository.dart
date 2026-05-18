import 'package:get/get.dart';
import '../../utils/api_endpoints.dart';
import '../models/hotel_model.dart';
import '../providers/api_provider.dart';

class HotelsRepository {
  final ApiProvider _api = Get.find<ApiProvider>();

  Future<List<HotelModel>> getHotels({String? location}) async {
    final response = await _api.get(
      ApiEndpoints.hotels,
      queryParameters: {
        if (location != null && location.isNotEmpty) 'location': location,
      },
    );
    return (response.data as List).map((e) => HotelModel.fromJson(e)).toList();
  }

  Future<HotelModel> getHotelById(int id) async {
    final response = await _api.get(ApiEndpoints.hotelById(id));
    return HotelModel.fromJson(response.data);
  }

  Future<HotelModel> createHotel({
    required String hotelName,
    required int stars,
    required String location,
    String? roomTypes,
    String? description,
    double? latitude,
    double? longitude,
  }) async {
    final response = await _api.post(
      ApiEndpoints.hotels,
      data: {
        'hotel_name': hotelName,
        'stars': stars,
        'location': location,
        if (roomTypes != null) 'room_types': roomTypes,
        if (description != null) 'description': description,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      },
    );
    return HotelModel.fromJson(response.data);
  }

  Future<HotelModel> updateHotel(int id, Map<String, dynamic> data) async {
    final response = await _api.patch(
      ApiEndpoints.hotelById(id),
      data: data,
    );
    return HotelModel.fromJson(response.data);
  }

  Future<void> deleteHotel(int id) async {
    await _api.delete(ApiEndpoints.hotelById(id));
  }

  Future<HotelImage> uploadImage({
    required int hotelId,
    required String filePath,
    int order = 0,
  }) async {
    final response = await _api.uploadFile(
      ApiEndpoints.hotelImage(hotelId),
      filePath: filePath,
      fieldName: 'image',
      queryParameters: {'order': order.toString()},
    );
    return HotelImage.fromJson(response.data);
  }

  Future<void> deleteImage(int hotelId, int imageId) async {
    await _api.delete(ApiEndpoints.hotelImageById(hotelId, imageId));
  }
}