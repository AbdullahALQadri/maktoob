import 'dart:async';
import 'dart:developer' as dev;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/services/fcm_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

part 'auth_cubit_account.dart';
part 'auth_cubit_session.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;
  final FcmService? fcmService;
  StreamSubscription<String>? _tokenSub;
  StreamSubscription<Map<String, dynamic>>? _pushSub;
  String? _pendingFcmToken; // most recent token captured before user was authenticated

  AuthCubit({required this.authRepository, this.fcmService})
      : super(const AuthInitial()) {
    _tokenSub = fcmService?.tokenStream.listen((t) {
      _pendingFcmToken = t;
      _registerFcmToken(t);
    });
    // institution.approved / institution.rejected → re-fetch the profile.
    _pushSub = fcmService?.messageStream.listen((data) => onPushType(data['type']?.toString()));
  }

  Future<void> _registerFcmToken(String token) async {
    // Only register if the user is authenticated — calling /auth/fcm-token
    // unauthenticated would 401. Keep the token in [_pendingFcmToken] so we
    // can register it as soon as login completes.
    if (state is! AuthAuthenticated) return;
    final result = await authRepository.updateFcmToken(token);
    result.fold(
      (f) => dev.log('FCM token register failed: ${f.message}', name: 'AuthCubit'),
      (_) => dev.log('FCM token registered', name: 'AuthCubit'),
    );
  }

  @override
  Future<void> close() {
    _retryTimer?.cancel();
    _tokenSub?.cancel();
    _pushSub?.cancel();
    return super.close();
  }

  /// Check if user is already logged in
  Future<void> checkAuthStatus() => _checkAuthStatusImpl();

  Timer? _retryTimer;

  /// Re-fetch `GET /auth/profile` silently (institution approval status,
  /// memberships). Emits [AuthAuthenticated] with the fresh user; the
  /// AuthWrapper then swaps the waiting screen for the app once approved.
  Future<void> refreshProfile() async {
    final result = await authRepository.getProfile();
    result.fold(
      (f) => dev.log('Profile refresh failed: ${f.message}', name: 'AuthCubit'),
      (user) => emit(AuthAuthenticated(user)),
    );
  }

  /// Push types that change the account's institution status.
  static const institutionPushTypes = {
    'institution.approved',
    'institution.rejected',
    'institution.suspended',
    'institution.reinstated',
    'institution.changes_approved',
    'institution.changes_rejected',
  };

  /// Push types that change the account's identity verification (KYC).
  static const identityPushTypes = {
    'identity.approved',
    'identity.rejected',
    'identity.required',
  };

  /// Called by the FCM handler for every push; refreshes on institution and
  /// identity ones (the push body is never trusted: the profile is re-fetched).
  Future<void> onPushType(String? type) async {
    if (type != null &&
        (institutionPushTypes.contains(type) || identityPushTypes.contains(type)) &&
        state is AuthAuthenticated) {
      await refreshProfile();
    }
  }

  /// Login with email/phone and password
  Future<void> login({
    required String login,
    required String password,
  }) => _loginImpl(login: login, password: password);

  Future<void> _pushCurrentFcmToken() async {
    if (fcmService == null) return;
    // Prefer the cached token captured before login (handles token-rotation-before-auth case).
    final token = _pendingFcmToken ?? await fcmService!.getToken();
    if (token != null) await _registerFcmToken(token);
  }

  /// Register new user
  /// Normal user: name, phone, password
  /// Institution: name, email, phone, governorate, location, password
  Future<void> register({
    required String name,
    String? email,
    required String phone,
    required String password,
    required String userType,
    String? governorate,
    String? location,
    Map<String, dynamic>? institutionFields,
    String? logoPath,
  }) => _registerImpl(name: name, email: email, phone: phone, password: password, userType: userType, governorate: governorate, location: location, institutionFields: institutionFields, logoPath: logoPath);

  /// Logout current user
  Future<void> logout() async {
    emit(const AuthLoading());

    // Best-effort: unregister this device's FCM token before logging out
    // so the user stops receiving push notifications meant for this account.
    try {
      await authRepository.updateFcmToken('');
    } catch (_) {
      // Non-fatal — proceed with logout
    }

    await authRepository.logout();
    _pendingFcmToken = null;
    emit(const AuthUnauthenticated());
  }

  /// Force unauthenticated state without a server call.
  /// Called by AuthInterceptor when a token refresh fails mid-session.
  void forceLogout() {
    if (state is! AuthUnauthenticated) {
      emit(const AuthUnauthenticated());
    }
  }

  /// Verify OTP code
  /// If [loginAfterVerify] is true, emit AuthAuthenticated after successful verification
  Future<void> verifyOtp({
    required String login,
    required String otp,
    bool loginAfterVerify = false,
  }) => _verifyOtpImpl(login: login, otp: otp, loginAfterVerify: loginAfterVerify);

  /// Send forgot password OTP
  Future<void> forgotPassword({required String login}) => _forgotPasswordImpl(login: login);

  /// Resend OTP code
  Future<void> resendOtp({
    required String login,
    String? purpose,
  }) => _resendOtpImpl(login: login, purpose: purpose);

  /// Reset password with OTP code
  Future<void> resetPassword({
    required String login,
    required String code,
    required String newPassword,
  }) => _resetPasswordImpl(login: login, code: code, newPassword: newPassword);

  /// Change password (authenticated user)
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _changePasswordImpl(currentPassword: currentPassword, newPassword: newPassword);

  /// Accept the Terms / Privacy version in force, then reload the profile
  /// so the AuthWrapper drops the acceptance screen.
  Future<void> acceptLegal() => _acceptLegalImpl();

  /// Update user profile
  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? companyName,
  }) => _updateProfileImpl(name: name, email: email, phone: phone, companyName: companyName);

  /// Adopt a user returned by a profile edit (name, photo) so every screen
  /// reading [AuthAuthenticated] updates without a re-fetch. No-op when
  /// signed out.
  void syncUser(UserEntity user) {
    if (state is AuthAuthenticated) emit(AuthAuthenticated(user));
  }

  /// Update FCM token (silent — no state change on failure)
  Future<void> updateFcmToken(String fcmToken) async {
    await authRepository.updateFcmToken(fcmToken);
  }

  /// Delete user account
  Future<void> deleteAccount() => _deleteAccountImpl();

  /// Reset to unauthenticated (clear error state)
  void resetState() {
    emit(const AuthUnauthenticated());
  }

  /// Lets the parts of this cubit kept in other files publish a state.
  void _emit(AuthState next) => emit(next);
}
