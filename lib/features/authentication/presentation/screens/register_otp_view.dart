part of 'register_screen.dart';

/// How the code dialog is drawn.
extension _RegisterOtpView on _OtpVerificationDialogState {
  Widget _buildView(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthOtpVerified || state is AuthAuthenticated) {
          AppSnackBar.showSuccess(
            context,
            message: t.translate('auth_account_verified'),
          );
          widget.onVerified();
        } else if (state is AuthOtpSent) {
          AppSnackBar.showSuccess(
            context,
            message: t.translate('auth_new_code_sent'),
          );
        } else if (state is AuthError) {
          AppSnackBar.showError(context, message: state.message);
        }
      },
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: EdgeInsets.symmetric(horizontal: context.dynamicWidth(0.06)),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(context.dynamicWidth(0.06)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header icon
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.sms_outlined, size: 32, color: AppColors.primaryColor),
              ),
              SizedBox(height: context.dynamicHeight(0.02)),

              // Title
              Text(
                t.translate('auth_enter_code'),
                style: AppTextStyles.titleLarge.copyWith(
                  color: context.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: context.dynamicHeight(0.01)),

              // Subtitle with phone
              Text(
                t.translate('auth_code_sent_to'),
                style: AppTextStyles.bodySmall.copyWith(color: context.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    widget.phone,
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(height: context.dynamicHeight(0.025)),

              // Pinput
              Directionality(
                textDirection: TextDirection.ltr,
                child: Pinput(
                  length: 6,
                  controller: _pinController,
                  focusNode: _focusNode,
                  defaultPinTheme: PinTheme(
                    width: 44,
                    height: 52,
                    textStyle: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.textPrimary,
                    ),
                    decoration: BoxDecoration(
                      color: context.themeSurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: context.borderColor, width: 1.5),
                    ),
                  ),
                  focusedPinTheme: PinTheme(
                    width: 44,
                    height: 52,
                    textStyle: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.textPrimary,
                    ),
                    decoration: BoxDecoration(
                      color: context.themeSurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primaryColor, width: 2),
                    ),
                  ),
                  submittedPinTheme: PinTheme(
                    width: 44,
                    height: 52,
                    textStyle: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: context.textPrimary,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primaryColor, width: 1.5),
                    ),
                  ),
                  showCursor: true,
                  keyboardType: TextInputType.number,
                  hapticFeedbackType: HapticFeedbackType.lightImpact,
                  closeKeyboardWhenCompleted: true,
                  onCompleted: (_) => _verifyOtp(),
                  onChanged: (_) => _change(() {}),
                ),
              ),
              SizedBox(height: context.dynamicHeight(0.025)),

              // Verify button
              BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  final isLoading = state is AuthLoading;
                  final canVerify = _pinController.text.length == 6 && !isLoading;
                  return SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      text: t.translate('auth_verify'),
                      onPressed: canVerify ? _verifyOtp : null,
                      isLoading: isLoading,
                      isDisabled: !canVerify,
                    ),
                  );
                },
              ),
              SizedBox(height: context.dynamicHeight(0.015)),

              // Resend section
              if (_canResend)
                AppTextButton(
                  text: t.translate('auth_resend_code'),
                  onPressed: _resendOtp,
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.timer_outlined, size: 16, color: context.iconDefault),
                    const SizedBox(width: 4),
                    Text(
                      isArabic
                          ? 'إعادة الإرسال بعد $_resendSeconds ثانية'
                          : 'Resend in $_resendSeconds seconds',
                      style: AppTextStyles.caption.copyWith(color: context.textSecondary),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
