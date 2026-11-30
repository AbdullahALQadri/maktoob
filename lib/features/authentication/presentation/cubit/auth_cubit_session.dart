part of 'auth_cubit.dart';

/// Signing in and finding the signed-in client again when the app opens.
extension AuthCubitSession on AuthCubit {
  Future<void> _loginImpl({
    required String login,
    required String password,
  }) async {
    _emit(const AuthLoading());

    final result = await authRepository.login(
      login: login,
      password: password,
    );

    result.fold(
      (failure) {
        _emit(AuthError(failure.message ?? 'Login failed'));
      },
      (user) {
        // Check if account is verified
        if (!user.isVerified) {
          _emit(AuthUnverified(user: user, phone: login));
        } else {
          _emit(AuthAuthenticated(user));
          _pushCurrentFcmToken();
        }
      },
    );
  }
}
