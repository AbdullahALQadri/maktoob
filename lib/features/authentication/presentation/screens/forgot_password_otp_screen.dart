import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../core/core.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/widgets.dart';

/// OTP verification screen for forgot password flow.
class ForgotPasswordOtpScreen extends StatefulWidget {
  final String phone;
  final VoidCallback onBack;
  final ValueChanged<String> onVerified;

  const ForgotPasswordOtpScreen({super.key, required this.phone, required this.onBack, required this.onVerified});

  @override
  State<ForgotPasswordOtpScreen> createState() => _ForgotPasswordOtpScreenState();
}

class _ForgotPasswordOtpScreenState extends State<ForgotPasswordOtpScreen> {
  final _pinController = TextEditingController();
  final _focusNode = FocusNode();

  void _verifyOtp() {
    if (_pinController.text.length == 6) {
      context.read<AuthCubit>().verifyOtp(login: widget.phone, otp: _pinController.text);
    }
  }

  void _resendOtp() {
    context.read<AuthCubit>().resendOtp(login: widget.phone, purpose: 'forgot_password');
    _pinController.clear();
  }

  @override
  void dispose() {
    _pinController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthOtpVerified) {
          widget.onVerified(_pinController.text);
        } else if (state is AuthOtpSent) {
          AppSnackBar.showSuccess(context, message: t.translate('auth_new_code_sent'));
        } else if (state is AuthError) {
          AppSnackBar.showError(context, message: state.message);
        }
      },
      child: AuthFrame(
        title: t.translate('auth_enter_code'),
        subtitle: t.translate('auth_code_sent_to'),
        onBack: widget.onBack,
        children: [
          Center(child: PhoneBadge(phone: widget.phone)),
          const SizedBox(height: 20),
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) => OtpCard(
              pinController: _pinController,
              focusNode: _focusNode,
              isVerifying: state is AuthLoading,
              onVerify: _verifyOtp,
              onResend: _resendOtp,
              onChanged: () => setState(() {}),
            ),
          ),
        ],
      ),
    );
  }
}
