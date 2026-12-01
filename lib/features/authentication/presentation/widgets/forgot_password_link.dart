part of 'login_form_card.dart';

class _ForgotPasswordLink extends StatelessWidget {
  final VoidCallback? onSuccess;

  const _ForgotPasswordLink({this.onSuccess});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: AppTextButton(
        text: t.translate('auth_forgot_password'),
        size: ButtonSize.small,
        onPressed: () => _navigateToForgotPassword(context, t),
      ),
    );
  }

  void _navigateToForgotPassword(BuildContext context, AppLocalizations t) {
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: '/r/forgot-password'),
        builder: (_) => ForgotPasswordScreen(
          onBack: () => Navigator.pop(context),
          onSuccess: () {
            AppSnackBar.showSuccess(
              context,
              message: t.translate('auth_password_changed'),
            );
          },
        ),
      ),
    );
  }
}

class _LoginButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _LoginButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return PrimaryButton(
          text: t.translate('auth_sign_in'),
          onPressed: onPressed,
          isLoading: isLoading,
        );
      },
    );
  }
}
