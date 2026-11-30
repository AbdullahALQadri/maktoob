import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../injection_container.dart' as di;
import '../../domain/entities/staff_entities.dart';
import '../../domain/usecases/staff_detail_usecases.dart';
import '../cubit/staff_list_cubit.dart';
import '../screens/staff_client_screen.dart';
import 'staff_page.dart';
import 'staff_paged_list.dart';

typedef StaffClientsCubit = StaffListCubit<StaffClientRow>;

/// The clients, to look someone up: a tap opens the client's page.
class StaffClientsView extends StatelessWidget {
  const StaffClientsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StaffClientsCubit>(
      create: (_) => StaffClientsCubit(di.sl<GetStaffClientsUseCase>().call)..load(),
      child: const StaffClientsList(),
    );
  }
}

class StaffClientsList extends StatelessWidget {
  const StaffClientsList({super.key, this.onOpen});

  /// Opens a client; the client's page when nothing is given.
  final void Function(StaffClientRow client)? onOpen;

  @override
  Widget build(BuildContext context) {
    return StaffPagedList<StaffClientRow>(
      searchHint: context.tr('staff_clients_search'),
      emptyText: context.tr('staff_clients_empty'),
      rowBuilder: (context, client) => StaffRowCard(
        key: Key('staff_client_${client.id}'),
        title: client.name,
        trailing: Icon(Icons.chevron_right, color: context.textSecondary),
        onTap: () => onOpen != null ? onOpen!(client) : Navigator.of(context).push(StaffClientScreen.route(client.id)),
        lines: [
          client.phone,
          [
            context.tr(client.isInstitution ? 'staff_client_institution' : 'staff_client_individual'),
            context.tr(client.isVerified ? 'staff_client_verified' : 'staff_client_unverified'),
            if (!client.isActive) context.tr('staff_client_inactive'),
            context.tr('staff_client_events', {'count': client.eventsCount}),
          ].join(' · '),
        ],
      ),
    );
  }
}
