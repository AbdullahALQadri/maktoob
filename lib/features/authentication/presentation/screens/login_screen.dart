import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/login_staff_links.dart';
import '../widgets/widgets.dart';

/// Sign in, as on the portal: the form on the plain page (beside the hour's
/// banner on a wide window), then the other ways in.
class LoginScreen extends StatelessWidget {
  final VoidCallback? onRegisterTap;
  final VoidCallback? onLoginSuccess;

  /// Back to the browse-without-account home ("تصفّح أولاً").
  final VoidCallback? onBrowseTap;

  /// Door staff with a door code (no account): the door-only mode.
  final VoidCallback? onDoorStaffTap;

  const LoginScreen({super.key, this.onRegisterTap, this.onLoginSuccess, this.onBrowseTap, this.onDoorStaffTap});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          onLoginSuccess?.call();
        } else if (state is AuthError) {
          AppSnackBar.showError(context, message: state.message);
        }
      },
      child: AuthFrame(
        title: context.tr('auth_welcome_back'),
        subtitle: context.tr('auth_sign_in_subtitle'),
        footer: [
          AuthSwitchLink(
            key: const Key('login_register'),
            question: context.tr('auth_no_account'),
            action: context.tr('auth_register_now'),
            onTap: onRegisterTap,
          ),
          if (onBrowseTap != null)
            TextButton(
              key: const Key('login_browse'),
              onPressed: onBrowseTap,
              child: Text(context.tr('explore_browse_first'), style: TextStyle(color: context.textSecondary)),
            ),
          LoginStaffLinks(onDoorStaffTap: onDoorStaffTap),
        ],
        children: [LoginFormCard(onLoginSuccess: onLoginSuccess)],
      ),
    );
  }
}
