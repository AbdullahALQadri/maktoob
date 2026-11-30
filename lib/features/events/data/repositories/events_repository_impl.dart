import 'package:dartz/dartz.dart';
import '../../../../core/api/end_points.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/offline/pending_actions_queue.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/edit_request_entity.dart';
import '../../domain/entities/event_entity.dart';
import '../../domain/entities/guest_entity.dart';
import '../../domain/repositories/events_repository.dart';
import '../datasources/events_local_data_source.dart';
import '../models/event_model.dart';
import '../datasources/events_remote_data_source.dart';

part 'events_repository_edits.dart';

class EventsRepositoryImpl implements EventsRepository {
  final EventsRemoteDataSource remoteDataSource;
  final EventsLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  /// Guest actions taken with no connection wait here and are sent later.
  final PendingActionsQueue? pendingActions;

  EventsRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
    this.pendingActions,
  });

  @override
  Future<Either<Failure, List<EventEntity>>> getEvents() async {
    if (await networkInfo.isConnected) {
      try {
        final remoteEvents = await remoteDataSource.getEvents();
        await localDataSource.cacheEvents(remoteEvents);
        return Right(remoteEvents.map((e) => e.toEntity()).toList());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      try {
        final localEvents = await localDataSource.getCachedEvents();
        return Right(localEvents.map((e) => e.toEntity()).toList());
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      }
    }
  }

  @override
  Future<Either<Failure, EventEntity>> getEventDetails(String eventId) async {
    if (await networkInfo.isConnected) {
      try {
        final event = await remoteDataSource.getEventDetails(eventId);
        return Right(event.toEntity());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      try {
        final event = await localDataSource.getCachedEvent(eventId);
        if (event != null) {
          return Right(event.toEntity());
        } else {
          return const Left(CacheFailure(message: 'Event not found in cache'));
        }
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      }
    }
  }

  @override
  Future<Either<Failure, List<GuestEntity>>> getEventGuests(
      String eventId) async {
    if (await networkInfo.isConnected) {
      try {
        final guests = await remoteDataSource.getEventGuests(eventId);
        return Right(guests.map((g) => g.toEntity()).toList());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, EventEntity>> createEvent(
      CreateEventParams params) async {
    if (await networkInfo.isConnected) {
      try {
        final event = await remoteDataSource.createEvent(params);
        return Right(event.toEntity());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, EventEntity>> updateEvent(
      String eventId, UpdateEventParams params) async {
    if (await networkInfo.isConnected) {
      try {
        final event = await remoteDataSource.updateEvent(eventId, params);
        return Right(event.toEntity());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteEvent(String eventId) async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDataSource.deleteEvent(eventId);
        return const Right(null);
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, List<EventEntity>>> filterEvents({
    String? searchQuery,
    EventStatus? status,
  }) => _filterEventsImpl(searchQuery: searchQuery, status: status);

  @override
  Future<Either<Failure, List<EventEntity>>> getCachedEvents() async {
    try {
      final events = await localDataSource.getCachedEvents();
      return Right(events.map((e) => e.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, EditRequestEntity>> submitEditRequest(
      String eventId, UpdateEventParams params) => _submitEditRequestImpl(eventId, params);

  @override
  Future<bool> hasPendingPaymentRequest(String eventId) async {
    try {
      return await remoteDataSource.hasPendingPaymentRequest(eventId);
    } catch (_) {
      // Unknown: show the pay action; the backend 422s a duplicate anyway.
      return false;
    }
  }

  @override
  Future<Either<Failure, List<EditRequestEntity>>> getEditRequests(
      String eventId) => _getEditRequestsImpl(eventId);

  @override
  Future<Either<Failure, Map<String, dynamic>>> sendInvitations(String eventId, String method) =>
      _guard(() => remoteDataSource.sendInvitations(eventId, method));

  @override
  Future<Either<Failure, Map<String, dynamic>>> addGuests(
          String eventId, List<Map<String, String>> guests) =>
      _guard(() => remoteDataSource.addGuests(eventId, guests));

  @override
  Future<Either<Failure, void>> resendInvitation(String invitationId) => _guardOrQueue(
        () => remoteDataSource.resendInvitation(invitationId),
        label: 'offline_action_resend_invitation',
        method: 'POST',
        path: Endpoints.invitationResend(int.parse(invitationId)),
      );

  @override
  Future<Either<Failure, void>> removeInvitation(String invitationId) => _guardOrQueue(
        () => remoteDataSource.removeInvitation(invitationId),
        label: 'offline_action_remove_invitation',
        method: 'DELETE',
        path: Endpoints.invitation(int.parse(invitationId)),
      );

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() call) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
    try {
      return Right(await call());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
