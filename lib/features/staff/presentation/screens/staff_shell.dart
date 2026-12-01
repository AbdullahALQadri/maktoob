import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/design/window_size.dart';
import '../../../../core/utils/app_colors.dart';
import '../../domain/entities/staff_entities.dart';
import '../cubit/staff_session_cubit.dart';
import '../widgets/staff_clients_view.dart';
import '../widgets/staff_events_view.dart';
import '../widgets/staff_requests_view.dart';
import '../widgets/staff_today_view.dart';

/// The staff mode: Today, the payment requests to review, clients, events.
/// A bottom bar on a phone, a rail on wider windows.
class StaffShell extends StatefulWidget {
  const StaffShell({super.key, required this.user});

  final StaffUser user;

  @override
  State<StaffShell> createState() => _StaffShellState();
}

class _StaffShellState extends State<StaffShell> {
  /// Label, icon and the permission the tab needs (Today is everyone's).
  static const _all = [
    ('staff_tab_today', Icons.today_outlined, null),
    ('staff_tab_payments', Icons.receipt_long_outlined, 'payment-requests.review'),
    ('staff_tab_clients', Icons.people_outline, 'clients.view'),
    ('staff_tab_events', Icons.event_outlined, 'events.view'),
  ];

  /// The tabs this member's role opens: a support agent sees no payments.
  late final _tabs = [
    for (final tab in _all)
      if (tab.$3 == null || widget.user.can(tab.$3!)) tab,
  ];

  int _index = 0;

  /// A tab is built the first time it is opened, then kept.
  final _opened = <int>{0};

  void _go(int index) => setState(() {
        _index = index;
        _opened.add(index);
      });

  Widget _page(int index) => switch (_tabs[index].$1) {
        'staff_tab_today' => StaffTodayView(onOpenPayments: _openPayments),
        'staff_tab_payments' => const StaffRequestsView(),
        'staff_tab_clients' => const StaffClientsView(),
        _ => const StaffEventsView(),
      };

  void _openPayments() {
    final index = _tabs.indexWhere((tab) => tab.$1 == 'staff_tab_payments');
    if (index >= 0) _go(index);
  }

  @override
  Widget build(BuildContext context) {
    final wide = context.windowSize.atLeastMedium;
    final body = IndexedStack(
      index: _index,
      children: [for (var i = 0; i < _tabs.length; i++) _opened.contains(i) ? _page(i) : const SizedBox.shrink()],
    );
    // As in the app's shell: Back on another tab goes to the first one,
    // then leaves.
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(0);
      },
      child: _scaffold(context, wide, body),
    );
  }

  Widget _scaffold(BuildContext context, bool wide, Widget body) {
    return Scaffold(
      backgroundColor: context.scaffoldBg,
      appBar: AppBar(
        title: Text(context.tr(_tabs[_index].$1)),
        actions: [
          IconButton(
            key: const Key('staff_leave'),
            tooltip: '${context.tr('staff_sign_out')} (${widget.user.name})',
            onPressed: context.read<StaffSessionCubit>().leave,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: wide && _tabs.length > 1
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: _go,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    for (final (key, icon, _) in _tabs)
                      NavigationRailDestination(icon: Icon(icon), label: Text(context.tr(key))),
                  ],
                ),
                VerticalDivider(width: 1, color: context.borderColor),
                Expanded(child: body),
              ],
            )
          : body,
      bottomNavigationBar: wide || _tabs.length < 2
          ? null
          : NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _go,
              destinations: [
                for (final (key, icon, _) in _tabs) NavigationDestination(icon: Icon(icon), label: context.tr(key)),
              ],
            ),
    );
  }
}
