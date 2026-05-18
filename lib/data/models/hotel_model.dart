import '../../utils/helpers.dart';

class HotelModel {
  final int hotelId;
  final String hotelName;
  final int stars;
  final String? roomTypes;
  final String? description;
  final String location;
  final double? latitude;
  final double? longitude;
  final List<HotelImage> images;
  final DateTime? createdAt;

  HotelModel({
    required this.hotelId,
    required this.hotelName,
    required this.stars,
    this.roomTypes,
    this.description,
    required this.location,
    this.latitude,
    this.longitude,
    this.images = const [],
    this.createdAt,
  });

  factory HotelModel.fromJson(Map<String, dynamic> json) {
    return HotelModel(
      hotelId: Helpers.parseId(json['hotel_id']),
      hotelName: json['hotel_name'] ?? '',
      stars: json['stars'] ?? 0,
      roomTypes: json['room_types'],
      description: json['description'],
      location: json['location'] ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      images: (json['hotel_images'] as List? ?? [])
          .map((e) => HotelImage.fromJson(e))
          .toList(),
      createdAt: Helpers.parseDate(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'hotel_name': hotelName,
    'stars': stars,
    if (roomTypes != null) 'room_types': roomTypes,
    if (description != null) 'description': description,
    'location': location,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
  };

  String? get firstImageUrl => images.isNotEmpty ? images.first.imageUrl : null;
}

class HotelImage {
  final int imageId;
  final int hotelId;
  final String imageUrl;
  final int imageOrder;

  HotelImage({
    required this.imageId,
    required this.hotelId,
    required this.imageUrl,
    required this.imageOrder,
  });

  factory HotelImage.fromJson(Map<String, dynamic> json) {
    return HotelImage(
      imageId: Helpers.parseId(json['image_id']),
      hotelId: Helpers.parseId(json['hotel_id']),
      imageUrl: json['image_url'] ?? '',
      imageOrder: json['image_order'] ?? 0,
    );
  }
}