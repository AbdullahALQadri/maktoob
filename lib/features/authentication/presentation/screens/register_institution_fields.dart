part of 'register_screen.dart';

/// What an institution adds to the sign-up form.
extension _RegisterInstitutionFields on _RegisterScreenState {
  List<Widget> _buildInstitutionFields(AppLocalizations t) {
    // Sector values match the backend enum (Institution::SECTORS).
    final fields = [for (final s in kInstitutionSectors) t.translate('institution_sector_$s')];
    final governorates = _isArabic ? _RegisterData.governoratesAr : _RegisterData.governorates;

    return [
      _buildOrganizationNameField(t),
      SizedBox(height: context.dynamicHeight(0.016)),
      RegisterDropdownField(
        label: t.translate('auth_institution_field'),
        hint: t.translate('auth_institution_field_hint'),
        icon: Icons.category_outlined,
        items: fields,
        value: _selectedInstitutionFieldIndex != null ? fields[_selectedInstitutionFieldIndex!] : null,
        onChanged: (value) => _change(() => _selectedInstitutionFieldIndex = fields.indexOf(value!)),
        validator: (value) => value == null ? t.translate('auth_field_required') : null,
      ),
      SizedBox(height: context.dynamicHeight(0.016)),
      RegisterFormField(
        controller: _registrationController,
        label: t.translate('institution_registration_number_optional'),
        hint: t.translate('institution_registration_number'),
        prefixIcon: Icons.numbers_rounded,
      ),
      SizedBox(height: context.dynamicHeight(0.016)),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: OutlinedButton.icon(
          key: const Key('register_pick_logo'),
          onPressed: () async {
            final picked = await ImagePicker().pickImage(
              source: ImageSource.gallery,
              maxWidth: 1024,
              imageQuality: 85,
            );
            if (picked != null && mounted) _change(() => _logoPath = picked.path);
          },
          icon: Icon(_logoPath == null ? Icons.image_outlined : Icons.check_circle_outline),
          label: Text(t.translate(_logoPath == null ? 'institution_logo_optional' : 'institution_logo_selected')),
        ),
      ),
      SizedBox(height: context.dynamicHeight(0.016)),
      RegisterDropdownField(
        label: t.translate('auth_governorate'),
        hint: t.translate('auth_governorate_hint'),
        icon: Icons.map_outlined,
        items: governorates,
        value: _selectedGovernorateIndex != null ? governorates[_selectedGovernorateIndex!] : null,
        onChanged: (value) {
          _change(() {
            _selectedGovernorateIndex = governorates.indexOf(value!);
            _showCustomGovernorate = _selectedGovernorateIndex == _RegisterData.governorates.length - 1;
            if (!_showCustomGovernorate) _customGovernorateController.clear();
          });
        },
        validator: (value) => value == null ? t.translate('auth_field_required') : null,
      ),
      SizedBox(height: context.dynamicHeight(0.016)),
      if (_showCustomGovernorate) ...[
        RegisterFormField(
          controller: _customGovernorateController,
          focusNode: _customGovernorateFocusNode,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => _locationFocusNode.requestFocus(),
          label: t.translate('auth_governorate_name'),
          hint: t.translate('auth_governorate_name_hint'),
          prefixIcon: Icons.edit_location_alt_outlined,
          validator: (value) {
            if (_showCustomGovernorate) {
              if (value == null || value.isEmpty) return t.translate('auth_governorate_required');
              if (value.length < 2) return t.translate('auth_min_2_chars');
            }
            return null;
          },
        ),
        SizedBox(height: context.dynamicHeight(0.016)),
      ],
      RegisterFormField(
        controller: _locationController,
        focusNode: _locationFocusNode,
        textInputAction: TextInputAction.next,
        onFieldSubmitted: (_) => _passwordFocusNode.requestFocus(),
        label: t.translate('auth_location'),
        hint: t.translate('auth_location_hint'),
        prefixIcon: Icons.location_on_outlined,
        validator: (value) => value == null || value.isEmpty ? t.translate('auth_location_required') : null,
      ),
      SizedBox(height: context.dynamicHeight(0.016)),
      FormField<bool>(
        key: const Key('register_institution_declaration'),
        initialValue: _declaration,
        validator: (_) => _declaration ? null : t.translate('institution_declaration_required'),
        builder: (field) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              value: _declaration,
              contentPadding: EdgeInsetsDirectional.zero,
              controlAffinity: ListTileControlAffinity.leading,
              onChanged: (v) {
                _change(() => _declaration = v ?? false);
                field.didChange(_declaration);
              },
              title: Text(
                t.translate('institution_declaration'),
                style: AppTextStyles.bodySmall.copyWith(color: context.textPrimary),
              ),
            ),
            if (field.hasError)
              Text(field.errorText!, style: AppTextStyles.bodySmall.copyWith(color: AppColors.red500)),
          ],
        ),
      ),
      SizedBox(height: context.dynamicHeight(0.016)),
    ];
  }
}
