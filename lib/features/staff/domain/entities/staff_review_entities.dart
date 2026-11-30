import 'package:equatable/equatable.dart';

/// An identity a client sent for verification. The document number never
/// reaches the phone: only its last four digits.
class StaffIdentity extends Equatable {
  const StaffIdentity({
    required this.id,
    required this.status,
    this.clientName,
    this.clientPhone,
    this.nameAr = '',
    this.nameLatin = '',
    this.documentType,
    this.documentCountry,
    this.documentLast4,
    this.birthDate,
    this.expiresOn,
    this.hasFront = false,
    this.hasBack = false,
    this.sameIdElsewhere = false,
    this.sameNameAccounts = 0,
    this.rejectionReason,
  });

  final int id;

  /// `pending`, `approved`, `rejected`, `cancelled` or `superseded`.
  final String status;
  final String? clientName;
  final String? clientPhone;

  /// The legal name as printed on the document.
  final String nameAr;
  final String nameLatin;
  final String? documentType;
  final String? documentCountry;
  final String? documentLast4;
  final String? birthDate;
  final String? expiresOn;
  final bool hasFront;
  final bool hasBack;

  /// The same document is on another account.
  final bool sameIdElsewhere;

  /// Other accounts with the same legal name (namesakes are common).
  final int sameNameAccounts;
  final String? rejectionReason;

  bool get isPending => status == 'pending';

  @override
  List<Object?> get props => [
        id,
        status,
        clientName,
        clientPhone,
        nameAr,
        nameLatin,
        documentType,
        documentCountry,
        documentLast4,
        birthDate,
        expiresOn,
        hasFront,
        hasBack,
        sameIdElsewhere,
        sameNameAccounts,
        rejectionReason,
      ];
}

class StaffDocument extends Equatable {
  const StaffDocument({required this.id, required this.name, this.type, this.mime});

  final int id;
  final String name;
  final String? type;
  final String? mime;

  /// A picture is shown in place; a PDF is handed to the phone's reader.
  bool get isImage => (mime ?? '').startsWith('image/');

  @override
  List<Object?> get props => [id, name, type, mime];
}

/// An institution asking to be approved, with what approval still needs.
class StaffInstitution extends Equatable {
  const StaffInstitution({
    required this.id,
    required this.status,
    this.nameAr,
    this.nameEn,
    this.tradeName,
    this.sector,
    this.ownerName,
    this.ownerPhone,
    this.legalForm,
    this.registrationNumber,
    this.registrationCountry,
    this.representativeRole,
    this.ownerIdentityStatus,
    this.checklist = const {},
    this.documents = const [],
    this.rejectionReason,
    this.suspensionReason,
    this.pendingChanges = const {},
    this.pendingLogo = false,
    this.discountPercent = 0,
    this.credits = 0,
    this.adminNotes,
    this.paymentMethods = const [],
  });

  final int id;
  final String status;
  final String? nameAr;
  final String? nameEn;
  final String? tradeName;
  final String? sector;
  final String? ownerName;
  final String? ownerPhone;
  final String? legalForm;
  final String? registrationNumber;
  final String? registrationCountry;
  final String? representativeRole;
  final String? ownerIdentityStatus;

  /// Requirement => met. Approval is refused while one is missing.
  final Map<String, bool> checklist;
  final List<StaffDocument> documents;
  final String? rejectionReason;
  final String? suspensionReason;

  /// Edits to an approved file waiting for review: field => new value.
  final Map<String, String> pendingChanges;
  final bool pendingLogo;

  /// The agreed discount on every price.
  final double discountPercent;

  /// Invitations bought in advance and not used yet.
  final int credits;
  final String? adminNotes;

  /// How a credit top-up can be paid, as the server names them.
  final List<String> paymentMethods;

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isSuspended => status == 'suspended';
  bool get hasPendingChanges => pendingChanges.isNotEmpty || pendingLogo;

  String get name => nameAr ?? nameEn ?? '#$id';

  @override
  List<Object?> get props => [
        id,
        status,
        nameAr,
        nameEn,
        tradeName,
        sector,
        ownerName,
        ownerPhone,
        legalForm,
        registrationNumber,
        registrationCountry,
        representativeRole,
        ownerIdentityStatus,
        checklist,
        documents,
        rejectionReason,
        suspensionReason,
        pendingChanges,
        pendingLogo,
        discountPercent,
        credits,
        adminNotes,
        paymentMethods,
      ];
}
