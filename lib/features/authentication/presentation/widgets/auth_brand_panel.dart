import 'package:flutter/material.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/core.dart';
import '../../../../core/design/mood/banner_mood.dart';
import '../../../../core/design/mood/mood_banner.dart';
import 'auth_frame.dart';

/// What the banner beside a sign-in form says.
enum AuthPanel {
  /// Welcome back, and what Maktoob does.
  signIn('auth_panel_title', 'auth_panel_text'),

  /// Start your journey.
  signUp('auth_panel_signup_title', 'auth_panel_signup_text');

  const AuthPanel(this.titleKey, this.textKey);

  final String titleKey;
  final String textKey;
}

/// The portal's side of its sign-in pages: the hour's banner (the same
/// moods as the home page) with the mark, a welcome and Maktoob's features.
class AuthBrandPanel extends StatelessWidget {
  const AuthBrandPanel({super.key, required this.panel});

  final AuthPanel panel;

  static const _features = [
    (Icons.mail_outline, 'auth_feature_invitations'),
    (Icons.chat_outlined, 'auth_feature_whatsapp'),
    (Icons.qr_code_2, 'auth_feature_qr'),
    (Icons.insert_chart_outlined, 'auth_feature_reports'),
  ];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return MoodBanner(
      mood: BannerMood.at(now, now.timeZoneOffset),
      padding: const EdgeInsetsDirectional.all(40),
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AuthMark(size: 72),
                const SizedBox(height: 24),
                Text(
                  context.tr(panel.titleKey),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  context.tr(panel.textKey),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, height: 1.7, color: AppColors.white.withValues(alpha: .85)),
                ),
                if (panel == AuthPanel.signIn) ...[
                  const SizedBox(height: 32),
                  for (final (icon, key) in _features)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.white.withValues(alpha: .14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(icon, size: 20, color: AppColors.white),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              context.tr(key),
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
