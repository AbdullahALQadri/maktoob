part of 'scanner_events_screen.dart';

class _ErrorState extends StatelessWidget {
  final String message;

  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.dynamicWidth(0.08)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: context.dynamicWidth(0.2),
              height: context.dynamicWidth(0.2),
              decoration: BoxDecoration(color: AppColors.red500.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(Icons.error_outline, size: context.dynamicWidth(0.101), color: AppColors.red500),
            ),
            SizedBox(height: context.dynamicHeight(0.025)),
            Text(
              t.translate('home_something_wrong'),
              style: TextStyle(
                fontSize: context.dynamicWidth(0.045),
                fontWeight: FontWeight.bold,
                color: context.textPrimary,
              ),
            ),
            SizedBox(height: context.dynamicHeight(0.01)),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.iconSecondary, fontSize: context.dynamicWidth(0.035)),
            ),
            SizedBox(height: context.dynamicHeight(0.03)),
            ElevatedButton(
              onPressed: () => context.read<EventsListCubit>().refreshEvents(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: context.dynamicWidth(0.08),
                  vertical: context.dynamicHeight(0.015),
                ),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.dynamicWidth(0.029))),
              ),
              child: Text(t.translate('home_try_again'), style: TextStyle(fontSize: context.dynamicWidth(0.035))),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.dynamicWidth(0.08)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: context.dynamicWidth(0.251),
              height: context.dynamicWidth(0.251),
              decoration: BoxDecoration(color: AppColors.primaryColor.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(Icons.event_busy, size: context.dynamicWidth(0.12), color: AppColors.primaryColor),
            ),
            SizedBox(height: context.dynamicHeight(0.03)),
            Text(
              t.translate('scanner_no_ongoing_events'),
              style: TextStyle(
                fontSize: context.dynamicWidth(0.051),
                fontWeight: FontWeight.bold,
                color: context.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: context.dynamicHeight(0.015)),
            Text(
              t.translate('scanner_no_ongoing_events_desc'),
              style: TextStyle(fontSize: context.dynamicWidth(0.035), color: context.iconSecondary, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _EventsList extends StatelessWidget {
  final List<EventEntity> events;
  final Function(EventEntity)? onEventSelected;

  const _EventsList({required this.events, this.onEventSelected});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<EventsListCubit>().refreshEvents(),
      color: AppColors.primaryColor,
      child: ListView.builder(
        padding: EdgeInsets.only(
          left: context.dynamicWidth(0.04),
          right: context.dynamicWidth(0.04),
          top: context.dynamicWidth(0.04),
          bottom: context.dynamicHeight(0.119),
        ),
        itemCount: events.length,
        itemBuilder: (context, index) {
          final event = events[index];
          return ScannerEventCard(
            event: event,
            index: index,
            onTap: onEventSelected != null ? () => onEventSelected!(event) : null,
          );
        },
      ),
    );
  }
}
