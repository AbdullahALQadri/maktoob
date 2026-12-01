import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';
import '../../../../core/design/window_size.dart';
import 'auth_brand_panel.dart';

/// The page every sign-in screen sits on, as on the portal: on a phone the
/// mark, a title and the form on the plain page; on a wide window the form
/// beside the hour's banner with the welcome and what Maktoob does.
class AuthFrame extends StatelessWidget {
  const AuthFrame({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.onBack,
    this.panel = AuthPanel.signIn,
    this.footer = const [],
  });

  final String title;
  final String? subtitle;

  /// The form.
  final List<Widget> children;

  /// Links under the form (sign up, browse first, staff entries).
  final List<Widget> footer;

  /// Null hides the back button (the first screen of the flow).
  final VoidCallback? onBack;

  /// What the banner says on a wide window.
  final AuthPanel panel;

  @override
  Widget build(BuildContext context) {
    final wide = context.windowSize.atLeastExpanded;
    final form = _Form(title: title, subtitle: subtitle, footer: footer, showMark: !wide, children: children);
    return Scaffold(
      backgroundColor: context.scaffoldBg,
      appBar: onBack == null
          ? null
          : AppBar(
              backgroundColor: context.scaffoldBg,
              elevation: 0,
              leading: BackButton(key: const Key('auth_back'), onPressed: onBack),
            ),
      body: SafeArea(
        child: wide
            ? Padding(
                padding: const EdgeInsetsDirectional.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(flex: 5, child: AuthBrandPanel(panel: panel)),
                    Expanded(flex: 6, child: form),
                  ],
                ),
              )
            : form,
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({
    required this.title,
    required this.subtitle,
    required this.footer,
    required this.showMark,
    required this.children,
  });

  final String title;
  final String? subtitle;
  final List<Widget> footer;
  final bool showMark;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.symmetric(horizontal: context.pageGutter, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showMark) ...[
                const Center(child: AuthMark()),
                const SizedBox(height: 20),
              ],
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: context.primaryText),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(
                  subtitle!,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, height: 1.6, color: context.textSecondary),
                ),
              ],
              const SizedBox(height: 28),
              ...children,
              if (footer.isNotEmpty) ...[
                const SizedBox(height: 20),
                const AuthOrDivider(),
                const SizedBox(height: 8),
                ...footer,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The app's mark (the logo on its sky tile).
class AuthMark extends StatelessWidget {
  const AuthMark({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    // The logo file already is the sky tile with the white mark.
    return Image.asset('assets/images/logo.png', width: size, height: size, fit: BoxFit.contain);
  }
}

/// "— or —" between the form and the other ways in.
class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final line = Expanded(child: Divider(color: context.dividerColor));
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
          child: Text(context.tr('auth_or'), style: TextStyle(fontSize: 13, color: context.textSecondary)),
        ),
        line,
      ],
    );
  }
}

/// "No account? Sign up now": a line of text and a link.
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({super.key, required this.question, required this.action, required this.onTap});

  final String question;
  final String action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question, style: TextStyle(fontSize: 14, color: context.textSecondary)),
        TextButton(
          onPressed: onTap,
          child: Text(action, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: context.primaryText)),
        ),
      ],
    );
  }
}
