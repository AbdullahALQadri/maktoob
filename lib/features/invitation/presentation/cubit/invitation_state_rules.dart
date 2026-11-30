part of 'invitation_state.dart';

/// What the wizard's state allows, and its equality.
extension InvitationStateRules on InvitationState {
  /// Review step: the institution's prepaid balance covers the chosen paid
  /// package, so activation deducts credits instead of asking for payment.
  /// (Backend is authoritative; `credits_cover` on save confirms it.)
  bool get creditsCoverSelectedPackage {
    final pkg = selectedPackage;
    final credits = institutionCredits;
    if (institutionId == null || credits == null || pkg == null || pkg.isFree) {
      return false;
    }
    final needed = pkg.isCustom ? (customPackageLimit ?? 0) : (pkg.invitationLimit ?? 0);
    return needed > 0 && credits >= needed;
  }

  /// Check if package limit is exceeded
  bool get isPackageLimitExceeded {
    if (selectedPackage == null) return false;
    // Custom packages: user defines the limit, check against customPackageLimit
    if (selectedPackage!.isCustom) {
      // No limit set yet, or limit < 1, or limit < guest count → invalid
      if (customPackageLimit == null || customPackageLimit! < 1) return true;
      return totalGuestCount > customPackageLimit!;
    }
    if (selectedPackage!.hasUnlimitedInvitations) return false;
    final limit = selectedPackage!.invitationLimit;
    if (limit == null) return false;
    return totalGuestCount > limit;
  }

  /// Required per-type fields that are still empty.
  List<EventTypeFormField> get missingRequiredFormFields {
    return eventTypeFormFields.where((f) {
      if (!f.isRequired) return false;
      final v = eventTypeFormData[f.key];
      if (v == null) return true;
      if (v is String) return v.trim().isEmpty;
      if (v is bool) return f.type == 'checkbox' && !v;
      return false;
    }).toList();
  }

  /// Check if page 2 is complete
  bool get canProceedFromEventDetails {
    // Title is optional: the backend writes one from the occasion's names.
    if (eventDate == null) return false;
    if (eventTime == null) return false;
    // Business types: an end time, when given, must be after the start
    // (on a later last day it may be any time).
    if (selectedEventType?.hasEndTime == true && eventEndTime != null && eventEndDate == null) {
      final start = eventTime!.hour * 60 + eventTime!.minute;
      final end = eventEndTime!.hour * 60 + eventEndTime!.minute;
      if (end <= start) return false;
    }
    // Location is optional
    return true;
  }

  /// Every field, for equality.
  List<Object?> _everything() => [
        // Navigation
        currentStep,
        status,
        // Wizard tracking
        draftEventId,
        // Loading states
        isLoading,
        isLoadingTemplates,
        isLoadingServices,
        isLoadingPackages,
        isLoadingInvoice,
        isLoadingExcel,
        isLoadingCustomPrice,
        isLoadingFormFields,
        // Save states
        isSaving,
        saveSuccess,
        isSaveAsDraft,
        // Error states
        servicesError,
        packagesError,
        invoiceError,
        saveError,
        saveErrorIsFreeTrial,
        institutionId,
        institutionName,
        institutionCredits,
        paidByCredits,
        // Page 1
        availableEventTypes,
        availableEventTypeGroups,
        selectedEventType,
        customEventTypeName,
        availableTemplates,
        selectedTemplate,
        // Page 2
        eventName,
        eventDescription,
        eventDate,
        eventTime,
        eventEndDate,
        eventEndTime,
        selectedVenue,
        customLocation,
        partnerWithGuests,
        rsvpDeadline,
        invitationMessage,
        deliveryMethod,
        requireResponse,
        eventTypeFormFields,
        eventTypeFormData,
        // Preview & AI Generation
        previewImageUrl,
        generatingImageId,
        generatedImageUrl,
        generationError,
        // Page 4
        guests,
        contactsGuests,
        excelGuests,
        manualGuests,
        duplicatePhoneNumbers,
        // Page 5
        availableServices,
        selectedServices,
        // Page 6
        availablePackages,
        freeTrialAvailable,
        suggestedPackageId,
        selectedPackage,
        customPackageLimit,
        customPackagePrice,
        packageValidationError,
        // Page 7
        invoiceSummary,
        savedEventId,
        savedInvoiceTotal,
        whatsappNumber,
        // Results
        invitationId,
        errorMessage,
      ];

  /// Total guest count from all sources
  int get totalGuestCount => guests.length;

  /// The occasion is chosen (the design has its own step now).
  bool get canProceedFromEventType {
    if (selectedEventType == null) return false;
    return !(selectedEventType!.isCustom && (customEventTypeName?.isEmpty ?? true));
  }

  /// Check if page 6 is complete
  bool get canProceedFromPackage {
    if (selectedPackage == null) return false;
    return !isPackageLimitExceeded;
  }
}
