import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/date_words.dart';
import '../../../../injection_container.dart' as di;
import '../../domain/entities/staff_entities.dart';
import '../../domain/usecases/staff_detail_usecases.dart';
import '../cubit/staff_list_cubit.dart';
import '../screens/staff_event_screen.dart';
import 'staff_page.dart';
import 'staff_paged_list.dart';

typedef StaffEventsCubit = StaffListCubit<StaffEventRow>;

/// The occasions, to look one up: a tap opens the occasion's page.
class StaffEventsView extends StatelessWidget {
  const StaffEventsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StaffEventsCubit>(
      create: (_) => StaffEventsCubit(di.sl<GetStaffEventsUseCase>().call)..load(),
      child: const StaffEventsList(),
    );
  }
}

class StaffEventsList extends StatelessWidget {
  const StaffEventsList({super.key, this.onOpen});

  /// Opens an occasion; its page when nothing is given.
  final void Function(StaffEventRow event)? onOpen;

  @override
  Widget build(BuildContext context) {
    return StaffPagedList<StaffEventRow>(
      searchHint: context.tr('staff_events_search'),
      emptyText: context.tr('staff_events_empty'),
      rowBuilder: (context, event) => StaffEventRowCard(
        event: event,
        onTap: () => onOpen != null ? onOpen!(event) : Navigator.of(context).push(StaffEventScreen.route(event.id)),
      ),
    );
  }
}

/// An occasion in a list: its name, whose it is, its state and day.
class StaffEventRowCard extends StatelessWidget {
  const StaffEventRowCard({super.key, required this.event, this.onTap});

  final StaffEventRow event;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return StaffRowCard(
      key: Key('staff_event_${event.id}'),
      title: event.title.isEmpty ? '#${event.id}' : event.title,
      trailing: onTap == null ? null : Icon(Icons.chevron_right, color: context.textSecondary),
      onTap: onTap,
      lines: [
        event.clientName,
        [
          context.tr('staff_status_${event.status}'),
          if (event.date != null) context.eventDateLine(event.date!),
          context.tr('upgrade_invitations', {'count': event.invitationsCount}),
        ].join(' · '),
      ],
    );
  }
}
