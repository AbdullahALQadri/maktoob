part of 'register_screen.dart';

/// The plain fields of the sign-up form.
extension _RegisterFields on _RegisterScreenState {
  Widget _buildNameField(AppLocalizations t) {
    return RegisterFormField(
      controller: _nameController,
      focusNode: _nameFocusNode,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) => _phoneFocusNode.requestFocus(),
      label: _selectedUserType == UserType.institution
          ? t.translate('auth_representative_full_name')
          : t.translate('auth_full_name'),
      // Must match the ID card: identity verification compares the two.
      hint: t.translate(
        _selectedUserType == UserType.institution ? 'auth_representative_name_hint' : 'auth_full_name_hint',
      ),
      prefixIcon: Icons.person_outline_rounded,
      validator: (value) {
        final error = PersonName.fullNameErrorKey(value);
        return error == null ? null : t.translate(error);
      },
    );
  }

  Widget _buildOrganizationNameField(AppLocalizations t) {
    return RegisterFormField(
      key: const Key('register_organization_name'),
      controller: _organizationNameController,
      textInputAction: TextInputAction.next,
      label: t.translate('auth_institution_name'),
      hint: t.translate('auth_institution_name_hint'),
      prefixIcon: Icons.business_rounded,
      validator: (value) {
        if (value == null || value.trim().isEmpty) return t.translate('auth_field_required');
        if (value.trim().length < 2) return t.translate('auth_min_2_chars');
        return null;
      },
    );
  }

  Widget _buildPhoneField(AppLocalizations t) {
    final country = CountryCode.findByCode(_selectedCountryCode);
    final maxLength = country.maxDigits + 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.translate('auth_phone_number'),
          style: AppTextStyles.labelSmall.copyWith(fontWeight: FontWeight.w600, color: context.textTertiary),
        ),
        SizedBox(height: context.dynamicHeight(0.006)),
        Row(
          children: [
            _CountryCodeSelector(
              selectedCode: _selectedCountryCode,
              isFixed: _selectedUserType == UserType.user,
              onChanged: (code) => _change(() => _selectedCountryCode = code),
            ),
            SizedBox(width: context.dynamicWidth(0.021)),
            Expanded(
              child: TextFormField(
                controller: _phoneController,
                focusNode: _phoneFocusNode,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => _emailFocusNode.requestFocus(),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(maxLength),
                ],
                style: AppTextStyles.bodyMedium.copyWith(color: context.textPrimary, fontWeight: FontWeight.w500),
                decoration: _inputDecoration(t.translate('auth_phone_hint'), Icons.phone_outlined),
                validator: (value) => _validatePhone(value, t, country),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String? _validatePhone(String? value, AppLocalizations t, CountryCode country) {
    if (value == null || value.isEmpty) return t.translate('auth_phone_required');

    String phone = value;
    if (phone.startsWith('0')) phone = phone.substring(1);

    if (phone.length < country.minDigits || phone.length > country.maxDigits) {
      if (country.minDigits == country.maxDigits) {
        return _isArabic
            ? 'رقم الهاتف يجب أن يكون ${country.minDigits} أرقام'
            : 'Phone number must be ${country.minDigits} digits';
      }
      return _isArabic
          ? 'رقم الهاتف يجب أن يكون بين ${country.minDigits} و ${country.maxDigits} أرقام'
          : 'Phone number must be ${country.minDigits}-${country.maxDigits} digits';
    }

    if (_selectedUserType == UserType.user && _selectedCountryCode == '+970' && !phone.startsWith('5')) {
      return t.translate('auth_phone_start_5');
    }
    return null;
  }

  Widget _buildEmailField(AppLocalizations t) {
    return RegisterFormField(
      controller: _emailController,
      focusNode: _emailFocusNode,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) => _passwordFocusNode.requestFocus(),
      label: t.translate('auth_email_optional'),
      hint: t.translate('auth_email_hint'),
      prefixIcon: Icons.alternate_email_rounded,
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value != null && value.isNotEmpty) {
          if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
            return t.translate('auth_email_invalid');
          }
        }
        return null;
      },
    );
  }

  Widget _buildPasswordFields(AppLocalizations t) {
    return Column(
      children: [
        RegisterFormField(
          controller: _passwordController,
          focusNode: _passwordFocusNode,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => _confirmPasswordFocusNode.requestFocus(),
          label: t.translate('auth_password'),
          hint: t.translate('auth_create_password_hint'),
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: _obscurePassword,
          suffixIcon: GestureDetector(
            onTap: () => _change(() => _obscurePassword = !_obscurePassword),
            child: Icon(
              _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: context.iconDefault,
              size: 22,
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) return t.translate('auth_password_enter');
            if (value.length < 6) return t.translate('auth_password_min_length');
            return null;
          },
        ),
        SizedBox(height: context.dynamicHeight(0.016)),
        RegisterFormField(
          controller: _confirmPasswordController,
          focusNode: _confirmPasswordFocusNode,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _handleRegister(),
          label: t.translate('auth_confirm_password'),
          hint: t.translate('auth_confirm_password_hint'),
          prefixIcon: Icons.lock_outline_rounded,
          obscureText: _obscureConfirmPassword,
          suffixIcon: GestureDetector(
            onTap: () => _change(() => _obscureConfirmPassword = !_obscureConfirmPassword),
            child: Icon(
              _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: context.iconDefault,
              size: 22,
            ),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) return t.translate('auth_confirm_password_required');
            if (value != _passwordController.text) return t.translate('auth_passwords_mismatch');
            return null;
          },
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.bodySmall.copyWith(color: context.iconDefault),
      prefixIcon: Container(
        margin: const EdgeInsetsDirectional.only(start: 14, end: 10),
        child: Icon(icon, color: AppColors.primaryColor, size: 20),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      filled: true,
      fillColor: context.themeSurface,
      contentPadding: EdgeInsets.symmetric(
        horizontal: context.dynamicWidth(0.04),
        vertical: context.dynamicHeight(0.014),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: context.borderColor, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.red500, width: 1),
      ),
    );
  }
}
