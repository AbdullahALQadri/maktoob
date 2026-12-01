import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maktoob/config/locale/app_localizations_setup.dart';
import 'package:maktoob/core/error/failures.dart';
import 'package:get_it/get_it.dart';
import 'package:maktoob/features/staff/data/models/staff_detail_models.dart';
import 'package:maktoob/features/staff/data/models/staff_models.dart';
import 'package:maktoob/features/staff/domain/entities/staff_detail_entities.dart';
import 'package:maktoob/features/staff/domain/entities/staff_entities.dart';
import 'package:maktoob/features/staff/domain/repositories/staff_repository.dart';
import 'package:maktoob/features/staff/domain/usecases/staff_detail_usecases.dart';
import 'package:maktoob/features/staff/domain/usecases/staff_usecases.dart';
import 'package:maktoob/features/staff/presentation/cubit/staff_list_cubit.dart';
import 'package:maktoob/features/staff/presentation/cubit/staff_load_cubit.dart';
import 'package:maktoob/features/staff/presentation/cubit/staff_request_cubit.dart';
import 'package:maktoob/features/staff/presentation/cubit/staff_session_cubit.dart';
import 'package:maktoob/features/staff/presentation/screens/staff_client_screen.dart';
import 'package:maktoob/features/staff/presentation/screens/staff_event_screen.dart';
import 'package:maktoob/features/staff/presentation/screens/staff_login_screen.dart';
import 'package:maktoob/features/staff/presentation/screens/staff_shell.dart';
import 'package:maktoob/features/staff/presentation/screens/staff_request_screen.dart';
import 'package:maktoob/features/staff/presentation/widgets/staff_clients_view.dart';
import 'package:maktoob/features/staff/presentation/widgets/staff_events_view.dart';
import 'package:maktoob/features/staff/presentation/widgets/staff_requests_view.dart';
import 'package:maktoob/features/staff/presentation/widgets/staff_today_view.dart';

const _request = StaffPaymentRequest(
  id: 5,
  amount: 400,
  status: 'pending',
  clientName: 'جمعية النور الخيرية للتنمية المجتمعية',
  clientPhone: '+970599123456',
  eventTitle: 'المؤتمر السنوي الثالث للعمل الأهلي في قطاع غزة',
  method: 'bank_transfer',
  originalCurrency: 'USD',
  originalAmount: 117,
  clientNotes: 'حوّلنا من حساب المكتب الرئيسي',
);

class _Repo implements StaffRepository {
  @override
  Stream<void> get sessionEnded => const Stream.empty();

  final decisions = <String>[];
  bool signedIn = false;
  bool refuse = false;

  @override
  StaffResult<StaffUser> signIn(String email, String password) async {
    if (password != 'secret') return const Left(AuthenticationFailure(message: 'Invalid credentials.'));
    signedIn = true;
    return const Right(StaffUser(name: 'منى', email: 'mona@maktoob.test'));
  }

  @override
  StaffResult<StaffUser?> restore() async => Right(signedIn ? const StaffUser(name: 'منى') : null);

  @override
  Future<void> signOut() async => signedIn = false;

  @override
  StaffResult<StaffToday> today() async => const Right(StaffToday(paymentRequestsPending: 3, eventsToday: 0));

  @override
  StaffResult<List<StaffPaymentRequest>> paymentRequests({String status = 'pending'}) async => const Right([_request]);

  @override
  StaffResult<StaffPaymentRequest> paymentRequest(int id) async => const Right(_request);

  @override
  StaffResult<Unit> approve(int id, {String? notes}) async {
    if (refuse) return const Left(ValidationFailure(message: 'This event has already been paid for.'));
    decisions.add('approve $id');
    return const Right(unit);
  }

  @override
  StaffResult<Unit> reject(int id, String reason) async {
    decisions.add('reject $id: $reason');
    return const Right(unit);
  }

  /// Two pages of clients: the first says more follows.
  @override
  StaffResult<StaffRows<StaffClientRow>> clients({String search = '', int page = 1}) async => Right(StaffRows([
        if (page == 1 && ('عبد الرحمن'.contains(search) || search.isEmpty))
          const StaffClientRow(id: 1, name: 'عبد الرحمن محمد أبو شمالة', phone: '+970599000111', eventsCount: 4),
        if (page == 2) const StaffClientRow(id: 2, name: 'سارة أحمد', phone: '+970599000222'),
      ], hasMore: page == 1 && search.isEmpty));

  @override
  StaffResult<StaffRows<StaffEventRow>> events({String search = '', int page = 1}) async => Right(StaffRows([_event]));

  @override
  StaffResult<StaffClientDetail> client(int id) async => Right(StaffDetailModels.client(_clientJson));

  @override
  StaffResult<StaffEventDetail> event(int id) async => Right(StaffDetailModels.event(_eventJson));
}

final _event =
    StaffEventRow(id: 9, title: 'زفاف أحمد وليلى', status: 'active', date: DateTime(2026, 12, 4, 19), clientName: 'أحمد');

const _clientJson = <String, dynamic>{
  'client': {
    'id': 1,
    'name': 'عبد الرحمن محمد عبد الله أبو شمالة',
    'phone': '+970599000111',
    'email': 'abdulrahman.abushamala@example.test',
    'account_type': 'institution',
    'is_verified': 1,
    'is_active': 0,
    'identity_status': 'verified',
    'events_count': 4,
    'payments_count': 3,
    'created_at': '2026-03-01T10:00:00Z',
    'events': [
      {'id': 9, 'title': 'المؤتمر السنوي الثالث للعمل الأهلي في قطاع غزة', 'status': 'active', 'event_date': '2026-12-04 19:00:00'},
    ],
  },
  'institution': {'id': 4, 'name_ar': 'جمعية الأمل الخيرية للتنمية والإغاثة', 'status': 'approved'},
};

const _eventJson = <String, dynamic>{
  'event': {
    'id': 9,
    'title': 'المؤتمر السنوي الثالث للعمل الأهلي في قطاع غزة',
    'status': 'active',
    'event_date': '2026-12-04 19:00:00',
    'client': {'id': 1, 'name': 'عبد الرحمن أبو شمالة', 'phone': '+970599000111'},
    'event_type': {'name_ar': 'مؤتمر'},
    'custom_venue_name_ar': 'قاعة رشاد الشوا، غزة',
    'invitations_count': 180,
    'attending_count': 120,
    'not_attending_count': 14,
    'checked_in_count': 96,
  },
  'amount_due': '400.00',
  'amount_paid': '400.00',
  'invitations_limit': 200,
  'package': {'id': 3, 'name_ar': 'الباقة الذهبية', 'name_en': 'Gold'},
};

Widget _app(Widget home, Locale locale) => MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizationsSetup.supportedLocales,
      localizationsDelegates: AppLocalizationsSetup.localizationsDelegates,
      home: home,
    );

const _viewports = <(String, Size, double)>[
  ('small phone', Size(320, 568), 1.0),
  ('phone, very large text', Size(390, 844), 2.0),
  ('desktop', Size(1280, 800), 1.0),
];

void main() {
  test('reads the admin answers: text decimals, a queue the member may not see', () {
    final today = StaffModels.today({'payment_requests_pending': 2, 'identities_pending': null});
    expect(today.paymentRequestsPending, 2);
    expect(today.identitiesPending, isNull);

    final request = StaffModels.paymentRequest({
      'id': 5,
      'amount': '400.00',
      'status': 'pending',
      'kind': 'upgrade',
      'target_invitations': 2000,
      'payment_method': 'wallet',
      'client': {'name': 'سارة', 'phone': '+970599123456'},
      'event': {'title': 'زفاف'},
    }, imageUrls: ['https://example.test/r.jpg']);
    expect(request.amount, 400);
    expect(request.isUpgrade, isTrue);
    expect(request.imageUrls.single, contains('r.jpg'));
    expect(StaffModels.client({'id': 1, 'name': 'x', 'is_verified': 1, 'account_type': 'institution'}).isInstitution, isTrue);

    final funded = StaffModels.paymentRequest({
      'id': 10,
      'amount': '99.00',
      'payer_type': 'donor',
      'payer_name': 'Relief Fund',
      'funding_reference': 'GR-2026-14',
      'bank_route': null,
    });
    expect(funded.funder, {'payer_type': 'donor', 'payer_name': 'Relief Fund', 'funding_reference': 'GR-2026-14'});
  });

  test('a member sees only what the role opens; a super admin sees everything', () {
    final officer = StaffModels.user({'name': 'منى'}, permissions: ['payment-requests.review', 'clients.view']);
    expect(officer.can('payment-requests.review'), isTrue);
    expect(officer.can('events.view'), isFalse);
    expect(StaffModels.user({'name': 'x', 'is_super_admin': true}).can('team.manage'), isTrue);
  });

  test('a long list is read a page at a time, and a new search starts over', () async {
    final repo = _Repo();
    final clients = StaffListCubit<StaffClientRow>(GetStaffClientsUseCase(repo).call);
    await clients.load();
    expect(clients.state.rows, hasLength(1));
    expect(clients.state.hasMore, isTrue);

    await clients.more();
    expect(clients.state.rows?.map((c) => c.id), [1, 2]);
    expect(clients.state.hasMore, isFalse);
    await clients.more(); // nothing further: nothing is asked
    expect(clients.state.rows, hasLength(2));

    await clients.load('عبد');
    expect(clients.state.rows?.single.id, 1);
    expect(clients.state.hasMore, isFalse);
    await clients.close();
  });

  test('reads a client and an occasion as staff look them up', () {
    final page = StaffDetailModels.page({
      'data': [
        {'id': 1, 'name': 'x'},
      ],
      'meta': {'current_page': 1, 'last_page': 3},
    }, StaffModels.client);
    expect(page.hasMore, isTrue);

    final client = StaffDetailModels.client(_clientJson);
    expect(client.isActive, isFalse);
    expect(client.identityStatus, 'verified');
    expect(client.institutionId, 4);
    expect(client.recentEvents.single.id, 9);

    final event = StaffDetailModels.event(_eventJson);
    expect((event.amountDue, event.amountPaid), (400, 400));
    expect(event.invitationsLimit, 200);
    expect(event.venueName?.pick(arabic: true), contains('رشاد الشوا'));
    // English readers see the English name; a name kept in one language
    // only is shown as it is.
    expect(event.packageName?.pick(arabic: false), 'Gold');
    expect(event.packageName?.pick(arabic: true), 'الباقة الذهبية');
    expect(event.typeName?.pick(arabic: false), 'مؤتمر');
    expect(event.clientId, 1);
  });

  testWidgets('the tabs follow the role: a payments officer has no events tab', (tester) async {
    final repo = _Repo();
    GetIt.I.registerSingleton<GetStaffTodayUseCase>(GetStaffTodayUseCase(repo));
    addTearDown(GetIt.I.reset);
    final session = StaffSessionCubit(
      signIn: SignInStaffUseCase(repo),
      restore: RestoreStaffUseCase(repo),
      signOut: SignOutStaffUseCase(repo),
    );
    addTearDown(session.close);
    const officer = StaffUser(name: 'منى', permissions: {'payment-requests.review', 'clients.view'});
    // A phone: the tabs are a bottom bar.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      await tester.pumpWidget(_app(BlocProvider.value(value: session, child: const StaffShell(user: officer)), const Locale('en')));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    expect(find.byType(NavigationDestination), findsNWidgets(3));
    expect(find.text('Events'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('when the server ends the sign-in, the staff mode goes back to sign-in and says why', () async {
    final repo = _EndingRepo();
    final session = StaffSessionCubit(
      signIn: SignInStaffUseCase(repo),
      restore: RestoreStaffUseCase(repo),
      signOut: SignOutStaffUseCase(repo),
      ended: WatchStaffSessionEndedUseCase(repo),
    );
    addTearDown(session.close);
    await session.enter('mona@maktoob.test', 'secret');
    expect(session.state.user, isNotNull);

    repo.end.add(null);
    await Future<void>.delayed(Duration.zero);
    expect(session.state.user, isNull);
    expect(session.state.error, 'staff_session_ended');
  });

  test('the team signs in, is found again on this phone, and signs out', () async {
    final repo = _Repo();
    final session = StaffSessionCubit(
      signIn: SignInStaffUseCase(repo),
      restore: RestoreStaffUseCase(repo),
      signOut: SignOutStaffUseCase(repo),
    );
    await session.open();
    expect(session.state.checking, isFalse);
    expect(session.state.user, isNull);

    await session.enter('mona@maktoob.test', 'wrong');
    expect(session.state.user, isNull);
    expect(session.state.error, isNotEmpty);

    await session.enter(' mona@maktoob.test ', 'secret');
    expect(session.state.user?.name, 'منى');

    await session.open(); // the app was reopened
    expect(session.state.user, isNotNull);

    await session.leave();
    expect(session.state.user, isNull);
    await session.close();
  });

  test('a request is approved once, or refused only with a reason', () async {
    final repo = _Repo();
    StaffRequestCubit cubit() => StaffRequestCubit(
          getRequest: GetStaffPaymentRequestUseCase(repo),
          review: ReviewStaffPaymentRequestUseCase(repo),
          id: 5,
        );

    final approving = cubit();
    await approving.load();
    await approving.approve();
    await approving.approve(); // a second tap changes nothing
    expect(approving.state.reviewed, isTrue);
    expect(repo.decisions, ['approve 5']);

    final rejecting = cubit();
    await rejecting.load();
    await rejecting.reject('   ');
    expect(rejecting.state.reviewed, isNull);
    expect(rejecting.state.message, 'staff_reason_required');
    await rejecting.reject(' الإيصال غير واضح ');
    expect(rejecting.state.reviewed, isFalse);
    expect(repo.decisions.last, 'reject 5: الإيصال غير واضح');

    // The server refuses (already paid): staff see why and nothing is marked done.
    repo.refuse = true;
    final refused = cubit();
    await refused.load();
    await refused.approve();
    expect(refused.state.reviewed, isNull);
    expect(refused.state.message, contains('already been paid'));
    await approving.close();
    await rejecting.close();
    await refused.close();
  });

  group('layout', () {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      for (final (name, size, textScale) in _viewports) {
        testWidgets('${locale.languageCode}: $name', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = textScale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final repo = _Repo();
          final session = StaffSessionCubit(
            signIn: SignInStaffUseCase(repo),
            restore: RestoreStaffUseCase(repo),
            signOut: SignOutStaffUseCase(repo),
          );
          final today = StaffLoadCubit<StaffToday>((_) => repo.today());
          final requests = StaffLoadCubit<List<StaffPaymentRequest>>((_) => repo.paymentRequests());
          final clients = StaffListCubit<StaffClientRow>(GetStaffClientsUseCase(repo).call);
          final events = StaffListCubit<StaffEventRow>(GetStaffEventsUseCase(repo).call);
          final client = StaffLoadCubit<StaffClientDetail>((_) => repo.client(1));
          final event = StaffLoadCubit<StaffEventDetail>((_) => repo.event(9));
          final request = StaffRequestCubit(
            getRequest: GetStaffPaymentRequestUseCase(repo),
            review: ReviewStaffPaymentRequestUseCase(repo),
            id: 5,
          );
          for (final cubit in <Cubit<dynamic>>[session, today, requests, clients, events, request, client, event]) {
            addTearDown(cubit.close);
          }
          await tester.runAsync(() async {
            await session.open();
            await today.load();
            await requests.load();
            await clients.load();
            await events.load();
            await request.load();
            await client.load();
            await event.load();
          });

          Future<void> show(Widget page) async {
            await tester.runAsync(() async {
              await tester.pumpWidget(_app(page, locale));
              await Future<void>.delayed(const Duration(milliseconds: 200));
            });
            await tester.pump();
            expect(tester.takeException(), isNull);
          }

          await show(BlocProvider.value(value: session, child: const StaffLoginScreen()));
          expect(find.byKey(const Key('staff_enter')), findsOneWidget);

          await show(Scaffold(body: StaffTodayView(onOpenPayments: () {}, cubit: today)));
          expect(find.byKey(const Key('staff_today_payments')), findsOneWidget);
          expect(find.byKey(const Key('staff_today_identities')), findsNothing);

          await show(Scaffold(body: BlocProvider.value(value: requests, child: const StaffRequestsList())));
          expect(find.byKey(const Key('staff_request_5')), findsOneWidget);

          await show(Scaffold(body: BlocProvider.value(value: clients, child: StaffClientsList(onOpen: (_) {}))));
          expect(find.byKey(const Key('staff_client_1')), findsOneWidget);
          expect(find.byKey(const Key('staff_more')), findsOneWidget);

          await show(Scaffold(body: BlocProvider.value(value: events, child: StaffEventsList(onOpen: (_) {}))));
          expect(find.byKey(const Key('staff_event_9')), findsOneWidget);

          // A client's page: the long name, the deactivated note, the institution file, the occasions.
          await show(BlocProvider.value(value: client, child: const StaffClientScreen()));
          expect(find.textContaining('أبو شمالة'), findsWidgets);
          await tester.scrollUntilVisible(find.byKey(const Key('staff_event_9')), 200, scrollable: find.byType(Scrollable).first);
          expect(tester.takeException(), isNull);

          await show(BlocProvider.value(value: event, child: const StaffEventScreen()));
          await tester.scrollUntilVisible(
            find.byKey(const Key('staff_event_client')),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.byKey(const Key('staff_event_client')), findsOneWidget);
          await tester.scrollUntilVisible(
            find.textContaining(locale.languageCode == 'ar' ? 'الباقة الذهبية' : 'Gold'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(tester.takeException(), isNull);

          await show(BlocProvider.value(value: request, child: const StaffRequestScreen()));
          expect(find.byKey(const Key('staff_approve')), findsOneWidget);
          expect(find.byKey(const Key('staff_reject')), findsOneWidget);
        });
      }
    }
  });
}

/// A repository whose sign-in the server can end.
class _EndingRepo extends _Repo {
  final end = StreamController<void>.broadcast();

  @override
  Stream<void> get sessionEnded => end.stream;
}
