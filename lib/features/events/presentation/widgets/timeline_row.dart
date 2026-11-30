part of 'guest_invitation_sheet.dart';

class _TimelineRow extends StatelessWidget {
  final String label;
  final String value;
  final bool done;

  const _TimelineRow(
      {required this.label, required this.value, required this.done});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
              size: 18,
              color: done ? AppColors.primary : context.iconSecondary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
              child: Text(label,
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: context.textPrimary))),
          Text(value,
              textDirection: TextDirection.ltr,
              style: AppTextStyles.bodySmall
                  .copyWith(color: context.textSecondary)),
        ],
      ),
    );
  }
}
