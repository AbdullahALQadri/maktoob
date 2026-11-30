import '../../domain/entities/extra_service.dart';

/// Reading and writing a [ExtraServiceOption] as the API sends it.
extension ExtraServiceOptionJson on ExtraServiceOption {
  static ExtraServiceOption fromJson(Map<String, dynamic> json) {
    final nameAr = json['name_ar']?.toString() ?? '';
    final nameEn = json['name_en']?.toString();
    final ar = ExtraServiceJson._lines(json['includes_ar']);
    final en = ExtraServiceJson._lines(json['includes_en']);
    return ExtraServiceOption(
      id: int.tryParse('${json['id']}') ?? 0,
      name: (nameEn == null || nameEn.isEmpty) ? nameAr : nameEn,
      nameAr: nameAr,
      price: ExtraServiceJson._parsePrice(json['price']),
      includes: en.isNotEmpty ? en : ar,
      includesAr: ar,
    );
  }
}

/// Reading and writing a [ExtraService] as the API sends it.
extension ExtraServiceJson on ExtraService {
  /// Create from JSON response
  static ExtraService fromJson(Map<String, dynamic> json) {
    // API returns name_en/name_ar, fallback to name for compatibility
    final nameEn = json['name_en'] as String? ?? json['name'] as String?;
    final nameAr = json['name_ar'] as String?;

    return ExtraService(
      id: json['id'] as int,
      name: nameEn ?? nameAr ?? '',
      nameAr: nameAr ?? nameEn ?? '',
      description: json['description_en'] as String? ?? json['description'] as String?,
      descriptionAr: json['description_ar'] as String?,
      price: _parsePrice(json['price'] ?? json['base_price']),
      // `icon` is a web icon-font class (e.g. "bx bx-camera"), not an image.
      iconUrl: _url(json['icon_url']) ?? _url(json['image_url']) ?? _url(json['icon']),
      eventTypeId: json['event_type_id'] as int?,
      includes: _lines(json['includes_en']).isNotEmpty
          ? _lines(json['includes_en'])
          : _lines(json['includes_ar']),
      includesAr: _lines(json['includes_ar']),
      leadTimeDays: int.tryParse('${json['lead_time_days'] ?? 0}') ?? 0,
      options: ((json['active_options'] ?? json['options']) as List? ?? const [])
          .whereType<Map>()
          .map((o) => ExtraServiceOptionJson.fromJson(Map<String, dynamic>.from(o)))
          .toList(),
    );
  }

  static String? _url(dynamic value) {
    final s = value?.toString() ?? '';
    return s.startsWith('http') ? s : null;
  }

  static List<String> _lines(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
    }
    return (value?.toString() ?? '')
        .split(RegExp(r'\r?\n'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  /// Parse price from various formats (String or num)
  static double _parsePrice(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// Convert to JSON for API request
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'name_ar': nameAr,
      if (description != null) 'description': description,
      if (descriptionAr != null) 'description_ar': descriptionAr,
      'price': price,
      if (iconUrl != null) 'icon_url': iconUrl,
      if (eventTypeId != null) 'event_type_id': eventTypeId,
    };
  }
}
