import 'package:equatable/equatable.dart';

/// Template model from API
class DesignTemplate extends Equatable {
  final int? id; // null for custom template
  final String name;
  final String nameAr;
  final String? previewUrl;
  final String? imageUrl; // Alias for previewUrl
  final bool isCustom;
  final bool hasExtraFee;
  final double? extraFeeAmount;

  const DesignTemplate({
    this.id,
    required this.name,
    required this.nameAr,
    this.previewUrl,
    String? imageUrl,
    this.isCustom = false,
    this.hasExtraFee = false,
    this.extraFeeAmount,
  }) : imageUrl = imageUrl ?? previewUrl;

  /// Create custom template placeholder
  factory DesignTemplate.customPlaceholder() {
    return const DesignTemplate(
      id: null,
      name: 'Custom Template',
      nameAr: 'قالب مخصص',
      isCustom: true,
      hasExtraFee: true,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, nameAr, previewUrl, isCustom, hasExtraFee, extraFeeAmount];
}

/// Venue model from API
class WizardVenue extends Equatable {
  final int id;
  final String name;
  final String nameAr;
  final String? address;
  final double? latitude;
  final double? longitude;

  const WizardVenue({
    required this.id,
    required this.name,
    required this.nameAr,
    this.address,
    this.latitude,
    this.longitude,
  });

  @override
  List<Object?> get props => [id, name, nameAr, address, latitude, longitude];
}
