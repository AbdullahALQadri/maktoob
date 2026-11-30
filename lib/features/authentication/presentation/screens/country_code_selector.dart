part of 'register_screen.dart';

class _CountryCodeSelector extends StatelessWidget {
  final String selectedCode;
  final bool isFixed;
  final ValueChanged<String> onChanged;

  const _CountryCodeSelector({
    required this.selectedCode,
    required this.isFixed,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final country = CountryCode.findByCode(selectedCode);

    return Container(
      decoration: BoxDecoration(
        color: context.themeSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
      ),
      child: isFixed
          ? Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.dynamicWidth(0.029),
                vertical: context.dynamicHeight(0.016),
              ),
              child: Row(
                children: [
                  Text(country.flag, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 6),
                  Text(
                    country.code,
                    style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            )
          : DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedCode,
                padding: EdgeInsets.symmetric(horizontal: context.dynamicWidth(0.029)),
                icon: Icon(Icons.arrow_drop_down, color: context.iconSecondary),
                items: CountryCode.all.map((c) {
                  return DropdownMenuItem(
                    value: c.code,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(c.flag, style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 6),
                        Text(c.code, style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) => onChanged(value!),
              ),
            ),
    );
  }
}

class _RegisterButton extends StatelessWidget {
  final VoidCallback onRegister;

  const _RegisterButton({required this.onRegister});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return PrimaryButton(
          text: AppLocalizations.of(context)!.translate('auth_create_account'),
          onPressed: isLoading ? null : onRegister,
          isLoading: isLoading,
        );
      },
    );
  }
}

/// Required "I agree to the Terms and Conditions and the Privacy Policy"
/// box. Its validator blocks the form, so register only runs once ticked
/// (the data source then sends `terms_accepted: true`).
class _LegalConsent extends StatefulWidget {
  const _LegalConsent();

  @override
  State<_LegalConsent> createState() => _LegalConsentState();
}

class _LegalConsentState extends State<_LegalConsent> {
  bool _agreed = false;

  String get _lang => Localizations.localeOf(context).languageCode == 'en' ? 'en' : 'ar';

  late final TapGestureRecognizer _terms = TapGestureRecognizer()
    ..onTap = () => LegalLinks.open(LegalLinks.termsOfService, lang: _lang);
  late final TapGestureRecognizer _privacy = TapGestureRecognizer()
    ..onTap = () => LegalLinks.open(LegalLinks.privacyPolicy, lang: _lang);

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final link = AppTextStyles.bodySmall.copyWith(
      color: AppColors.primaryDark,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
    );
    return FormField<bool>(
      key: const Key('register_terms_consent'),
      initialValue: _agreed,
      validator: (_) => _agreed ? null : t.translate('auth_terms_required'),
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Checkbox(
                key: const Key('register_terms_checkbox'),
                value: _agreed,
                onChanged: (v) {
                  setState(() => _agreed = v ?? false);
                  field.didChange(_agreed);
                },
              ),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: AppTextStyles.bodySmall,
                    children: [
                      TextSpan(text: t.translate('auth_terms_checkbox_prefix')),
                      TextSpan(text: t.translate('legal_terms'), style: link, recognizer: _terms),
                      TextSpan(text: t.translate('auth_terms_and')),
                      TextSpan(text: t.translate('legal_privacy'), style: link, recognizer: _privacy),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (field.hasError)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
              child: Text(field.errorText!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.red500)),
            ),
        ],
      ),
    );
  }
}

class _LoginLink extends StatelessWidget {
  final VoidCallback? onLoginTap;

  const _LoginLink({this.onLoginTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          t.translate('auth_has_account'),
          style: AppTextStyles.bodyMedium.copyWith(color: Colors.white.withValues(alpha: 0.95)),
        ),
        GestureDetector(
          onTap: onLoginTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.borderColor),
            ),
            child: Text(
              t.translate('auth_login'),
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// OTP verification dialog shown after successful registration.
class _OtpVerificationDialog extends StatefulWidget {
  final String phone;
  final VoidCallback onVerified;
  final bool signInAfterVerify;

  const _OtpVerificationDialog({
    required this.phone,
    required this.onVerified,
    this.signInAfterVerify = false,
  });

  @override
  State<_OtpVerificationDialog> createState() => _OtpVerificationDialogState();
}
