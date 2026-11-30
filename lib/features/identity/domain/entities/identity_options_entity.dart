part of 'identity_entities.dart';

/// What the form needs (`GET /auth/identity` → `options`), with safe defaults.
class IdentityOptionsEntity extends Equatable {
  final List<IdentityOptionItem> documentTypes;
  final List<CountryOption> countries;
  final List<String> fourPartIdCountries;
  final List<String> checkDigitIdCountries;
  final int minimumAge;
  final int maxFileKb;

  const IdentityOptionsEntity({
    this.documentTypes = const [],
    this.countries = const [],
    this.fourPartIdCountries = const ['PS'],
    this.checkDigitIdCountries = const ['PS', 'IL'],
    this.minimumAge = 18,
    this.maxFileKb = 8192,
  });

  String countryName(String? code) {
    if (code == null) return '';
    for (final c in countries) {
      if (c.code == code) return c.name;
    }
    return code;
  }

  @override
  List<Object?> get props =>
      [documentTypes, countries, fourPartIdCountries, checkDigitIdCountries, minimumAge, maxFileKb];
}

/// `GET /auth/identity`.
class IdentityOverviewEntity extends Equatable {
  final IdentityStateEntity identity;
  final List<IdentitySubmissionEntity> submissions;
  final IdentityOptionsEntity options;

  const IdentityOverviewEntity({
    this.identity = const IdentityStateEntity(),
    this.submissions = const [],
    this.options = const IdentityOptionsEntity(),
  });

  IdentityOverviewEntity copyWith({IdentityStateEntity? identity, List<IdentitySubmissionEntity>? submissions}) =>
      IdentityOverviewEntity(
        identity: identity ?? this.identity,
        submissions: submissions ?? this.submissions,
        options: options,
      );

  @override
  List<Object?> get props => [identity, submissions, options];
}

/// Fields sent to `POST /auth/identity` (multipart).
class IdentitySubmissionInput extends Equatable {
  final String documentType;
  final String documentCountry;
  final String documentNumber;

  /// Y-m-d, optional (after today when given).
  final String? documentExpiresOn;
  final String firstNameAr;
  final String fatherNameAr;
  final String grandfatherNameAr;
  final String familyNameAr;
  final String givenNamesLatin;
  final String familyNameLatin;

  /// Y-m-d.
  final String birthDate;

  /// Local paths of the document photos / scans.
  final String frontPath;
  final String? backPath;

  const IdentitySubmissionInput({
    required this.documentType,
    required this.documentCountry,
    required this.documentNumber,
    this.documentExpiresOn,
    this.firstNameAr = '',
    this.fatherNameAr = '',
    this.grandfatherNameAr = '',
    this.familyNameAr = '',
    this.givenNamesLatin = '',
    this.familyNameLatin = '',
    required this.birthDate,
    required this.frontPath,
    this.backPath,
  });

  /// Text fields of the request (the files are added by the data source).
  Map<String, String> toFields() {
    final names = {
      'first_name_ar': firstNameAr,
      'father_name_ar': fatherNameAr,
      'grandfather_name_ar': grandfatherNameAr,
      'family_name_ar': familyNameAr,
      'given_names_latin': givenNamesLatin,
      'family_name_latin': familyNameLatin,
    };
    return {
      'document_type': documentType,
      'document_country': documentCountry,
      'document_number': documentNumber,
      if ((documentExpiresOn ?? '').isNotEmpty) 'document_expires_on': documentExpiresOn!,
      for (final e in names.entries)
        if (e.value.trim().isNotEmpty) e.key: e.value.trim(),
      'birth_date': birthDate,
      'declaration': '1',
    };
  }

  @override
  List<Object?> get props => [
        documentType,
        documentCountry,
        documentNumber,
        documentExpiresOn,
        firstNameAr,
        fatherNameAr,
        grandfatherNameAr,
        familyNameAr,
        givenNamesLatin,
        familyNameLatin,
        birthDate,
        frontPath,
        backPath,
      ];
}
