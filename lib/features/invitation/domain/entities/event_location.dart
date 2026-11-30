import 'package:equatable/equatable.dart';

/// Model for custom location selected from Google Maps
class EventLocation extends Equatable {
  final double latitude;
  final double longitude;
  final String address;
  final String? placeName;

  const EventLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
    this.placeName,
  });

  /// Gaza bounding box for validation
  static const double gazaMinLat = 31.2169;
  static const double gazaMaxLat = 31.5965;
  static const double gazaMinLng = 34.2192;
  static const double gazaMaxLng = 34.5584;

  /// Check if location is within Gaza bounds
  bool get isInGaza {
    return latitude >= gazaMinLat &&
        latitude <= gazaMaxLat &&
        longitude >= gazaMinLng &&
        longitude <= gazaMaxLng;
  }

  EventLocation copyWith({
    double? latitude,
    double? longitude,
    String? address,
    String? placeName,
  }) {
    return EventLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      placeName: placeName ?? this.placeName,
    );
  }

  @override
  List<Object?> get props => [latitude, longitude, address, placeName];
}
