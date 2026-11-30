part of 'login_screen.dart';

class _RegisterLink extends StatelessWidget {
  final VoidCallback? onTap;

  const _RegisterLink({this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          t.translate('auth_no_account'),
          style: AppTextStyles.bodyMedium.copyWith(
            color: Colors.white.withValues(alpha: 0.95),
          ),
        ),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: context.borderColor),
            ),
            child: Text(
              t.translate('auth_register_now'),
              style: AppTextStyles.labelMedium.primary.bold,
            ),
          ),
        ),
      ],
    );
  }
}
