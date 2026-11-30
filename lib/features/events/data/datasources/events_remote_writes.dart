part of 'events_remote_data_source.dart';

/// Creating and changing an event.
extension EventsRemoteWrites on EventsRemoteDataSourceImpl {
  Future<EventModel> _createEventImpl(CreateEventParams params) async {
    if (wizardApiService != null) {
      // Step 1: Initialize wizard
      final initResponse = await wizardApiService!.initializeWizard(
        eventTypeId: params.eventTypeId,
        templateId: params.templateId,
      );
      final eventId = initResponse['data']['event_id'] as int;

      // Step 2: Save event details
      await wizardApiService!.saveEventDetails(
        eventId,
        titleAr: params.name,
        eventDate: params.eventDate,
        eventTime: _formatTimeForApi(params.eventDate),
        venueId: params.venueId,
        customVenueNameAr: params.venue,
        customVenueAddressAr: params.venueAddress,
      );

      // Step 3: Add guests if any
      if (params.guests != null && params.guests!.isNotEmpty) {
        await wizardApiService!.addManualGuests(
          eventId,
          params.guests!
              .map((g) => {'name': g.name, 'phone': g.phone})
              .toList(),
        );
      }

      // Step 4: Save invitation config
      await wizardApiService!.saveInvitationConfig(
        eventId,
        defaultDeliveryMethod: 'whatsapp',
        allowCompanions: params.allowCompanions,
        maxCompanions: params.maxCompanions,
      );

      // Step 5: Select package if provided
      if (params.packageId != null) {
        await wizardApiService!
            .selectPackage(eventId, packageId: params.packageId);
      }

      // Step 6: Save as draft
      final saveResponse =
          await wizardApiService!.saveEvent(eventId, isDraft: true);

      return EventModel.fromJson(
          saveResponse['data']['event'] ?? saveResponse['data']);
    }

    // Fallback: direct API call
    final response = await apiConsumer.post(
      Endpoints.events,
      body: {
        'title_ar': params.name,
        'event_date':
            params.eventDate.toIso8601String().split('T')[0],
        'event_time': _formatTimeForApi(params.eventDate),
        if (params.venueId != null) 'venue_id': params.venueId,
        if (params.venue.isNotEmpty) 'custom_venue_name_ar': params.venue,
        if (params.venueAddress != null)
          'custom_venue_address_ar': params.venueAddress,
        if (params.description != null)
          'description_ar': params.description,
      },
    );
    return EventModel.fromJson(response['data']);
  }

  Future<EventModel> _updateEventImpl(
      String eventId, UpdateEventParams params) async {
    final response = await apiConsumer.put(
      Endpoints.event(int.parse(eventId)),
      body: {
        if (params.name != null) 'title': params.name,
        if (params.venueId != null) 'venue_id': params.venueId,
        if (params.venue != null) 'custom_venue_name_ar': params.venue,
        if (params.venueAddress != null)
          'custom_venue_address_ar': params.venueAddress,
        if (params.description != null) 'description': params.description,
        if (params.eventDate != null)
          // Date + time; a date-only value reset the time to 00:00.
          'event_date': _formatDateTimeForApi(params.eventDate!),
        if (params.rsvpDeadline != null)
          'response_deadline':
              params.rsvpDeadline!.toIso8601String().split('T')[0],
        if (params.status != null) 'status': params.status!.apiValue,
        if (params.maxCompanions != null)
          'max_companions': params.maxCompanions,
        if (params.allowCompanions != null) 'allow_companions': params.allowCompanions,
        if (params.occasionAnswers != null) 'event_type_form_values': params.occasionAnswers,
      },
    );
    // API returns {"event": {...}} for update response
    return EventModel.fromJson(response['event'] ?? response['data']);
  }

  Future<EditRequestModel> _submitEditRequestImpl(
      String eventId, UpdateEventParams params) async {
    final body = <String, dynamic>{};
    if (params.name != null) body['name'] = params.name;
    if (params.venue != null) body['venue'] = params.venue;
    if (params.venueAddress != null) {
      body['venue_address'] = params.venueAddress;
    }
    if (params.description != null) {
      body['description'] = params.description;
    }
    if (params.eventDate != null) {
      body['event_date'] = _formatDateTimeForApi(params.eventDate!);
    }
    if (params.maxCompanions != null) {
      body['max_companions'] = params.maxCompanions;
    }
    if (params.allowCompanions != null) {
      body['allow_companions'] = params.allowCompanions;
    }
    if (params.rsvpDeadline != null) {
      body['rsvp_deadline'] =
          params.rsvpDeadline!.toIso8601String().split('T')[0];
    }

    final response = await apiConsumer.post(
      Endpoints.eventEditRequests(int.parse(eventId)),
      body: body,
    );
    return EditRequestModel.fromJson(response['data']);
  }
}
