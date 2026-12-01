import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pinput/pinput.dart';

import '../../../../config/locale/app_localizations.dart';
import '../../../../core/core.dart';
import '../../../../core/utils/person_name.dart';
import '../../../institution/domain/entities/institution_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/widgets.dart';

part 'register_fields.dart';
part 'register_institution_fields.dart';
part 'register_form.dart';
part 'register_otp_view.dart';

part 'country_code_selector.dart';
part 'register_otp_dialog.dart';

/// Registration screen for new users and institutions.
class RegisterScreen extends StatefulWidget {
  final VoidCallback? onLoginTap;
  final VoidCallback? onRegisterSuccess;

  const RegisterScreen({super.key, this.onLoginTap, this.onRegisterSuccess});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _locationController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _customGovernorateController = TextEditingController();
  // Institution sign-up: the organization's name. `_nameController` is always
  // the person's own full name (the representative), as on their ID.
  final _organizationNameController = TextEditingController();
  final _registrationController = TextEditingController();
  String? _logoPath;

  // FocusNodes for smooth keyboard navigation
  final _nameFocusNode = FocusNode();
  final _phoneFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _locationFocusNode = FocusNode();
  final _customGovernorateFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  UserType _selectedUserType = UserType.user;
  String _selectedCountryCode = '+970';
  int? _selectedInstitutionFieldIndex;

  /// Institution sign-up: owner, director or an employee acting for it.
  String? _representativeRole;
  int? _selectedGovernorateIndex;
  bool _showCustomGovernorate = false;

  /// Institution sign-up: "I may represent this organization, the data is accurate".
  bool _declaration = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _customGovernorateController.dispose();
    _organizationNameController.dispose();
    _registrationController.dispose();
    _nameFocusNode.dispose();
    _phoneFocusNode.dispose();
    _emailFocusNode.dispose();
    _locationFocusNode.dispose();
    _customGovernorateFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: _handleAuthState,
      child: AuthFrame(
        title: AppLocalizations.of(context)!.translate('auth_create_account'),
        subtitle: AppLocalizations.of(context)!.translate('auth_join_maktoob'),
        panel: AuthPanel.signUp,
        footer: [
          AuthSwitchLink(
            key: const Key('register_login'),
            question: AppLocalizations.of(context)!.translate('auth_has_account'),
            action: AppLocalizations.of(context)!.translate('auth_login'),
            onTap: widget.onLoginTap,
          ),
        ],
        children: [_buildFormCard()],
      ),
    );
  }

  /// Lets the parts of this screen kept in other files rebuild it.
  void _change(VoidCallback change) => setState(change);
}
