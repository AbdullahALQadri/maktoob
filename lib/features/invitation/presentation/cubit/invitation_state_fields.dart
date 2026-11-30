part of 'invitation_state.dart';

/// Main state for the invitation feature
class InvitationState extends Equatable {
  // Navigation
  final InvitationStep currentStep;
  final InvitationStatus status;

  // Wizard tracking (from API after initialization)
  final int? draftEventId;

  // Loading states
  final bool isLoading;
  final bool isLoadingTemplates;
  final bool isLoadingServices;
  final bool isLoadingPackages;
  final bool isLoadingInvoice;
  final bool isLoadingExcel;
  final bool isLoadingCustomPrice;
  final bool isLoadingFormFields;

  // Save states
  final bool isSaving;
  final bool saveSuccess;
  final bool isSaveAsDraft;

  // Error states
  final String? servicesError;
  final String? packagesError;
  final String? invoiceError;
  final String? saveError;

  /// True when [saveError] is the backend's "free trial already used"
  /// refusal (422 errors.status), so the UI offers "choose a package".
  final bool saveErrorIsFreeTrial;

  /// Institution the event is created for (null = personal account).
  final int? institutionId;
  final String? institutionName;

  /// Known prepaid credit balance of that institution (owner only).
  final int? institutionCredits;

  /// The save response said the institution's credits pay for it, and the
  /// event was activated without the payment flow.
  final bool paidByCredits;

  // Page 1: Event Type Selection
  final List<EventType> availableEventTypes;
  final List<EventTypeGroup> availableEventTypeGroups;
  final EventType? selectedEventType;
  final String? customEventTypeName;
  final List<DesignTemplate> availableTemplates;
  final DesignTemplate? selectedTemplate;

  // Page 2: Event Details
  final String? eventName;
  final String? eventDescription;
  final DateTime? eventDate;
  final TimeOfDay? eventTime;
  final DateTime? eventEndDate;
  final TimeOfDay? eventEndTime;
  final WizardVenue? selectedVenue;
  final EventLocation? customLocation;
  final int? partnerWithGuests;

  /// RSVP settings (optional): last day guests can answer, and a personal
  /// message shown on the invitation page.
  final DateTime? rsvpDeadline;
  final String? invitationMessage;

  /// How invitations go out (`whatsapp` | `email`) and whether guests are
  /// asked to confirm attendance.
  final String deliveryMethod;
  final bool requireResponse;
  final List<EventTypeFormField> eventTypeFormFields;
  final Map<String, dynamic> eventTypeFormData;

  // Preview & AI Generation
  final String? previewImageUrl;
  final int? generatingImageId;
  final String? generatedImageUrl;
  final String? generationError;

  // Page 4: Guest Management
  final List<GuestInfo> guests;
  final List<GuestInfo> contactsGuests;
  final List<GuestInfo> excelGuests;
  final List<GuestInfo> manualGuests;
  final Set<String> duplicatePhoneNumbers;

  // Page 5: Extra Services
  final List<ExtraService> availableServices;
  final List<ExtraService> selectedServices;

  // Page 6: Package Selection
  final List<WizardPackage> availablePackages;

  /// Backend `free_trial_available`: this phone has not used its one free
  /// invitation yet.
  final bool freeTrialAvailable;

  /// Backend `suggested_package_id`: cheapest package that fits all guests.
  final int? suggestedPackageId;
  final WizardPackage? selectedPackage;
  final int? customPackageLimit;
  final double? customPackagePrice;
  final bool packageValidationError;

  // Page 7: Invoice
  final InvoiceSummary? invoiceSummary;
  final String? savedEventId;
  /// The backend's own invoice total from the final save (authoritative).
  final double? savedInvoiceTotal;
  final String? whatsappNumber;

  // Results & Errors
  final String? invitationId;
  final String? errorMessage;

  const InvitationState({
    // Navigation
    this.currentStep = InvitationStep.details,
    this.status = InvitationStatus.initial,
    // Wizard tracking
    this.draftEventId,
    // Loading states
    this.isLoading = false,
    this.isLoadingTemplates = false,
    this.isLoadingServices = false,
    this.isLoadingPackages = false,
    this.isLoadingInvoice = false,
    this.isLoadingExcel = false,
    this.isLoadingCustomPrice = false,
    this.isLoadingFormFields = false,
    // Save states
    this.isSaving = false,
    this.saveSuccess = false,
    this.isSaveAsDraft = false,
    // Error states
    this.servicesError,
    this.packagesError,
    this.invoiceError,
    this.saveError,
    this.saveErrorIsFreeTrial = false,
    this.institutionId,
    this.institutionName,
    this.institutionCredits,
    this.paidByCredits = false,
    // Page 1
    this.availableEventTypes = const [],
    this.availableEventTypeGroups = const [],
    this.selectedEventType,
    this.customEventTypeName,
    this.availableTemplates = const [],
    this.selectedTemplate,
    // Page 2
    this.eventName,
    this.eventDescription,
    this.eventDate,
    this.eventTime,
    this.eventEndDate,
    this.eventEndTime,
    this.selectedVenue,
    this.customLocation,
    this.partnerWithGuests,
    this.rsvpDeadline,
    this.invitationMessage,
    this.deliveryMethod = 'whatsapp',
    this.requireResponse = true,
    this.eventTypeFormFields = const [],
    this.eventTypeFormData = const {},
    // Preview & AI Generation
    this.previewImageUrl,
    this.generatingImageId,
    this.generatedImageUrl,
    this.generationError,
    // Page 4
    this.guests = const [],
    this.contactsGuests = const [],
    this.excelGuests = const [],
    this.manualGuests = const [],
    this.duplicatePhoneNumbers = const {},
    // Page 5
    this.availableServices = const [],
    this.selectedServices = const [],
    // Page 6
    this.availablePackages = const [],
    this.freeTrialAvailable = true,
    this.suggestedPackageId,
    this.selectedPackage,
    this.customPackageLimit,
    this.customPackagePrice,
    this.packageValidationError = false,
    // Page 7
    this.invoiceSummary,
    this.savedEventId,
    this.savedInvoiceTotal,
    this.whatsappNumber,
    // Results
    this.invitationId,
    this.errorMessage,
  });

  /// Initial state
  factory InvitationState.initial() => const InvitationState();

  // ============ Validation Helpers ============

  // ============ Legacy Getters (backward compatibility) ============

  @override
  List<Object?> get props => _everything();
}
