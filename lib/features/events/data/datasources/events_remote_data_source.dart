import '../../../../core/api/api_consumer.dart';
import '../../../../core/api/end_points.dart';
import '../../../../core/api/event_wizard_api_service.dart';
import '../../../../core/api/paginated_fetch.dart';
import '../../domain/entities/event_entity.dart';
import '../../domain/repositories/events_repository.dart';
import '../models/edit_request_model.dart';
import '../models/event_model.dart';
import '../models/guest_model.dart';

part 'events_remote_writes.dart';

abstract class EventsRemoteDataSource {
  Future<bool> hasPendingPaymentRequest(String eventId);
  Future<List<EventModel>> getEvents();
  Future<EventModel> getEventDetails(String eventId);
  Future<List<GuestModel>> getEventGuests(String eventId);
  Future<EventModel> createEvent(CreateEventParams params);
  Future<EventModel> updateEvent(String eventId, UpdateEventParams params);
  Future<void> deleteEvent(String eventId);
  Future<List<EventModel>> filterEvents({
    String? searchQuery,
    EventStatus? status,
  });
  Future<EditRequestModel> submitEditRequest(
      String eventId, UpdateEventParams params);
  Future<List<EditRequestModel>> getEditRequests(String eventId);

  /// Sends every pending invitation on [method]. Returns `{dispatched, ...}`.
  Future<Map<String, dynamic>> sendInvitations(String eventId, String method);

  /// Adds guests to a live event. Returns `{created, sent, duplicates, invalid_phones, over_limit_count}`.
  Future<Map<String, dynamic>> addGuests(String eventId, List<Map<String, String>> guests);

  Future<void> resendInvitation(String invitationId);
  Future<void> removeInvitation(String invitationId);
}

class EventsRemoteDataSourceImpl implements EventsRemoteDataSource {
  final ApiConsumer apiConsumer;
  final EventWizardApiService? wizardApiService;

  EventsRemoteDataSourceImpl({
    required this.apiConsumer,
    this.wizardApiService,
  });

  /// `GET /payment-requests?status=pending` → `{payment_requests: [{event_id, ...}]}`.
  @override
  Future<bool> hasPendingPaymentRequest(String eventId) async {
    final response = await apiConsumer.get(
      Endpoints.paymentRequests,
      queryParameters: {'status': 'pending', 'per_page': 100},
    );
    final list = response is Map
        ? (response['payment_requests'] ?? response['data'])
        : null;
    if (list is! List) return false;
    return list.any((r) =>
        r is Map &&
        '${r['event_id'] ?? (r['event'] is Map ? r['event']['id'] : '')}' == eventId);
  }

  @override
  Future<List<EventModel>> getEvents() async {
    return _fetchAllEvents(const {});
  }

  /// GET /events returns the raw Laravel paginator ({data, current_page,
  /// last_page, ...}). Walk every page (bounded) so hosts with more events
  /// than one page don't silently lose the rest.
  Future<List<EventModel>> _fetchAllEvents(Map<String, dynamic> query) {
    return Pagination.fetchAll(
      apiConsumer,
      Endpoints.events,
      query: query,
      perPage: 50,
      maxPages: 20,
      parse: EventModel.fromJson,
    );
  }

  @override
  Future<EventModel> getEventDetails(String eventId) async {
    final response =
        await apiConsumer.get(Endpoints.event(int.parse(eventId)));
    // API returns {"event": {...}} for single event details
    final json = Map<String, dynamic>.from((response['event'] ?? response['data']) as Map);
    // Door attendance lives in GET /events/{id}/statistics
    // ({statistics: {checked_in, checked_in_companions, attendees}}).
    // Best effort: details still load if it fails.
    try {
      final stats = await apiConsumer.get(Endpoints.eventStatistics(int.parse(eventId)));
      final s = stats is Map ? (stats['statistics'] ?? stats['data']) : null;
      if (s is Map) json.addAll(mergeDoorStatistics(s));
    } catch (_) {}
    return EventModel.fromJson(json);
  }

  /// The statistics fields that override the event payload.
  /// Also maps the RSVP counts, which the event payload doesn't carry.
  static Map<String, dynamic> mergeDoorStatistics(Map stats) {
    int n(String k) => stats[k] is num ? (stats[k] as num).toInt() : int.tryParse('${stats[k]}') ?? 0;
    return {
      for (final k in const ['checked_in', 'checked_in_companions', 'attendees', 'attending_companions'])
        if (stats[k] != null) k: stats[k],
      if (stats['responded'] != null) 'responses': n('responded'),
      if (stats['attending'] != null) 'attending': n('attending'),
      if (stats['not_attending'] != null) 'declined': n('not_attending'),
      if (stats['total_invitations'] != null)
        'pending': (n('total_invitations') - n('responded')).clamp(0, 1 << 30),
    };
  }

  @override
  Future<List<GuestModel>> getEventGuests(String eventId) {
    // GET /events/{id}/invitations is a Resource collection
    // ({data, links, meta{last_page}}, 15 per page by default). Walk the
    // pages so hosts with large guest lists see every guest.
    return Pagination.fetchAll(
      apiConsumer,
      Endpoints.eventInvitations(int.parse(eventId)),
      perPage: 200,
      maxPages: 50,
      parse: GuestModel.fromJson,
    );
  }

  @override
  Future<EventModel> createEvent(CreateEventParams params) => _createEventImpl(params);

  @override
  Future<EventModel> updateEvent(
      String eventId, UpdateEventParams params) => _updateEventImpl(eventId, params);

  @override
  Future<void> deleteEvent(String eventId) async {
    await apiConsumer.delete(Endpoints.event(int.parse(eventId)));
  }

  @override
  Future<List<EventModel>> filterEvents({
    String? searchQuery,
    EventStatus? status,
  }) async {
    final queryParams = <String, dynamic>{};
    if (searchQuery != null && searchQuery.isNotEmpty) {
      queryParams['search'] = searchQuery;
    }
    if (status != null) {
      queryParams['status'] = status.apiValue;
    }
    return _fetchAllEvents(queryParams);
  }

  @override
  Future<EditRequestModel> submitEditRequest(
      String eventId, UpdateEventParams params) => _submitEditRequestImpl(eventId, params);

  @override
  Future<List<EditRequestModel>> getEditRequests(String eventId) async {
    final response = await apiConsumer.get(
      Endpoints.eventEditRequests(int.parse(eventId)),
    );
    final data = response['data'] as List? ?? [];
    return data.map((e) => EditRequestModel.fromJson(e)).toList();
  }

  String _formatDateTimeForApi(DateTime date) {
    return '${date.toIso8601String().split('T')[0]} ${_formatTimeForApi(date)}';
  }

  String _formatTimeForApi(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Future<Map<String, dynamic>> sendInvitations(String eventId, String method) async {
    final response = await apiConsumer.post(
      Endpoints.eventSendInvitations(int.parse(eventId)),
      body: {'delivery_method': method},
    );
    return Map<String, dynamic>.from(response as Map);
  }

  @override
  Future<Map<String, dynamic>> addGuests(String eventId, List<Map<String, String>> guests) async {
    final response = await apiConsumer.post(
      Endpoints.eventGuestsAdd(int.parse(eventId)),
      body: {'guests': guests},
    );
    return Map<String, dynamic>.from(response as Map);
  }

  @override
  Future<void> resendInvitation(String invitationId) async {
    await apiConsumer.post(Endpoints.invitationResend(int.parse(invitationId)));
  }

  @override
  Future<void> removeInvitation(String invitationId) async {
    await apiConsumer.delete(Endpoints.invitation(int.parse(invitationId)));
  }
}
