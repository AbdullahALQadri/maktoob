part of 'door_staff_entry_screen.dart';

class _Section extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final List<Widget> children;

  const _Section({required this.icon, required this.title, required this.desc, required this.children});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(color: context.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primaryDark),
                AppSpacing.horizontalSpace8,
                Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
              ],
            ),
            AppSpacing.verticalSpace4,
            Text(desc, style: TextStyle(color: context.textSecondary, height: 1.4)),
            AppSpacing.verticalSpace12,
            ...children,
          ],
        ),
      );
}
