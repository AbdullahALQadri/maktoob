part of 'events_repository_impl.dart';

/// Filtering, edit requests and the writes that may be queued offline.
extension EventsRepositoryEdits on EventsRepositoryImpl {
  Future<Either<Failure, List<EventEntity>>> _filterEventsImpl({
    String? searchQuery,
    EventStatus? status,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final events = await remoteDataSource.filterEvents(
          searchQuery: searchQuery,
          status: status,
        );
        return Right(events.map((e) => e.toEntity()).toList());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      try {
        final localEvents = await localDataSource.getCachedEvents();
        final filteredEvents = localEvents.where((event) {
          final matchesSearch = searchQuery == null ||
              searchQuery.isEmpty ||
              event.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
              event.type.toLowerCase().contains(searchQuery.toLowerCase()) ||
              event.venue.toLowerCase().contains(searchQuery.toLowerCase());

          final matchesStatus = status == null || event.status == status;

          return matchesSearch && matchesStatus;
        }).toList();

        return Right(filteredEvents.map((e) => e.toEntity()).toList());
      } on CacheException catch (e) {
        return Left(CacheFailure(message: e.message));
      }
    }
  }

  Future<Either<Failure, EditRequestEntity>> _submitEditRequestImpl(
      String eventId, UpdateEventParams params) async {
    if (await networkInfo.isConnected) {
      try {
        final request =
            await remoteDataSource.submitEditRequest(eventId, params);
        return Right(request.toEntity());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  Future<Either<Failure, List<EditRequestEntity>>> _getEditRequestsImpl(
      String eventId) async {
    if (await networkInfo.isConnected) {
      try {
        final requests = await remoteDataSource.getEditRequests(eventId);
        return Right(requests.map((r) => r.toEntity()).toList());
      } on ServerException catch (e) {
        return Left(ServerFailure(message: e.message));
      } catch (e) {
        return Left(ServerFailure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  /// Like [_guard], but with no connection the action is queued and sent
  /// when it returns ([QueuedOfflineFailure] tells the screen so).
  Future<Either<Failure, void>> _guardOrQueue(
    Future<void> Function() call, {
    required String label,
    required String method,
    required String path,
  }) async {
    final queue = pendingActions;
    Future<Either<Failure, void>> queued() async {
      await queue!.enqueue(label: label, method: method, path: path);
      return const Left(QueuedOfflineFailure());
    }

    if (queue != null && !await networkInfo.isConnected) return queued();
    try {
      await call();
      return const Right(null);
    } on NoInternetConnectionException {
      return queue != null ? queued() : const Left(NetworkFailure(message: 'No internet connection'));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
