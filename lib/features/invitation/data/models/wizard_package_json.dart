import 'dart:convert';

import '../../domain/entities/wizard_package.dart';

/// Reading and writing a [WizardPackage] as the API sends it.
extension WizardPackageJson on WizardPackage {
  static WizardPackage fromJson(Map<String, dynamic> json) {
    // API returns name_en/name_ar, fallback to name for compatibility
    final nameEn = json['name_en'] as String? ?? json['name'] as String?;
    final nameAr = json['name_ar'] as String?;

    // Parse price from various formats (String or num)
    double parsePrice(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    // Parse features from JSON string or list
    List<String> features = [];
    List<String> featuresAr = [];
    final featuresRaw = json['features'];
    if (featuresRaw is String) {
      // Features is a JSON string like {"ar":["..."],"en":["..."]}
      try {
        final parsed = jsonDecode(featuresRaw) as Map<String, dynamic>;
        features = (parsed['en'] as List?)?.map((e) => e.toString()).toList() ?? [];
        featuresAr = (parsed['ar'] as List?)?.map((e) => e.toString()).toList() ?? [];
      } catch (_) {
        // Ignore parsing errors
      }
    } else if (featuresRaw is List) {
      features = featuresRaw.map((e) => e.toString()).toList();
    }
    // Override featuresAr if provided separately
    if (json['features_ar'] is List) {
      featuresAr = (json['features_ar'] as List).map((e) => e.toString()).toList();
    }

    return WizardPackage(
      id: json['id'] as int? ?? 0,
      name: nameEn ?? nameAr ?? '',
      nameAr: nameAr ?? nameEn ?? '',
      price: parsePrice(json['price']),
      // API uses invitations_limit, code expects invitation_limit
      invitationLimit: json['invitations_limit'] as int? ?? json['invitation_limit'] as int?,
      isCustom: json['is_custom'] as bool? ?? false,
      minInvitations: json['min_invitations'] as int?,
      features: features,
      featuresAr: featuresAr,
      isHighlighted: json['is_highlighted'] as bool? ?? false,
      isAvailable: json['is_available'] as bool? ?? true,
      finalPrice: json['final_price'] == null ? null : parsePrice(json['final_price']),
      discountPercent: parsePrice(json['discount_percent']),
      isPrivate: json['is_private'] == true || json['is_private'] == 1,
      pricePerInvitation: json['price_per_invitation'] == null ? null : parsePrice(json['price_per_invitation']),
      volumeSavingPercent: parsePrice(json['volume_saving_percent']).round(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'name_ar': nameAr,
      'price': price,
      if (invitationLimit != null) 'invitation_limit': invitationLimit,
      'is_custom': isCustom,
      if (minInvitations != null) 'min_invitations': minInvitations,
      'features': features,
      'features_ar': featuresAr,
      'is_highlighted': isHighlighted,
    };
  }
}
