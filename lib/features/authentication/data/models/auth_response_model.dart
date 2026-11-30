import 'package:equatable/equatable.dart';

import '../../../identity/data/models/identity_models.dart';
import '../../../identity/domain/entities/identity_entities.dart';
import '../../../institution/data/models/institution_models.dart';
import '../../../institution/domain/entities/institution_entity.dart';
import '../../domain/entities/user_entity.dart';

part 'scanner_user_model.dart';

/// Base response model for API authentication responses
class AuthResponseModel extends Equatable {
  final bool success;
  final String message;
  final String? token;
  final dynamic data;

  const AuthResponseModel({
    required this.success,
    required this.message,
    this.token,
    this.data,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final token = json['token'] ?? json['data']?['token'];
    // Infer success when the API doesn't return a 'success' field:
    // - has a token (login/verify), OR
    // - has a client/user object (register/update)
    final inferredSuccess = token != null ||
        json.containsKey('client') ||
        json.containsKey('user');
    return AuthResponseModel(
      success: json['success'] ?? inferredSuccess,
      message: json['message'] ?? '',
      token: token,
      data: json['data'] ?? json,
    );
  }

  @override
  List<Object?> get props => [success, message, token, data];
}

/// Client user model
class ClientModel extends Equatable {
  final int id;
  final String name;
  final String? email;
  final String phone;
  final String? avatar;
  final String? companyName;
  final bool isVerified;
  final String? locale;
  final String accountType;
  final InstitutionStatus? institutionStatus;
  final InstitutionModel? institution;
  final List<InstitutionMembershipModel> memberships;
  final bool mustChangePassword;
  final bool mustAcceptTerms;
  final IdentityStateEntity? identity;

  /// The raw `identity` block, kept so a cached user round-trips through toJson.
  final Map<String, dynamic>? identityJson;

  const ClientModel({
    required this.id,
    required this.name,
    this.email,
    required this.phone,
    this.avatar,
    this.companyName,
    this.isVerified = false,
    this.locale,
    this.accountType = 'individual',
    this.institutionStatus,
    this.institution,
    this.memberships = const [],
    this.mustChangePassword = false,
    this.mustAcceptTerms = false,
    this.identity,
    this.identityJson,
  });

  /// The auth user, including the institution payload.
  UserEntity toEntity() => UserEntity(
        id: id,
        name: name,
        email: email ?? '',
        phone: phone,
        avatar: avatar,
        companyName: companyName,
        isVerified: isVerified,
        locale: locale,
        userType: UserType.fromString(accountType),
        institutionStatus: institutionStatus,
        institution: institution,
        memberships: memberships,
        mustChangePassword: mustChangePassword,
        mustAcceptTerms: mustAcceptTerms,
        identity: identity,
      );

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    final institution = InstitutionModel.tryParse(json['institution']);
    final identityJson = json['identity'] is Map ? Map<String, dynamic>.from(json['identity']) : null;
    return ClientModel(
      identity: IdentityStateModel.tryParse(identityJson),
      identityJson: identityJson,
      accountType: json['account_type']?.toString() ?? json['user_type']?.toString() ?? 'individual',
      institutionStatus: InstitutionStatus.fromString(json['institution_status']?.toString()) ??
          institution?.status,
      institution: institution,
      memberships: InstitutionMembershipModel.listFrom(json['institution_memberships']),
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'],
      phone: json['phone'] ?? '',
      avatar: _avatarUrl(json),
      companyName: json['company_name'],
      isVerified: json['is_verified'] == true || json['is_verified'] == 1,
      locale: json['locale'],
      mustChangePassword: json['must_change_password'] == true || json['must_change_password'] == 1,
      mustAcceptTerms: json['legal'] is Map && json['legal']['acceptance_required'] == true,
    );
  }

  /// Loadable photo URL. The backend sends `avatar_url` (absolute); the raw
  /// `avatar` column is a storage path, so it is only used when it's a URL.
  static String? _avatarUrl(Map<String, dynamic> json) {
    final url = json['avatar_url']?.toString();
    if (url != null && url.isNotEmpty) return url;
    final raw = json['avatar']?.toString();
    return (raw != null && raw.startsWith('http')) ? raw : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'avatar_url': avatar,
      'account_type': accountType,
      'company_name': companyName,
      'is_verified': isVerified,
      'locale': locale,
      if (identityJson != null) 'identity': identityJson,
    };
  }

  @override
  List<Object?> get props => [id, name, email, phone, avatar, companyName, isVerified, locale, identity];
}

/// Guest user model (OTP-based authentication)
class GuestUserModel extends Equatable {
  final int id;
  final String? name;
  final String phone;
  final String? email;
  final String? gender;
  final String? locale;

  const GuestUserModel({
    required this.id,
    this.name,
    required this.phone,
    this.email,
    this.gender,
    this.locale,
  });

  factory GuestUserModel.fromJson(Map<String, dynamic> json) {
    return GuestUserModel(
      id: json['id'] ?? 0,
      name: json['name'],
      phone: json['phone'] ?? '',
      email: json['email'],
      gender: json['gender'],
      locale: json['locale'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'gender': gender,
      'locale': locale,
    };
  }

  @override
  List<Object?> get props => [id, name, phone, email, gender, locale];
}
