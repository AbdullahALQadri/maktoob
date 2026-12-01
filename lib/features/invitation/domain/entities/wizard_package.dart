
import 'package:equatable/equatable.dart';

/// Package model from API
class WizardPackage extends Equatable {
  final int id;
  final String name;
  final String nameAr;
  final double price;
  final int? invitationLimit; // null for unlimited or custom
  final bool isCustom;
  final int? minInvitations;
  final List<String> features;
  final List<String> featuresAr;
  final bool isHighlighted;

  /// False for the free trial when this phone already used it (backend
  /// `is_available`); such a package is shown but cannot be selected.
  final bool isAvailable;

  /// Price after the institution discount (backend `final_price`).
  final double? finalPrice;
  final double discountPercent;

  /// A private package assigned to this institution only.
  final bool isPrivate;

  /// Price of one invitation (backend `price_per_invitation`); null for free
  /// or unlimited packages. Bigger packages cost less per invitation.
  final double? pricePerInvitation;

  /// Saving vs the dearest per-invitation package (backend
  /// `volume_saving_percent`); 0 when none.
  final int volumeSavingPercent;

  const WizardPackage({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.price,
    this.invitationLimit,
    this.isCustom = false,
    this.minInvitations,
    this.features = const [],
    this.featuresAr = const [],
    this.isHighlighted = false,
    this.isAvailable = true,
    this.finalPrice,
    this.discountPercent = 0,
    this.isPrivate = false,
    this.pricePerInvitation,
    this.volumeSavingPercent = 0,
  });

  /// What the client actually pays (discounted when applicable).
  double get effectivePrice => finalPrice ?? price;

  bool get hasDiscount => finalPrice != null && finalPrice! < price;

  bool get hasUnlimitedInvitations => invitationLimit == null || invitationLimit == -1;

  /// Free / freemium package: a non-custom package with no price.
  /// Such events skip invoicing and are activated immediately.
  bool get isFree => !isCustom && price <= 0;

  WizardPackage copyWith({
    int? id,
    String? name,
    String? nameAr,
    double? price,
    int? invitationLimit,
    bool? isCustom,
    int? minInvitations,
    List<String>? features,
    List<String>? featuresAr,
    bool? isHighlighted,
  }) {
    return WizardPackage(
      id: id ?? this.id,
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      price: price ?? this.price,
      invitationLimit: invitationLimit ?? this.invitationLimit,
      isCustom: isCustom ?? this.isCustom,
      minInvitations: minInvitations ?? this.minInvitations,
      features: features ?? this.features,
      featuresAr: featuresAr ?? this.featuresAr,
      isHighlighted: isHighlighted ?? this.isHighlighted,
      isAvailable: isAvailable,
      finalPrice: finalPrice,
      discountPercent: discountPercent,
      isPrivate: isPrivate,
      pricePerInvitation: pricePerInvitation,
      volumeSavingPercent: volumeSavingPercent,
    );
  }

  /// The features in the reader's language (Arabic when the package has
  /// them, else the English list).
  List<String> featuresFor({required bool arabic}) => arabic && featuresAr.isNotEmpty ? featuresAr : features;

  @override
  List<Object?> get props => [
        id,
        name,
        nameAr,
        price,
        invitationLimit,
        isCustom,
        minInvitations,
        features,
        featuresAr,
        isHighlighted,
        pricePerInvitation,
        volumeSavingPercent,
      ];
}
