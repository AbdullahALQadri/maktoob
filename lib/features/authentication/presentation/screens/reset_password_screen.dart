import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../core/core.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/widgets.dart';

/// Reset password screen - set new password.
class ResetPasswordScreen extends StatefulWidget {
  final String phone;
  final String code;
  final VoidCallback onBack;
  final VoidCallback onSuccess;

  const ResetPasswordScreen({
    super.key,
    required this.phone,
    required this.code,
    required this.onBack,
    required this.onSuccess,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleResetPassword() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthCubit>().resetPassword(
        login: widget.phone,
        code: widget.code,
        newPassword: _passwordController.text,
      );
    }
  }

  void _showSuccessDialog() {
    final t = AppLocalizations.of(context)!;
    AppDialog.showSuccess(
      context,
      title: t.translate('auth_success'),
      message: t.translate('auth_password_changed_msg'),
      buttonText: t.translate('auth_login'),
      onPressed: widget.onSuccess,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthPasswordChanged) {
          _showSuccessDialog();
        } else if (state is AuthError) {
          AppSnackBar.showError(context, message: state.message);
        }
      },
      child: AuthFrame(
        title: t.translate('auth_create_new_password'),
        subtitle: t.translate('auth_new_password_subtitle'),
        onBack: widget.onBack,
        children: [
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) => ResetPasswordFormCard(
              formKey: _formKey,
              passwordController: _passwordController,
              confirmPasswordController: _confirmPasswordController,
              isLoading: state is AuthLoading,
              onSubmit: _handleResetPassword,
            ),
          ),
        ],
      ),
    );
  }
}
