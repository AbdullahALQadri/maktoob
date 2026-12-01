import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/date_words.dart';
import '../../../../injection_container.dart' as di;
import '../../domain/entities/staff_detail_entities.dart';
import '../../domain/usecases/staff_detail_usecases.dart';
import '../cubit/staff_load_cubit.dart';
import '../widgets/staff_facts.dart';
import '../widgets/staff_page.dart';
import 'staff_client_screen.dart';
import 'staff_detail_scaffold.dart';

/// One occasion: its state and day, whose it is, its people and its money.
class StaffEventScreen extends StatelessWidget {
  const StaffEventScreen({super.key});

  static Route<void> route(int id) => MaterialPageRoute(
        settings: const RouteSettings(name: '/r/staff-event'),
        builder: (_) => BlocProvider<StaffLoadCubit<StaffEventDetail>>(
          create: (_) => StaffLoadCubit<StaffEventDetail>((_) => di.sl<GetStaffEventUseCase>()(id))..load(),
          child: const StaffEventScreen(),
        ),
      );

  static String _money(BuildContext context, double amount) =>
      '${amount.toStringAsFixed(amount == amount.roundToDouble() ? 0 : 2)} ${context.tr('currency_ils')}';

  @override
  Widget build(BuildContext context) {
    return StaffDetailScaffold<StaffEventDetail>(
      title: context.tr('staff_event_title'),
      builder: (context, event) => [
        StaffFact('staff_event_name', event.title.isEmpty ? '#${event.id}' : event.title),
        StaffFact('staff_event_status', context.tr('staff_status_${event.status}')),
        if (event.date != null) StaffFact('staff_event_date', context.eventDateLine(event.date!)),
        StaffFact('staff_event_type', event.typeName?.pick(arabic: context.languageCode == 'ar')),
        StaffFact('staff_event_place', event.venueName?.pick(arabic: context.languageCode == 'ar')),
        if (event.clientId != null) ...[
          StaffSectionTitle(context.tr('staff_fact_client')),
          StaffRowCard(
            key: const Key('staff_event_client'),
            title: event.clientName ?? '#${event.clientId}',
            lines: [event.clientPhone],
            trailing: Icon(Icons.chevron_right, color: context.textSecondary),
            onTap: () => Navigator.of(context).push(StaffClientScreen.route(event.clientId!)),
          ),
          const SizedBox(height: 8),
        ],
        StaffSectionTitle(context.tr('staff_event_guests')),
        StaffFact(
          'staff_event_invitations',
          event.invitationsLimit == null ? '${event.invitations}' : '${event.invitations} / ${event.invitationsLimit}',
          ltr: true,
        ),
        StaffFact('staff_event_attending', '${event.attending}', ltr: true),
        StaffFact('staff_event_declined', '${event.notAttending}', ltr: true),
        StaffFact('staff_event_checked_in', '${event.checkedIn}', ltr: true),
        StaffSectionTitle(context.tr('staff_event_money')),
        StaffFact('staff_event_package', event.packageName?.pick(arabic: context.languageCode == 'ar')),
        StaffFact('staff_event_paid', _money(context, event.amountPaid)),
        StaffFact('staff_event_due', _money(context, event.amountDue)),
      ],
    );
  }
}
