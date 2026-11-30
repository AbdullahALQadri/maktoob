import 'dart:io';

import 'api_consumer.dart';
import 'end_points.dart';

part 'event_wizard_design_api.dart';
part 'event_wizard_billing_api.dart';

/// Service for Event Wizard API calls
class EventWizardApiService with _DesignApi, _BillingApi {
  @override
  final ApiConsumer _apiConsumer;

  EventWizardApiService({required this._apiConsumer});

  // ============================================================
  // PAGE 1: Event Type & Template Selection
  // ============================================================

  /// Get all event types with templates
  Future<Map<String, dynamic>> getEventTypes() async {
    final response = await _apiConsumer.get(Endpoints.wizardEventTypes);
    return response as Map<String, dynamic>;
  }

  /// Ready-made designs for an event type (the public gallery; there is no
  /// wizard templates route).
  Future<Map<String, dynamic>> getTemplatesForEventType(int eventTypeId) async {
    final response = await _apiConsumer.get(
      Endpoints.publicTemplates,
      queryParameters: {'event_type_id': eventTypeId},
    );
    return response as Map<String, dynamic>;
  }

  /// Initialize wizard - creates draft event
  Future<Map<String, dynamic>> initializeWizard({
    int? eventTypeId,
    String? customEventTypeName,
    int? templateId,
    int? institutionId,
  }) async {
    final response = await _apiConsumer.post(
      Endpoints.wizardInitialize,
      body: {
        // Owner / manager creating on behalf of an approved institution.
        'institution_id': ?institutionId,
        'event_type_id': ?eventTypeId,
        'custom_event_type_name': ?customEventTypeName,
        // Designs come from the public gallery (ai_generated_images); the
        // server links a gallery image as the event's design by this key.
        'ai_generated_image_id': ?templateId,
      },
    );
    return response as Map<String, dynamic>;
  }

  // ============================================================
  // PAGE 2: Event Details
  // ============================================================

  static String _dateTime(DateTime d, String? hhmm) {
    final day = d.toIso8601String().split('T')[0];
    return hhmm == null || hhmm.isEmpty ? day : '$day $hhmm';
  }

  /// Save event details
  Future<Map<String, dynamic>> saveEventDetails(
    int eventId, {
    required String titleAr,
    String? titleEn,
    String? descriptionAr,
    String? descriptionEn,
    required DateTime eventDate,
    String? eventTime,
    DateTime? eventEndDate,
    int? venueId,
    String? customVenueNameAr,
    String? customVenueNameEn,
    String? customVenueAddressAr,
    String? customVenueAddressEn,
    double? customVenueLat,
    double? customVenueLng,
    int? partnerCount,
    Map<String, dynamic>? eventTypeFormValues,
  }) async {
    final response = await _apiConsumer.put(
      Endpoints.wizardSaveDetails(eventId),
      body: {
        // Backend unified title_ar/title_en -> title and description_* ->
        // description (migration 2026_07_01); event_date/end_date are datetimes.
        'title': titleAr,
        'description': ?descriptionAr,
        // event_date/end_date are datetimes: send "YYYY-MM-DD HH:MM".
        'event_date': _dateTime(eventDate, eventTime),
        // Always sent: null clears an end the host took away (one day again).
        'end_date': eventEndDate?.toIso8601String().substring(0, 16).replaceFirst('T', ' '),
        'venue_id': ?venueId,
        'custom_venue_name_ar': ?customVenueNameAr,
        'custom_venue_name_en': ?customVenueNameEn,
        'custom_venue_address_ar': ?customVenueAddressAr,
        'custom_venue_address_en': ?customVenueAddressEn,
        'custom_venue_lat': ?customVenueLat,
        'custom_venue_lng': ?customVenueLng,
        'partner_count': ?partnerCount,
        'event_type_form_values': ?eventTypeFormValues,
      },
    );
    return response as Map<String, dynamic>;
  }

  // ============================================================
  // PAGE 4: Guest Management
  // ============================================================

  /// Sync the wizard guest list. The wizard always sends its whole list, so
  /// `replace` lets the server drop guests the host removed (they would
  /// otherwise still be invited at save).
  Future<Map<String, dynamic>> addManualGuests(
    int eventId,
    List<Map<String, String>> guests,
  ) async {
    final response = await _apiConsumer.post(
      Endpoints.wizardGuestsManual(eventId),
      body: {'guests': guests, 'replace': true},
    );
    return response as Map<String, dynamic>;
  }

  /// A short-lived link to the invitation editor (the same editor as the
  /// web), opened inside the app. Raw shape: `{url, editor_base, ...}`.
  Future<String?> getDesignerUrl(int eventId) async {
    final response = await _apiConsumer.get(Endpoints.eventDesignerUrl(eventId));
    if (response is! Map) return null;
    final data = response['data'];
    return (response['url'] ?? (data is Map ? data['url'] : null))?.toString();
  }

  // ============================================================
  // PAGE 4.5: Invitation Configuration
  // ============================================================

  /// Save invitation configuration
  Future<Map<String, dynamic>> saveInvitationConfig(
    int eventId, {
    required String defaultDeliveryMethod,
    String? messageAr,
    String? messageEn,
    String? refusalMessageAr,
    String? refusalMessageEn,
    bool allowCompanions = false,
    int maxCompanions = 0,
    bool requireResponse = true,
    DateTime? responseDeadline,
    bool askReasonEnabled = true,
  }) async {
    final response = await _apiConsumer.put(
      Endpoints.wizardInvitationConfig(eventId),
      body: {
        'default_delivery_method': defaultDeliveryMethod,
        'message_ar': ?messageAr,
        'message_en': ?messageEn,
        'refusal_message_ar': ?refusalMessageAr,
        'refusal_message_en': ?refusalMessageEn,
        'allow_companions': allowCompanions,
        'max_companions': maxCompanions,
        'require_response': requireResponse,
        if (responseDeadline != null)
          'response_deadline': responseDeadline.toIso8601String().split('T')[0],
        'ask_reason_enabled': askReasonEnabled,
      },
    );
    return response as Map<String, dynamic>;
  }

  // ============================================================
  // PAGE 5: Extra Services
  // ============================================================

  /// Get extra services for event
  Future<Map<String, dynamic>> getExtraServices(int eventId) async {
    final response = await _apiConsumer.get(
      Endpoints.wizardServices(eventId),
    );
    return response as Map<String, dynamic>;
  }

  /// Save selected extra services
  Future<Map<String, dynamic>> saveExtraServices(
    int eventId,
    List<int> serviceIds, {
    Map<String, int>? options,
  }) async {
    final response = await _apiConsumer.post(
      Endpoints.wizardServices(eventId),
      body: {
        'service_ids': serviceIds,
        // service id => level id; a service with levels defaults to its cheapest.
        if (options != null && options.isNotEmpty) 'service_options': options,
      },
    );
    return response as Map<String, dynamic>;
  }

}

/// Helper class for file uploads
class _FileParams {
  final File image;
  _FileParams(this.image);
}
