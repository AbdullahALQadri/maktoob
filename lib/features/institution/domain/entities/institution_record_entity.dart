part of 'institution_entity.dart';

/// The institution (company / association) owned by the logged-in client.
class InstitutionEntity extends Equatable {
  final int id;
  final InstitutionStatus status;
  final String nameAr;
  final String? nameEn;
  final String? sector;
  final String? contactPerson;
  final String? contactPhone;
  final String? registrationNumber;
  final String? logoUrl;
  final String? rejectionReason;
  final double discountPercent;
  final int invitationCredits;
  final String? taxNumber;
  final String? website;
  final String? officialEmail;
  final String? governorate;
  final String? address;
  final String? description;
  final String? suspensionReason;
  final bool declarationAccepted;
  final InstitutionVerification verification;
  final List<InstitutionDocumentEntity> documents;
  final InstitutionPendingChanges? pendingChanges;

  /// Brand names guests see on invitations (optional); [nameAr] / [nameEn]
  /// are the OFFICIAL names as on the registration certificate.
  final String? tradeNameAr;
  final String? tradeNameEn;
  final String? legalForm;
  final String? registrationAuthority;

  /// ISO 3166 alpha-2.
  final String? registrationCountry;

  /// Its name in Arabic and English, for showing.
  final ({String? ar, String? en})? registrationCountryNames;

  /// Y-m-d.
  final String? registrationDate;

  /// owner | director | authorized
  final String? representativeRole;

  /// Where the organization is based (ISO 3166 alpha-2).
  final String? country;

  const InstitutionEntity({
    required this.id,
    required this.status,
    required this.nameAr,
    this.nameEn,
    this.sector,
    this.contactPerson,
    this.contactPhone,
    this.registrationNumber,
    this.logoUrl,
    this.rejectionReason,
    this.discountPercent = 0,
    this.invitationCredits = 0,
    this.taxNumber,
    this.website,
    this.officialEmail,
    this.governorate,
    this.address,
    this.description,
    this.suspensionReason,
    this.declarationAccepted = false,
    this.verification = const InstitutionVerification(),
    this.documents = const [],
    this.pendingChanges,
    this.tradeNameAr,
    this.tradeNameEn,
    this.legalForm,
    this.registrationAuthority,
    this.registrationCountry,
    this.registrationCountryNames,
    this.registrationDate,
    this.representativeRole,
    this.country,
  });

  bool get isApproved => status == InstitutionStatus.approved;

  bool get isSuspended => status == InstitutionStatus.suspended;

  /// Approved or suspended: identity edits go to review instead of applying.
  bool get isIdentityLocked => isApproved || isSuspended;

  /// Documents can be removed only before approval (they are the evidence).
  bool get canDeleteDocuments => !isIdentityLocked;

  /// The value the owner last asked for (pending) or the live one.
  String? requested(String column, String? live) =>
      pendingChanges != null && pendingChanges!.fields.containsKey(column)
          ? pendingChanges!.fields[column]
          : live;

  /// The name guests see: the trade (brand) name when set, else the official one.
  String displayName(bool isArabic) {
    final trades = isArabic ? [tradeNameAr, tradeNameEn] : [tradeNameEn, tradeNameAr];
    for (final name in trades) {
      if ((name ?? '').isNotEmpty) return name!;
    }
    return officialName(isArabic);
  }

  /// The official (registered) name.
  String officialName(bool isArabic) => (!isArabic && (nameEn ?? '').isNotEmpty) ? nameEn! : nameAr;

  @override
  List<Object?> get props => [
        id,
        status,
        nameAr,
        nameEn,
        sector,
        contactPerson,
        contactPhone,
        registrationNumber,
        logoUrl,
        rejectionReason,
        discountPercent,
        invitationCredits,
        taxNumber,
        website,
        officialEmail,
        governorate,
        address,
        description,
        suspensionReason,
        declarationAccepted,
        verification,
        documents,
        pendingChanges,
        tradeNameAr,
        tradeNameEn,
        legalForm,
        registrationAuthority,
        registrationCountry,
        registrationCountryNames,
        registrationDate,
        representativeRole,
        country,
      ];
}

/// An accepted membership of the logged-in client in someone's institution.
class InstitutionMembershipEntity extends Equatable {
  final int membershipId;
  final int institutionId;
  final String institutionName;
  final InstitutionStatus? institutionStatus;
  final int? ownerClientId;

  /// manager | door_staff | viewer
  final String role;

  const InstitutionMembershipEntity({
    required this.membershipId,
    required this.institutionId,
    required this.institutionName,
    this.institutionStatus,
    this.ownerClientId,
    required this.role,
  });

  bool get isApproved => institutionStatus == InstitutionStatus.approved;

  @override
  List<Object?> get props =>
      [membershipId, institutionId, institutionName, institutionStatus, ownerClientId, role];
}

/// A team member as the owner sees it.
class InstitutionMemberEntity extends Equatable {
  final int id;
  final String phone;
  final String role;
  final String? name;

  /// invited | active
  final String status;
  final String? invitedAt;
  final String? acceptedAt;

  const InstitutionMemberEntity({
    required this.id,
    required this.phone,
    required this.role,
    this.name,
    this.status = 'invited',
    this.invitedAt,
    this.acceptedAt,
  });

  bool get isActive => status == 'active';

  @override
  List<Object?> get props => [id, phone, role, name, status, invitedAt, acceptedAt];
}

/// An invitation to join another institution's team.
class PendingInviteEntity extends Equatable {
  final int id;
  final String role;
  final int? institutionId;
  final String institutionName;
  final String? invitedAt;

  const PendingInviteEntity({
    required this.id,
    required this.role,
    this.institutionId,
    required this.institutionName,
    this.invitedAt,
  });

  @override
  List<Object?> get props => [id, role, institutionId, institutionName, invitedAt];
}
