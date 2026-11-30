part of 'event_wizard_api_service.dart';

/// The wizard's packages, invoice, save and activation.
mixin _BillingApi {
  ApiConsumer get _apiConsumer;

  // ============================================================
  // PAGE 6: Packages
  // ============================================================

  /// The packages on offer: for a draft, or (no [eventId]) for the client
  /// before the draft exists, optionally for an institution they create for.
  Future<Map<String, dynamic>> getPackages(int? eventId, {int? institutionId}) async {
    final response = eventId != null
        ? await _apiConsumer.get(Endpoints.wizardPackages(eventId))
        : await _apiConsumer.get(
            Endpoints.wizardClientPackages,
            queryParameters: institutionId == null ? null : {'institution_id': institutionId},
          );
    return response as Map<String, dynamic>;
  }

  /// Select package
  Future<Map<String, dynamic>> selectPackage(
    int eventId, {
    int? packageId,
    bool isCustomPackage = false,
    int? customGuestCount,
    List<int>? customServiceIds,
    List<String>? customChannels,
    List<String>? customFeatures,
  }) async {
    final response = await _apiConsumer.post(
      Endpoints.wizardSelectPackage(eventId),
      body: {
        'package_id': ?packageId,
        'is_custom_package': isCustomPackage,
        'custom_guest_count': ?customGuestCount,
        'custom_service_ids': ?customServiceIds,
        'custom_channels': ?customChannels,
        'custom_features': ?customFeatures,
      },
    );
    return response as Map<String, dynamic>;
  }

  /// Server price of a custom package for [guestCount] invitations. The
  /// same calculation backs the custom package chosen at selectPackage.
  Future<Map<String, dynamic>> calculateCustomPackage(int guestCount) async {
    final response = await _apiConsumer.post(
      Endpoints.customPackageCalculate,
      body: {'guest_count': guestCount},
    );
    return response as Map<String, dynamic>;
  }

  // ============================================================
  // PAGE 7: Invoice & Save
  // ============================================================

  /// Get invoice summary
  Future<Map<String, dynamic>> getInvoiceSummary(int eventId) async {
    final response = await _apiConsumer.get(
      Endpoints.wizardInvoice(eventId),
    );
    return response as Map<String, dynamic>;
  }

  /// Save event (final submission or draft)
  Future<Map<String, dynamic>> saveEvent(
    int eventId, {
    bool isDraft = false,
  }) async {
    final response = await _apiConsumer.post(
      Endpoints.wizardSave(eventId),
      body: {'action': isDraft ? 'draft' : 'save'},
    );
    return response as Map<String, dynamic>;
  }

  /// Get wizard state
  Future<Map<String, dynamic>> getWizardState(int eventId) async {
    final response = await _apiConsumer.get(
      Endpoints.wizardState(eventId),
    );
    return response as Map<String, dynamic>;
  }

  /// Activate event (after payment - converts draft guests to invitations)
  Future<Map<String, dynamic>> activateEvent(int eventId) async {
    final response = await _apiConsumer.post(
      Endpoints.wizardActivate(eventId),
    );
    return response as Map<String, dynamic>;
  }
}
