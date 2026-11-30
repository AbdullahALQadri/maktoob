part of 'scanner_event_card.dart';

class _StatsRow extends StatelessWidget {
  final EventEntity event;
  final AppLocalizations t;

  const _StatsRow({required this.event, required this.t});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(context.dynamicWidth(0.029)),
      decoration: BoxDecoration(
        color: context.overlayBg,
        borderRadius: BorderRadius.circular(context.dynamicWidth(0.024)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(
            label: t.translate('scanner_expected'),
            value: event.attending.toString(),
            color: AppColors.blue500,
          ),
          _StatDivider(),
          _StatItem(
            label: t.translate('scanner_checked_in'),
            value: event.checkedIn.toString(),
            color: AppColors.green600,
          ),
          _StatDivider(),
          _StatItem(
            label: t.translate('scanner_pending'),
            value: (event.attending - event.checkedIn).toString(),
            color: AppColors.amber500,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontSize: context.dynamicWidth(0.045), fontWeight: FontWeight.bold, color: color),
        ),
        SizedBox(height: context.dynamicHeight(0.002)),
        Text(
          label,
          style: TextStyle(
            fontSize: context.dynamicWidth(0.024),
            color: context.iconSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.dynamicWidth(0.003),
      height: context.dynamicHeight(0.039),
      color: context.borderColor,
    );
  }
}
