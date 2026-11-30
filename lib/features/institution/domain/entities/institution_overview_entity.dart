part of 'institution_entity.dart';

/// `GET /institution`.
class InstitutionOverviewEntity extends Equatable {
  final bool isInstitutionAccount;
  final InstitutionEntity? institution;
  final List<InstitutionMembershipEntity> memberships;
  final List<PendingInviteEntity> pendingInvites;

  const InstitutionOverviewEntity({
    this.isInstitutionAccount = false,
    this.institution,
    this.memberships = const [],
    this.pendingInvites = const [],
  });

  @override
  List<Object?> get props => [isInstitutionAccount, institution, memberships, pendingInvites];
}

class CreditTransactionEntity extends Equatable {
  final int id;

  /// topup | usage | adjustment
  final String type;
  final int amount;
  final int balanceAfter;
  final int? eventId;
  final String? note;
  final DateTime? createdAt;

  const CreditTransactionEntity({
    required this.id,
    required this.type,
    required this.amount,
    required this.balanceAfter,
    this.eventId,
    this.note,
    this.createdAt,
  });

  @override
  List<Object?> get props => [id, type, amount, balanceAfter, eventId, note, createdAt];
}

/// `GET /institution/credits`.
class InstitutionCreditsEntity extends Equatable {
  final int balance;
  final double discountPercent;
  final List<CreditTransactionEntity> transactions;

  const InstitutionCreditsEntity({
    required this.balance,
    this.discountPercent = 0,
    this.transactions = const [],
  });

  @override
  List<Object?> get props => [balance, discountPercent, transactions];
}

/// Fields sent to `POST /institution/profile` (and register).
class InstitutionProfileInput extends Equatable {
  final String nameAr;
  final String? nameEn;
  final String? sector;
  final String? contactPerson;
  final String? contactPhone;
  final String? registrationNumber;
  final String? taxNumber;
  final String? website;
  final String? officialEmail;
  final String? governorate;
  final String? address;
  final String? description;
  final String? tradeNameAr;
  final String? tradeNameEn;
  final String? legalForm;
  final String? registrationAuthority;
  final String? registrationCountry;

  /// Y-m-d.
  final String? registrationDate;
  final String? representativeRole;
  final String? country;

  /// The owner confirmed they may represent the organization and the data is accurate.
  final bool declaration;

  /// Local file path of a new logo (jpg/png/webp, max 2 MB, ≥128×128).
  final String? logoPath;

  /// When true, optional fields are always sent (an empty value clears them).
  /// Registration leaves it false and sends only what was filled in.
  final bool sendEmpty;

  const InstitutionProfileInput({
    required this.nameAr,
    this.nameEn,
    this.sector,
    this.contactPerson,
    this.contactPhone,
    this.registrationNumber,
    this.taxNumber,
    this.website,
    this.officialEmail,
    this.governorate,
    this.address,
    this.description,
    this.tradeNameAr,
    this.tradeNameEn,
    this.legalForm,
    this.registrationAuthority,
    this.registrationCountry,
    this.registrationDate,
    this.representativeRole,
    this.country,
    this.declaration = false,
    this.logoPath,
    this.sendEmpty = false,
  });

  Map<String, dynamic> toFields() {
    final optional = <String, String?>{
      'organization_name_en': nameEn,
      'sector': sector,
      'contact_person': contactPerson,
      'contact_phone': contactPhone,
      'registration_number': registrationNumber,
      'tax_number': taxNumber,
      'website': website,
      'official_email': officialEmail,
      'governorate': governorate,
      'address': address,
      'description': description,
      'trade_name_ar': tradeNameAr,
      'trade_name_en': tradeNameEn,
      'legal_form': legalForm,
      'registration_authority': registrationAuthority,
      'registration_country': registrationCountry,
      'registration_date': registrationDate,
      'representative_role': representativeRole,
      'country': country,
    };
    return {
      'organization_name_ar': nameAr,
      for (final e in optional.entries)
        if (sendEmpty || (e.value ?? '').trim().isNotEmpty) e.key: (e.value ?? '').trim(),
      if (declaration) 'declaration': '1',
    };
  }

  @override
  List<Object?> get props => [
        nameAr,
        nameEn,
        sector,
        contactPerson,
        contactPhone,
        registrationNumber,
        taxNumber,
        website,
        officialEmail,
        governorate,
        address,
        description,
        tradeNameAr,
        tradeNameEn,
        legalForm,
        registrationAuthority,
        registrationCountry,
        registrationDate,
        representativeRole,
        country,
        declaration,
        logoPath,
        sendEmpty,
      ];
}

/// Sectors accepted by the backend (`Institution::SECTORS`).
const List<String> kInstitutionSectors = [
  'company',
  'association',
  'ngo',
  'education',
  'government',
  'health',
  'other',
];

/// Palestinian governorates: stored value (English, as the backend keeps it)
/// → Arabic label. Mirrors `Institution::GOVERNORATES`.
const Map<String, String> kPalestineGovernorates = {
  'Gaza': 'غزة',
  'North Gaza': 'شمال غزة',
  'Deir al-Balah': 'دير البلح',
  'Khan Younis': 'خان يونس',
  'Rafah': 'رفح',
  'Jerusalem': 'القدس',
  'Ramallah and al-Bireh': 'رام الله والبيرة',
  'Bethlehem': 'بيت لحم',
  'Hebron': 'الخليل',
  'Jericho': 'أريحا',
  'Nablus': 'نابلس',
  'Jenin': 'جنين',
  'Tulkarm': 'طولكرم',
  'Qalqilya': 'قلقيلية',
  'Salfit': 'سلفيت',
  'Tubas': 'طوباس',
};

/// Roles an owner can give a team member.
const List<String> kInstitutionMemberRoles = ['manager', 'door_staff', 'viewer'];
