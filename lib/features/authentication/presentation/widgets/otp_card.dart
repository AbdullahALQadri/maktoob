import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';
import '../../../../core/widgets/inputs/otp_pin_field.dart';
import '../../../../core/widgets/inputs/resend_countdown.dart';

/// The code sent by SMS: six boxes, "Verify", then "Resend" after a
/// countdown. Flat on the page, as on the portal.
class OtpCard extends StatelessWidget {
  const OtpCard({
    super.key,
    required this.pinController,
    required this.focusNode,
    required this.isVerifying,
    required this.onVerify,
    required this.onResend,
    required this.onChanged,
  });

  final TextEditingController pinController;
  final FocusNode focusNode;
  final bool isVerifying;
  final VoidCallback onVerify;
  final VoidCallback onResend;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final complete = pinController.text.length == 6;
    return Column(
      children: [
        OtpPinField(
          controller: pinController,
          focusNode: focusNode,
          autofocus: true,
          onCompleted: (_) => onVerify(),
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          text: context.tr('auth_verify'),
          onPressed: complete && !isVerifying ? onVerify : null,
          isLoading: isVerifying,
          isDisabled: !complete,
        ),
        const SizedBox(height: 20),
        Text(context.tr('auth_no_code'), style: TextStyle(fontSize: 13, color: context.textSecondary)),
        const SizedBox(height: 4),
        ResendCountdown(onResend: onResend),
      ],
    );
  }
}
