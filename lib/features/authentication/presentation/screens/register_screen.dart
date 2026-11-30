import 'dart:async';
import 'dart:ui';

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

class _RegisterScreenState extends State<RegisterScreen>
    with SingleTickerProviderStateMixin {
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

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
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
      child: Scaffold(
        body: AuthGradientBackground(
          child: Stack(
            children: [
              const AuthDecorativePattern(),
              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: context.dynamicWidth(0.061)),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Column(
                        children: [
                          SizedBox(height: context.dynamicHeight(0.02)),
                          _RegisterHeader(onBack: widget.onLoginTap),
                          SizedBox(height: context.dynamicHeight(0.025)),
                          _buildFormCard(),
                          SizedBox(height: context.dynamicHeight(0.02)),
                          _LoginLink(onLoginTap: widget.onLoginTap),
                          SizedBox(height: context.dynamicHeight(0.03)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Lets the parts of this screen kept in other files rebuild it.
  void _change(VoidCallback change) => setState(change);
}

// Private widgets for RegisterScreen

class _RegisterHeader extends StatelessWidget {
  final VoidCallback? onBack;

  const _RegisterHeader({this.onBack});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Row(
      children: [
        GestureDetector(
          onTap: onBack,
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 1.5),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
          ),
        ),
        SizedBox(width: context.dynamicWidth(0.04)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.translate('auth_create_account'), style: AppTextStyles.headlineSmall.white),
              const SizedBox(height: 4),
              Text(
                t.translate('auth_join_maktoob'),
                style: AppTextStyles.bodySmall.copyWith(color: Colors.white.withValues(alpha: 0.9)),
              ),
            ],
          ),
        ),
        const AuthLogo(sizeFactor: 0.141),
      ],
    );
  }
}
