part of 'invitation_state.dart';

/// A new state with some fields changed.
extension InvitationStateCopy on InvitationState {
  /// Copy with method for immutable state updates
  InvitationState copyWith({
    // Navigation
    InvitationStep? currentStep,
    InvitationStatus? status,
    // Wizard tracking
    int? draftEventId,
    // Loading states
    bool? isLoading,
    bool? isLoadingTemplates,
    bool? isLoadingServices,
    bool? isLoadingPackages,
    bool? isLoadingInvoice,
    bool? isLoadingExcel,
    bool? isLoadingCustomPrice,
    bool? isLoadingFormFields,
    // Save states
    bool? isSaving,
    bool? saveSuccess,
    bool? isSaveAsDraft,
    // Error states
    String? servicesError,
    String? packagesError,
    String? invoiceError,
    String? saveError,
    bool saveErrorIsFreeTrial = false,
    int? institutionId,
    String? institutionName,
    int? institutionCredits,
    bool clearInstitution = false,
    bool? paidByCredits,
    // Page 1
    List<EventType>? availableEventTypes,
    List<EventTypeGroup>? availableEventTypeGroups,
    EventType? selectedEventType,
    String? customEventTypeName,
    List<DesignTemplate>? availableTemplates,
    DesignTemplate? selectedTemplate,
    // Page 2
    String? eventName,
    String? eventDescription,
    DateTime? eventDate,
    TimeOfDay? eventTime,
    DateTime? eventEndDate,
    TimeOfDay? eventEndTime,
    bool clearEventEndDate = false,
    WizardVenue? selectedVenue,
    EventLocation? customLocation,
    int? partnerWithGuests,
    DateTime? rsvpDeadline,
    bool clearRsvpDeadline = false,
    String? invitationMessage,
    String? deliveryMethod,
    bool? requireResponse,
    List<EventTypeFormField>? eventTypeFormFields,
    Map<String, dynamic>? eventTypeFormData,
    // Preview & AI Generation
    String? previewImageUrl,
    int? generatingImageId,
    String? generatedImageUrl,
    String? generationError,
    bool clearGeneratedImage = false,
    bool clearGenerationError = false,
    // Page 4
    List<GuestInfo>? guests,
    List<GuestInfo>? contactsGuests,
    List<GuestInfo>? excelGuests,
    List<GuestInfo>? manualGuests,
    Set<String>? duplicatePhoneNumbers,
    // Page 5
    List<ExtraService>? availableServices,
    List<ExtraService>? selectedServices,
    // Page 6
    List<WizardPackage>? availablePackages,
    bool? freeTrialAvailable,
    int? suggestedPackageId,
    WizardPackage? selectedPackage,
    int? customPackageLimit,
    double? customPackagePrice,
    bool? packageValidationError,
    // Page 7
    InvoiceSummary? invoiceSummary,
    String? savedEventId,
    double? savedInvoiceTotal,
    String? whatsappNumber,
    // Results
    String? invitationId,
    String? errorMessage,
    // Clear flags
    bool clearSelectedEventType = false,
    bool clearSelectedTemplate = false,
    bool clearSelectedVenue = false,
    bool clearCustomLocation = false,
    bool clearPartnerWithGuests = false,
    bool clearSelectedPackage = false,
    bool clearError = false,
  }) {
    return InvitationState(
      // Navigation
      currentStep: currentStep ?? this.currentStep,
      status: status ?? this.status,
      // Wizard tracking
      draftEventId: draftEventId ?? this.draftEventId,
      // Loading states
      isLoading: isLoading ?? this.isLoading,
      isLoadingTemplates: isLoadingTemplates ?? this.isLoadingTemplates,
      isLoadingServices: isLoadingServices ?? this.isLoadingServices,
      isLoadingPackages: isLoadingPackages ?? this.isLoadingPackages,
      isLoadingInvoice: isLoadingInvoice ?? this.isLoadingInvoice,
      isLoadingExcel: isLoadingExcel ?? this.isLoadingExcel,
      isLoadingCustomPrice: isLoadingCustomPrice ?? this.isLoadingCustomPrice,
      isLoadingFormFields: isLoadingFormFields ?? this.isLoadingFormFields,
      // Save states
      isSaving: isSaving ?? this.isSaving,
      saveSuccess: saveSuccess ?? this.saveSuccess,
      isSaveAsDraft: isSaveAsDraft ?? this.isSaveAsDraft,
      // Error states
      servicesError: servicesError,
      packagesError: packagesError,
      invoiceError: invoiceError,
      saveError: saveError,
      saveErrorIsFreeTrial: saveError != null && saveErrorIsFreeTrial,
      institutionId: clearInstitution ? null : (institutionId ?? this.institutionId),
      institutionName: clearInstitution ? null : (institutionName ?? this.institutionName),
      institutionCredits:
          clearInstitution ? null : (institutionCredits ?? this.institutionCredits),
      paidByCredits: paidByCredits ?? this.paidByCredits,
      // Page 1
      availableEventTypes: availableEventTypes ?? this.availableEventTypes,
      availableEventTypeGroups:
          availableEventTypeGroups ?? this.availableEventTypeGroups,
      selectedEventType: clearSelectedEventType
          ? null
          : (selectedEventType ?? this.selectedEventType),
      customEventTypeName: customEventTypeName ?? this.customEventTypeName,
      availableTemplates: availableTemplates ?? this.availableTemplates,
      selectedTemplate: clearSelectedTemplate
          ? null
          : (selectedTemplate ?? this.selectedTemplate),
      // Page 2
      eventName: eventName ?? this.eventName,
      eventDescription: eventDescription ?? this.eventDescription,
      eventDate: eventDate ?? this.eventDate,
      eventTime: eventTime ?? this.eventTime,
      eventEndDate: clearEventEndDate ? null : (eventEndDate ?? this.eventEndDate),
      eventEndTime: eventEndTime ?? this.eventEndTime,
      selectedVenue:
          clearSelectedVenue ? null : (selectedVenue ?? this.selectedVenue),
      customLocation:
          clearCustomLocation ? null : (customLocation ?? this.customLocation),
      partnerWithGuests:
          clearPartnerWithGuests ? null : (partnerWithGuests ?? this.partnerWithGuests),
      rsvpDeadline: clearRsvpDeadline ? null : (rsvpDeadline ?? this.rsvpDeadline),
      invitationMessage: invitationMessage ?? this.invitationMessage,
      deliveryMethod: deliveryMethod ?? this.deliveryMethod,
      requireResponse: requireResponse ?? this.requireResponse,
      eventTypeFormFields: eventTypeFormFields ?? this.eventTypeFormFields,
      eventTypeFormData: eventTypeFormData ?? this.eventTypeFormData,
      // Preview & AI Generation
      previewImageUrl: previewImageUrl ?? this.previewImageUrl,
      generatingImageId: generatingImageId ?? this.generatingImageId,
      generatedImageUrl: clearGeneratedImage
          ? null
          : (generatedImageUrl ?? this.generatedImageUrl),
      generationError: clearGenerationError
          ? null
          : (generationError ?? this.generationError),
      // Page 4
      guests: guests ?? this.guests,
      contactsGuests: contactsGuests ?? this.contactsGuests,
      excelGuests: excelGuests ?? this.excelGuests,
      manualGuests: manualGuests ?? this.manualGuests,
      duplicatePhoneNumbers:
          duplicatePhoneNumbers ?? this.duplicatePhoneNumbers,
      // Page 5
      availableServices: availableServices ?? this.availableServices,
      selectedServices: selectedServices ?? this.selectedServices,
      // Page 6
      availablePackages: availablePackages ?? this.availablePackages,
      freeTrialAvailable: freeTrialAvailable ?? this.freeTrialAvailable,
      suggestedPackageId: suggestedPackageId ?? this.suggestedPackageId,
      selectedPackage: clearSelectedPackage
          ? null
          : (selectedPackage ?? this.selectedPackage),
      customPackageLimit: customPackageLimit ?? this.customPackageLimit,
      customPackagePrice: customPackagePrice ?? this.customPackagePrice,
      packageValidationError:
          packageValidationError ?? this.packageValidationError,
      // Page 7
      invoiceSummary: invoiceSummary ?? this.invoiceSummary,
      savedEventId: savedEventId ?? this.savedEventId,
      savedInvoiceTotal: savedInvoiceTotal ?? this.savedInvoiceTotal,
      whatsappNumber: whatsappNumber ?? this.whatsappNumber,
      // Results
      invitationId: invitationId ?? this.invitationId,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
