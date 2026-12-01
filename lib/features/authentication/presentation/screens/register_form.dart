part of 'register_screen.dart';

/// The form card, sending it, and what the answer leads to.
extension _RegisterForm on _RegisterScreenState {
  void _handleRegister() {
    if (_formKey.currentState?.validate() ?? false) {
      String phoneNumber = _phoneController.text.trim();
      // Ensure local number starts with 0
      if (!phoneNumber.startsWith('0')) phoneNumber = '0$phoneNumber';

      String? governorateValue;
      if (_selectedUserType == UserType.institution && _selectedGovernorateIndex != null) {
        governorateValue = _showCustomGovernorate
            ? _customGovernorateController.text.trim()
            : _RegisterData.governorates[_selectedGovernorateIndex!];
      }

      // The person's full name as on their ID (the server checks letters and
      // at least two words); an institution's name travels separately.
      final personName = PersonName.clean(_nameController.text);
      context.read<AuthCubit>().register(
        name: personName,
        email: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
        phone: phoneNumber,
        password: _passwordController.text,
        userType: _selectedUserType.apiValue,
        governorate: governorateValue,
        location: _selectedUserType == UserType.institution ? _locationController.text.trim() : null,
        institutionFields: _selectedUserType == UserType.institution
            ? InstitutionProfileInput(
                nameAr: _organizationNameController.text.trim(),
                sector: _selectedInstitutionFieldIndex == null
                    ? null
                    : kInstitutionSectors[_selectedInstitutionFieldIndex!],
                contactPerson: personName,
                representativeRole: _representativeRole,
                registrationNumber: _registrationController.text.trim(),
                declaration: _declaration,
              ).toFields()
            : null,
        logoPath: _selectedUserType == UserType.institution ? _logoPath : null,
      );
    }
  }

  void _handleAuthState(BuildContext context, AuthState state) {
    if (state is AuthRegistered) {
      String phoneNumber = _phoneController.text.trim();
      if (!phoneNumber.startsWith('0')) phoneNumber = '0$phoneNumber';

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => BlocProvider.value(
          value: context.read<AuthCubit>(),
          child: _OtpVerificationDialog(
            phone: phoneNumber,
            // The verify response already carries the login token, so a
            // regular user goes straight into the app (no second login).
            signInAfterVerify: true,
            onVerified: () {
              // Close the dialog and any pushed auth screens. The verify
              // response carries the token, so the user is signed in: the
              // AuthWrapper shows the app (resuming a design picked while
              // browsing); an institution still under review sees its file's
              // progress on home.
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
          ),
        ),
      );
    } else if (state is AuthError) {
      AppSnackBar.showError(context, message: state.message);
    }
  }

  Widget _buildFormCard() {
    final t = AppLocalizations.of(context)!;

    // A plain form on the page, as on the portal (no card around it).
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UserTypeSelector(
            selectedType: _selectedUserType,
            onChanged: (type) => _change(() {
              _selectedUserType = type;
              if (type == UserType.user) _selectedCountryCode = '+970';
            }),
          ),
          const SizedBox(height: 20),
          // An institution: first the organisation, then the person who runs the account.
          if (_selectedUserType == UserType.institution) ...[
            const InstitutionSignupIntro(),
            const SizedBox(height: 20),
            SignupStepTitle(number: 1, title: t.translate('auth_inst_step_org')),
            const SizedBox(height: 14),
            ..._buildInstitutionFields(t),
            SignupStepTitle(number: 2, title: t.translate('auth_inst_step_you')),
            const SizedBox(height: 14),
          ],
          _buildNameField(t),
          const SizedBox(height: 14),
          if (_selectedUserType == UserType.institution) ...[
            RepresentativeRoleField(
              value: _representativeRole,
              onChanged: (role) => _change(() => _representativeRole = role),
            ),
            const SizedBox(height: 14),
          ],
          _buildPhoneField(t),
          const SizedBox(height: 14),
          _buildEmailField(t),
          const SizedBox(height: 14),
          _buildPasswordFields(t),
          const SizedBox(height: 20),
          const _LegalConsent(),
          const SizedBox(height: 14),
          _RegisterButton(onRegister: _handleRegister),
          if (_selectedUserType == UserType.institution) const InstitutionReviewBanner(),
        ],
      ),
    );
  }
}
