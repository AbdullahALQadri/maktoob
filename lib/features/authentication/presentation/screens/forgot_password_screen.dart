import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../core/core.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/widgets.dart';
import 'forgot_password_otp_screen.dart';
import 'reset_password_screen.dart';

/// Forgot password screen - enter phone number.
class ForgotPasswordScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback? onSuccess;

  const ForgotPasswordScreen({super.key, this.onBack, this.onSuccess});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  String _selectedCountryCode = '+970';

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String get _fullPhone {
    String phoneNumber = _phoneController.text.trim();
    if (phoneNumber.startsWith('0')) {
      phoneNumber = phoneNumber.substring(1);
    }
    return '$_selectedCountryCode$phoneNumber';
  }

  void _handleSendOtp() {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthCubit>().forgotPassword(login: _fullPhone);
    }
  }

  void _navigateToOtp() {
    final fullPhone = _fullPhone;
    Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: '/r/forgot-password-code'),
        builder: (_) => ForgotPasswordOtpScreen(
          phone: fullPhone,
          onBack: () => Navigator.pop(context),
          onVerified: (code) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                settings: const RouteSettings(name: '/r/reset-password'),
                builder: (_) => ResetPasswordScreen(
                  phone: fullPhone,
                  code: code,
                  onBack: () => Navigator.pop(context),
                  onSuccess: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                    widget.onSuccess?.call();
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthOtpSent) {
          _navigateToOtp();
        } else if (state is AuthError) {
          AppSnackBar.showError(context, message: state.message);
        }
      },
      child: AuthFrame(
        title: t.translate('auth_reset_password_title'),
        subtitle: t.translate('auth_reset_password_subtitle'),
        onBack: widget.onBack ?? () => Navigator.pop(context),
        children: [
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) => PhoneInputCard(
              formKey: _formKey,
              phoneController: _phoneController,
              selectedCountryCode: _selectedCountryCode,
              onCountryCodeChanged: (code) => setState(() => _selectedCountryCode = code),
              isLoading: state is AuthLoading,
              onSubmit: _handleSendOtp,
              submitButtonText: t.translate('auth_send_code'),
            ),
          ),
        ],
      ),
    );
  }
}
