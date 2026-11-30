import 'package:equatable/equatable.dart';

part 'institution_record_entity.dart';
part 'institution_overview_entity.dart';

/// Approval status of an institution account.
enum InstitutionStatus {
  pending,
  approved,
  rejected,

  /// Approved before, then switched off by Maktoob staff.
  suspended;

  static InstitutionStatus? fromString(String? value) {
    switch (value) {
      case 'pending':
        return InstitutionStatus.pending;
      case 'approved':
        return InstitutionStatus.approved;
      case 'rejected':
        return InstitutionStatus.rejected;
      case 'suspended':
        return InstitutionStatus.suspended;
      default:
        return null;
    }
  }

  String get labelKey => 'institution_status_$name';
}

/// Verification document types accepted by the backend.
const List<String> kInstitutionDocumentTypes = [
  'registration_certificate',
  'tax_certificate',
  'authorization_letter',
  'other',
];

/// A private verification document (only the owner and staff can open it).
class InstitutionDocumentEntity extends Equatable {
  final int id;
  final String type;
  final String originalName;
  final int size;
  final String? uploadedAt;

  const InstitutionDocumentEntity({
    required this.id,
    required this.type,
    required this.originalName,
    this.size = 0,
    this.uploadedAt,
  });

  @override
  List<Object?> get props => [id, type, originalName, size, uploadedAt];
}

/// What the review needs, as reported by the backend (KYB).
class InstitutionVerification extends Equatable {
  final bool name;
  final bool sector;
  final bool logo;
  final bool registrationDocument;
  final bool declaration;

  /// Legal form, registration number and the country of registration.
  final bool legalDetails;

  /// The account owner's identity is verified (the person acting for it).
  final bool representativeIdentity;

  /// Their role is stated, with an authorization letter when acting by mandate.
  final bool authorization;

  const InstitutionVerification({
    this.name = false,
    this.sector = false,
    this.logo = false,
    this.registrationDocument = false,
    this.declaration = false,
    this.legalDetails = false,
    this.representativeIdentity = false,
    this.authorization = false,
  });

  /// Required items (the logo is recommended, not required).
  bool get isComplete =>
      name && sector && legalDetails && registrationDocument && representativeIdentity && authorization && declaration;

  @override
  List<Object?> get props =>
      [name, sector, logo, registrationDocument, declaration, legalDetails, representativeIdentity, authorization];
}

/// Legal forms accepted by the backend (`Institution::LEGAL_FORMS`).
const List<String> kInstitutionLegalForms = [
  'sole_proprietorship',
  'general_partnership',
  'limited_partnership',
  'private_limited_company',
  'public_limited_company',
  'non_profit_company',
  'association',
  'foreign_ngo',
  'cooperative',
  'government',
  'other',
];

/// Who the account owner is for the organization (`Institution::REPRESENTATIVE_ROLES`):
/// named on the certificate (owner / director) or acting by an authorization letter.
const List<String> kInstitutionRepresentativeRoles = ['owner', 'director', 'authorized'];

/// Identity edits on an approved institution, held until staff review them.
class InstitutionPendingChanges extends Equatable {
  /// Column → requested value (name_ar, name_en, sector, registration_number,
  /// tax_number, website).
  final Map<String, String?> fields;
  final String? logoUrl;
  final String? submittedAt;

  const InstitutionPendingChanges({this.fields = const {}, this.logoUrl, this.submittedAt});

  @override
  List<Object?> get props => [fields, logoUrl, submittedAt];
}
