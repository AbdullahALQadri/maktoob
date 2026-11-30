import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/date_words.dart';
import '../../../../injection_container.dart' as di;
import '../../domain/entities/staff_detail_entities.dart';
import '../../domain/usecases/staff_detail_usecases.dart';
import '../cubit/staff_load_cubit.dart';
import '../widgets/staff_events_view.dart';
import '../widgets/staff_facts.dart';
import '../widgets/staff_page.dart';
import 'staff_detail_scaffold.dart';
import 'staff_event_screen.dart';
import 'staff_institution_screens.dart';

/// One client: who they are, how far they are verified, the institution
/// file behind the account and their latest occasions.
class StaffClientScreen extends StatelessWidget {
  const StaffClientScreen({super.key});

  static Route<void> route(int id) => MaterialPageRoute(
        settings: const RouteSettings(name: '/r/staff-client'),
        builder: (_) => BlocProvider<StaffLoadCubit<StaffClientDetail>>(
          create: (_) => StaffLoadCubit<StaffClientDetail>((_) => di.sl<GetStaffClientUseCase>()(id))..load(),
          child: const StaffClientScreen(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return StaffDetailScaffold<StaffClientDetail>(
      title: context.tr('staff_client_title'),
      builder: (context, client) => [
        if (!client.isActive) StaffWarning(context.tr('staff_client_inactive_note')),
        StaffFact('staff_fact_client', client.name),
        StaffFact('staff_fact_phone', client.phone, ltr: true),
        StaffFact('staff_fact_email', client.email, ltr: true),
        StaffFact(
          'staff_client_account',
          context.tr(client.isInstitution ? 'staff_client_institution' : 'staff_client_individual'),
        ),
        StaffFact(
          'staff_client_mobile',
          context.tr(client.isVerified ? 'staff_client_verified' : 'staff_client_unverified'),
        ),
        StaffFact('staff_client_identity', context.tr('staff_identity_status_${client.identityStatus ?? 'none'}')),
        if (client.joinedAt != null) StaffFact('staff_client_joined', context.eventDateLine(client.joinedAt!)),
        StaffFact('staff_client_payments', '${client.paymentsCount}', ltr: true),
        if (client.institutionId != null) ...[
          StaffSectionTitle(context.tr('staff_institution_title')),
          StaffRowCard(
            key: const Key('staff_client_institution'),
            title: client.institutionName ?? '#${client.institutionId}',
            lines: [context.tr('staff_institution_status_${client.institutionStatus ?? 'pending'}')],
            trailing: Icon(Icons.chevron_right, color: context.textSecondary),
            onTap: () => Navigator.of(context).push(StaffInstitutionScreen.route(client.institutionId!)),
          ),
          const SizedBox(height: 8),
        ],
        StaffSectionTitle('${context.tr('staff_client_recent_events')} (${client.eventsCount})'),
        if (client.recentEvents.isEmpty)
          Text(context.tr('staff_events_empty'), style: TextStyle(fontSize: 14, color: context.textSecondary)),
        for (final event in client.recentEvents) ...[
          StaffEventRowCard(
            event: event,
            onTap: () => Navigator.of(context).push(StaffEventScreen.route(event.id)),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
