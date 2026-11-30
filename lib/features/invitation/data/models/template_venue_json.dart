import '../../domain/entities/template_venue.dart';

/// Reading and writing a [DesignTemplate] as the API sends it.
extension DesignTemplateJson on DesignTemplate {
  static DesignTemplate fromJson(Map<String, dynamic> json) {
    // Gallery designs carry `title` instead of `name`.
    final name = json['name'] as String? ?? json['title'] as String? ?? '';
    // The API may return the image URL under different field names
    final previewUrl = json['preview_url'] as String? ??
        json['image_url'] as String? ??
        json['image'] as String? ??
        json['thumbnail'] as String? ??
        json['thumbnail_url'] as String? ??
        json['photo'] as String?;
    return DesignTemplate(
      id: json['id'] as int?,
      name: name,
      nameAr: json['name_ar'] as String? ?? name,
      previewUrl: previewUrl,
      isCustom: json['is_custom'] as bool? ?? false,
      hasExtraFee: json['has_extra_fee'] as bool? ?? false,
      extraFeeAmount: (json['extra_fee_amount'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'name_ar': nameAr,
      if (previewUrl != null) 'preview_url': previewUrl,
      'is_custom': isCustom,
      'has_extra_fee': hasExtraFee,
      if (extraFeeAmount != null) 'extra_fee_amount': extraFeeAmount,
    };
  }
}

/// Reading and writing a [WizardVenue] as the API sends it.
extension WizardVenueJson on WizardVenue {
  static WizardVenue fromJson(Map<String, dynamic> json) {
    final name = json['name'] as String? ?? '';
    return WizardVenue(
      id: json['id'] as int? ?? 0,
      name: name,
      nameAr: json['name_ar'] as String? ?? name,
      address: json['address'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'name_ar': nameAr,
      if (address != null) 'address': address,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
    };
  }
}
