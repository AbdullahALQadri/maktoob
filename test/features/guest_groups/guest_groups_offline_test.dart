import 'package:dartz/dartz.dart' as dartz;
import 'package:flutter_test/flutter_test.dart';
import 'package:maktoob/core/error/exceptions.dart';
import 'package:maktoob/core/error/failures.dart';
import 'package:maktoob/features/guest_groups/presentation/cubit/guest_groups_cubit.dart';
import 'package:maktoob/core/usecases/usecase.dart';
import 'package:maktoob/core/offline/pending_actions_queue.dart';
import 'package:maktoob/core/network/network_info.dart';
import 'package:maktoob/features/guest_groups/data/datasources/guest_groups_remote_data_source.dart';
import 'package:maktoob/features/guest_groups/data/repositories/guest_groups_repository_impl.dart';
import 'package:maktoob/features/guest_groups/domain/entities/guest_group.dart';
import 'package:maktoob/features/guest_groups/domain/usecases/guest_group_usecases.dart';
import 'package:maktoob/features/guest_groups/presentation/cubit/guest_group_cubit.dart';

/// A server that can be reached, or not.
class _Remote implements GuestGroupsRemoteDataSource {
  bool offline = false;
  final calls = <String>[];

  static const _group = GuestGroup(
    id: 3,
    name: 'العائلة',
    guestsCount: 1,
    guests: [GroupGuest(id: 1, name: 'سارة', phone: '0599123456')],
  );

  Future<T> _answer<T>(String call, T value) async {
    if (offline) throw const NoInternetConnectionException();
    calls.add(call);
    return value;
  }

  @override
  Future<GuestGroupsOverview> groups() => _answer('groups', const GuestGroupsOverview(groups: [_group]));

  @override
  Future<GuestGroup> group(int id) => _answer('group', _group);

  @override
  Future<GuestGroup> create(String name, List<GroupGuest> guests) => _answer('create', _group);

  @override
  Future<GuestGroup> rename(int id, String name) => _answer('rename', _group);

  @override
  Future<GuestGroup> addGuests(int id, List<GroupGuest> guests) => _answer('add', _group);

  @override
  Future<GuestGroup> removeGuest(int id, int guestId) => _answer('remove', _group);

  @override
  Future<GuestGroup> updateGuest(int id, int guestId, {int? relationId, String? note}) => _answer('update', _group);

  @override
  Future<GuestGroup> importFile(int id, String path, String fileName) => _answer('import', _group);

  @override
  Future<void> delete(int id) => _answer('delete', null);
}

/// The offline queue, in memory.
class _Queue implements PendingActionsQueue {
  final actions = <PendingAction>[];

  @override
  Future<int> enqueue({
    required String label,
    required String method,
    required String path,
    Map<String, dynamic>? body,
    Map<String, String> labelArgs = const {},
    String owner = 'client',
  }) async {
    actions.add(PendingAction(
      id: actions.length + 1,
      label: label,
      labelArgs: labelArgs,
      method: method,
      path: path,
      body: body,
      idempotencyKey: 'key-${actions.length}',
      status: 'pending',
      attempts: 0,
      lastError: null,
      createdAt: DateTime(2026),
    ));
    return actions.length;
  }

  @override
  Future<List<PendingAction>> all() async => actions;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Network implements NetworkInfo {
  _Network(this.remote);

  final _Remote remote;

  @override
  Future<bool> get isConnected async => !remote.offline;
}


void main() {
  test('a group made with no connection shows at once, waiting, and only once', () async {
    final remote = _Remote();
    final queue = _Queue();
    final repo = GuestGroupsRepositoryImpl(remoteDataSource: remote, networkInfo: _Network(remote), pendingActions: queue);
    final list = GuestGroupsCubit(getGroups: _CachedGroups(repo), createGroup: CreateGuestGroupUseCase(repo));
    await list.load();
    remote.offline = true;

    expect(await list.create('الزملاء'), isNull);
    final waiting = list.state.groups.where((g) => g.pending).toList();
    expect(waiting.single.name, 'الزملاء');
    expect(list.state.groups.map((g) => g.name), ['الزملاء', 'العائلة']);

    // A queued group the server already has (sent, queue not emptied yet) is not doubled.
    await queue.enqueue(label: 'offline_action_group_create', method: 'POST', path: '/guest-groups', body: {'name': 'العائلة'});
    await list.load();
    expect(list.state.groups.map((g) => g.name), ['الزملاء', 'العائلة']);
    await list.close();
  });

  test('without a queue, a change with no connection is a plain network failure', () async {
    final repo = GuestGroupsRepositoryImpl(remoteDataSource: _Remote()..offline = true);
    final result = await repo.rename(3, 'الأهل');
    expect(result.fold((f) => f, (_) => null), isA<NetworkFailure>());
    expect(result.fold((f) => f is QueuedOfflineFailure, (_) => false), isFalse);
  });

  test('a change the phone queued shows at once on the open group', () async {
    final remote = _Remote();
    // Stands in for the repository with its queue: answers "queued" offline.
    final repo = _QueuedWhenOffline(remote);
    final cubit = GuestGroupCubit(
      getGroup: GetGuestGroupUseCase(repo),
      changeGroup: ChangeGuestGroupUseCase(repo),
      deleteGroup: DeleteGuestGroupUseCase(repo),
      groupId: 3,
    );
    await cubit.load();
    remote.offline = true;

    expect(await cubit.addGuest('منى', '0599000111'), isTrue);
    expect(cubit.state.group?.guests.map((g) => g.name), ['سارة', 'منى']);
    expect(cubit.state.message, 'event_queued_offline');

    await cubit.removeGuest(1);
    expect(cubit.state.group?.guests.single.name, 'منى');

    await cubit.rename('الأهل');
    expect(cubit.state.group?.name, 'الأهل');

    await cubit.delete();
    expect(cubit.state.deleted, isTrue);
    expect(repo.queued, ['add', 'remove', 'rename', 'delete']);
    await cubit.close();
  });
}

class _QueuedWhenOffline extends GuestGroupsRepositoryImpl {
  _QueuedWhenOffline(_Remote remote) : super(remoteDataSource: remote);

  final queued = <String>[];

  @override
  Future<dartz.Either<Failure, GuestGroup>> rename(int id, String name) => _queue('rename', () => super.rename(id, name));

  @override
  Future<dartz.Either<Failure, GuestGroup>> addGuests(int id, List<GroupGuest> guests) =>
      _queue('add', () => super.addGuests(id, guests));

  @override
  Future<dartz.Either<Failure, GuestGroup>> removeGuest(int id, int guestId) =>
      _queue('remove', () => super.removeGuest(id, guestId));

  @override
  Future<dartz.Either<Failure, dartz.Unit>> delete(int id) => _queue('delete', () => super.delete(id));

  Future<dartz.Either<Failure, T>> _queue<T>(String name, Future<dartz.Either<Failure, T>> Function() call) async {
    final result = await call();
    if (result.isRight()) return result;
    queued.add(name);
    return const dartz.Left(QueuedOfflineFailure());
  }
}

/// Reads the list like the app does offline: from the last good answer.
class _CachedGroups extends GetGuestGroupsUseCase {
  _CachedGroups(this.repo) : super(repo);

  final GuestGroupsRepositoryImpl repo;

  @override
  Future<dartz.Either<Failure, GuestGroupsOverview>> call(NoParams params) async {
    final remote = repo.remoteDataSource as _Remote;
    final wasOffline = remote.offline;
    remote.offline = false;
    final result = await repo.groups();
    remote.offline = wasOffline;
    return result;
  }
}
