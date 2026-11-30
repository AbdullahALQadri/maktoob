import '../../domain/entities/guest_info.dart';

/// Reading and writing a [GuestInfo] as the API sends it.
extension GuestInfoJson on GuestInfo {
  /// Create from JSON response
  static GuestInfo fromJson(Map<String, dynamic> json) {
    return GuestInfo(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      status: GuestStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => GuestStatus.pending,
      ),
      source: GuestSource.values.firstWhere(
        (e) => e.name == json['source'],
        orElse: () => GuestSource.manual,
      ),
    );
  }

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': normalizedPhone,
      if (email.isNotEmpty) 'email': email,
      'status': status.name,
      'source': source.name,
    };
  }
}
