import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';

/// "Send the payment", then "Continue" once it was sent: the app's one
/// primary button (the brand's colours, not green).
class PaymentSubmitButton extends StatelessWidget {
  final bool isUploading;
  final bool uploadSuccess;
  final bool canSubmit;
  final VoidCallback? onPressed;

  const PaymentSubmitButton({
    super.key,
    required this.isUploading,
    required this.uploadSuccess,
    required this.canSubmit,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      key: Key(uploadSuccess ? 'payment_continue' : 'payment_submit'),
      text: context.tr(uploadSuccess ? 'payment_continue' : 'payment_submit'),
      icon: uploadSuccess ? Icons.check : Icons.upload,
      isLoading: isUploading,
      onPressed: canSubmit && !isUploading ? onPressed : null,
    );
  }
}
