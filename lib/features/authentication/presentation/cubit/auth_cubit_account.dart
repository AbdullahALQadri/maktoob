part of 'auth_cubit.dart';

/// Codes, passwords, the profile and leaving: the account side of the cubit.
extension AuthCubitAccount on AuthCubit {
  /// Retries the profile fetch until it succeeds (or the session is invalid).
  void _scheduleProfileRetry() {
    _retryTimer?.cancel();
    _retryTimer = Timer(const Duration(seconds: 15), () async {
      if (isClosed) return;
      final result = await authRepository.getProfile();
      if (isClosed) return;
      result.fold(
        (failure) {
          if (failure is AuthenticationFailure) {
            _emit(const AuthUnauthenticated());
          } else {
            _scheduleProfileRetry();
          }
        },
        (user) {
          _emit(AuthAuthenticated(user));
          _pushCurrentFcmToken();
        },
      );
    });
  }

  Future<void> _registerImpl({
    required String name,
    String? email,
    required String phone,
    required String password,
    required String userType,
    String? governorate,
    String? location,
    Map<String, dynamic>? institutionFields,
    String? logoPath,
  }) async {
    _emit(const AuthLoading());

    final result = await authRepository.register(
      name: name,
      email: email ?? '',
      phone: phone,
      password: password,
      userType: userType,
      governorate: governorate,
      location: location,
      institutionFields: institutionFields,
      logoPath: logoPath,
    );

    result.fold(
      (failure) {
        _emit(AuthError(failure.message ?? 'Registration failed'));
      },
      (user) {
        _emit(AuthRegistered(user: user, message: 'Registration successful!'));
      },
    );
  }

  Future<void> _verifyOtpImpl({
    required String login,
    required String otp,
    bool loginAfterVerify = false,
  }) async {
    _emit(const AuthLoading());

    final result = await authRepository.verifyOtp(login: login, otp: otp);

    result.fold(
      (failure) =>
          _emit(AuthError(failure.message ?? 'OTP verification failed')),
      (user) {
        if (loginAfterVerify) {
          // After verification, user should be authenticated
          _emit(AuthAuthenticated(user));
          _pushCurrentFcmToken();
        } else {
          _emit(AuthOtpVerified(user));
        }
      },
    );
  }

  Future<void> _forgotPasswordImpl({required String login}) async {
    _emit(const AuthLoading());

    final result = await authRepository.forgotPassword(login: login);

    result.fold(
      (failure) => _emit(AuthError(failure.message ?? 'Failed to send OTP')),
      (_) => _emit(const AuthOtpSent(message: 'OTP sent successfully')),
    );
  }

  Future<void> _resendOtpImpl({
    required String login,
    String? purpose,
  }) async {
    _emit(const AuthLoading());

    final result =
        await authRepository.resendOtp(login: login, purpose: purpose);

    result.fold(
      (failure) => _emit(AuthError(failure.message ?? 'Failed to resend OTP')),
      (_) => _emit(const AuthOtpSent(message: 'OTP resent successfully')),
    );
  }

  Future<void> _resetPasswordImpl({
    required String login,
    required String code,
    required String newPassword,
  }) async {
    _emit(const AuthLoading());

    final result = await authRepository.resetPassword(
      login: login,
      code: code,
      newPassword: newPassword,
    );

    result.fold(
      (failure) =>
          _emit(AuthError(failure.message ?? 'Failed to reset password')),
      (_) => _emit(
          const AuthPasswordChanged(message: 'Password reset successfully')),
    );
  }

  Future<void> _changePasswordImpl({
    required String currentPassword,
    required String newPassword,
  }) async {
    _emit(const AuthLoading());

    final result = await authRepository.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );

    result.fold(
      (failure) =>
          _emit(AuthError(failure.message ?? 'Failed to change password')),
      (_) => _emit(
          const AuthPasswordChanged(message: 'Password changed successfully')),
    );
  }

  Future<void> _acceptLegalImpl() async {
    _emit(const AuthLoading());
    final accepted = await authRepository.acceptLegal();
    if (accepted.isLeft()) {
      accepted.fold((f) => _emit(AuthError(f.message ?? 'Failed to record acceptance')), (_) {});
      return;
    }
    final profile = await authRepository.getProfile();
    profile.fold(
      (f) => _emit(AuthError(f.message ?? 'Failed to load profile')),
      (user) => _emit(AuthAuthenticated(user)),
    );
  }

  Future<void> _updateProfileImpl({
    String? name,
    String? email,
    String? phone,
    String? companyName,
  }) async {
    _emit(const AuthLoading());

    final result = await authRepository.updateProfile(
      name: name,
      email: email,
      phone: phone,
      companyName: companyName,
    );

    result.fold(
      (failure) =>
          _emit(AuthError(failure.message ?? 'Failed to update profile')),
      (user) => _emit(AuthProfileUpdated(user)),
    );
  }

  Future<void> _deleteAccountImpl() async {
    _emit(const AuthLoading());

    final result = await authRepository.deleteAccount();

    result.fold(
      (failure) =>
          _emit(AuthError(failure.message ?? 'Failed to delete account')),
      (_) => _emit(const AuthAccountDeleted()),
    );
  }

  Future<void> _checkAuthStatusImpl() async {
    final isLoggedIn = await authRepository.isLoggedIn();

    if (isLoggedIn) {
      // Try to get user profile
      final result = await authRepository.getProfile();
      result.fold(
        (failure) {
          if (failure is AuthenticationFailure) {
            // 401/403: the token is no longer valid.
            _emit(const AuthUnauthenticated());
          } else {
            // Offline, timeout or a server hiccup: keep the stored token and
            // open the app; the profile is re-fetched once we are back online.
            dev.log('Profile fetch failed, staying signed in: ${failure.message}',
                name: 'AuthCubit');
            _emit(const AuthAuthenticated(UserEntity(
              id: 0,
              name: '',
              email: '',
              isVerified: true,
            )));
            _scheduleProfileRetry();
          }
        },
        (user) {
          _emit(AuthAuthenticated(user));
          _pushCurrentFcmToken();
        },
      );
    } else {
      _emit(const AuthUnauthenticated());
    }
  }
}
