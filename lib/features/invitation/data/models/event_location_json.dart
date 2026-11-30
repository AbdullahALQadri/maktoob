import '../../domain/entities/event_location.dart';

/// Reading and writing a [EventLocation] as the API sends it.
extension EventLocationJson on EventLocation {
  /// Create from JSON response
  static EventLocation fromJson(Map<String, dynamic> json) {
    return EventLocation(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String,
      placeName: json['place_name'] as String?,
    );
  }

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      if (placeName != null) 'place_name': placeName,
    };
  }
}
