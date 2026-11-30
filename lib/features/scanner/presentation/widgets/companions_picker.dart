part of 'guest_verified_dialog.dart';

/// Companions entering now: 0..[max] (no upper bound when [max] is null).
class _CompanionsPicker extends StatelessWidget {
  final int value;
  final int? max;
  final ValueChanged<int> onChanged;

  const _CompanionsPicker({required this.value, required this.max, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final limit = max;
    final canAdd = limit == null || value < limit;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.smd, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: context.cardBg,
        borderRadius: AppSpacing.borderRadiusMd,
        border: Border.all(color: context.borderColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.translate('scanner_companions_entering'),
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: context.textPrimary),
                ),
                if (limit != null)
                  Text(
                    t.translate('scanner_companions_max').replaceAll('{max}', '$limit'),
                    key: const Key('scanner_companions_max'),
                    style: TextStyle(fontSize: 12, color: context.iconSecondary),
                  ),
              ],
            ),
          ),
          IconButton(
            key: const Key('scanner_companions_minus'),
            onPressed: value > 0 ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_circle_outline),
            color: AppColors.primaryColor,
          ),
          Text(
            '$value',
            key: const Key('scanner_companions_value'),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.textPrimary),
          ),
          IconButton(
            key: const Key('scanner_companions_plus'),
            onPressed: canAdd ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_circle_outline),
            color: AppColors.primaryColor,
          ),
        ],
      ),
    );
  }
}
