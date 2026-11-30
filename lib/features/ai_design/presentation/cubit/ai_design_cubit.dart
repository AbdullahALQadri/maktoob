import 'dart:async';
import 'dart:developer' as dev;
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/services/fcm_service.dart';
import '../../data/models/ai_image_model.dart';
import '../../data/models/design_allowance_model.dart';
import '../../data/repositories/ai_design_repository.dart';
import 'ai_design_state.dart';

part 'ai_design_cubit_progress.dart';

class AiDesignCubit extends Cubit<AiDesignState> {
  final AiDesignRepository _repo;
  final FcmService? _fcm;
  final int eventId;
  final int eventTypeId;

  /// Event title chosen on the previous wizard page — pre-fills the AI form's
  /// "event title" field instead of re-asking for it.
  final String? initialEventTitle;

  /// Error code surfaced when the status endpoint answers 404 while polling.
  static const notFoundError = 'not_found';

  Timer? _pollingTimer;
  int  _elapsedSeconds   = 0;
  bool _waitingForPrompt = true;
  bool _isFetching       = false; // guard against overlapping poll requests
  StreamSubscription<Map<String, dynamic>>? _fcmSub;
  int? _trackedImageId; // the imageId the FCM listener should watch for

  // Snapshot taken when the user kicks off generation; used to label the
  // result screens (style chip, etc.) since the AiDesignReady state is gone
  // by the time we emit AiImageCompleted.
  String? _trackedStyleTitle;

  /// Latest designs-left figure from the server (load, every poll, refusals).
  DesignAllowanceModel? _allowance;

  AiDesignCubit({
    required AiDesignRepository repository,
    required this.eventId,
    required this.eventTypeId,
    FcmService? fcmService,
    this.initialEventTitle,
  })  : _repo = repository,
        _fcm  = fcmService,
        super(const AiDesignInitial()) {
    _fcmSub = _fcm?.messageStream.listen(_onFcmPayload);
  }

  // ──────────────────────────────────────────────────────────────
  // Load
  // ──────────────────────────────────────────────────────────────

  Future<void> load() async {
    emit(const AiDesignLoading());
    try {
      final gallery = await _repo.getGalleryImages(eventTypeId);
      final fields  = await _repo.getFormFields(eventTypeId);
      // Pre-fill the event title carried over from the previous wizard page.
      final values = <String, String>{};
      final title = (initialEventTitle ?? '').trim();
      if (title.isNotEmpty) values['event_title'] = title;
      emit(AiDesignReady(
        galleryImages: gallery,
        formFields: fields,
        formValues: values,
        allowance: _allowance,
      ));
    } catch (e) {
      emit(AiDesignError(e.toString()));
    }
    unawaited(_refreshAllowance());
  }

  /// Non-fatal: an older backend has no allowance and the bar stays as before.
  Future<void> _refreshAllowance() async {
    try {
      final allowance = await _repo.getAllowance(eventId);
      if (isClosed || allowance == null) return;
      _allowance = allowance;
      final s = _ready;
      if (s != null) emit(s.copyWith(allowance: allowance));
    } catch (e) {
      dev.log('Allowance fetch failed: $e', name: 'AiDesignCubit');
    }
  }

  // ──────────────────────────────────────────────────────────────
  // Page 1 interactions
  // ──────────────────────────────────────────────────────────────

  void selectImage(AiImageModel image) {
    final s = _ready;
    if (s == null) return;
    if (s.selectedImageId == image.id) {
      emit(s.copyWith(clearSelectedImage: true));
    } else {
      emit(s.copyWith(selectedImageId: image.id, selectedBasePrompt: image.prompt));
    }
  }

  void switchTab(int tab) {
    final s = _ready;
    if (s == null) return;
    emit(s.copyWith(
      activeTab:  tab,
      clearError: true,
    ));
  }

  void updateFormValue(String key, String value) {
    final s = _ready;
    if (s == null) return;
    final updated = Map<String, String>.from(s.formValues)..[key] = value;
    emit(s.copyWith(formValues: updated));
  }

  void updateFreeformPrompt(String text) {
    final s = _ready;
    if (s == null) return;
    emit(s.copyWith(freeformPromptText: text));
  }

  void toggleMoodTag(String tag) {
    final s = _ready;
    if (s == null) return;
    final list = List<String>.from(s.selectedMoodTags);
    if (list.contains(tag)) {
      list.remove(tag);
    } else {
      list.add(tag);
    }
    emit(s.copyWith(selectedMoodTags: list));
  }

  // ──────────────────────────────────────────────────────────────
  // Step 1: Generate Prompt
  // ──────────────────────────────────────────────────────────────

  Future<void> generatePrompt() => _generatePromptImpl();

  // ──────────────────────────────────────────────────────────────
  // Step 2: Confirm and Generate Image
  // ──────────────────────────────────────────────────────────────

  Future<void> confirmGenerate(int imageId, String promptText) async {
    emit(AiImageGenerating(imageId: imageId, promptText: promptText));
    try {
      final confirmedImageId = await _repo.confirmGenerate(
        eventId,
        imageId:    imageId,
        promptText: promptText,
      );
      _startPolling(confirmedImageId, waitForPrompt: false);
    } catch (e) {
      emit(AiDesignError(e.toString()));
    }
  }

  // ──────────────────────────────────────────────────────────────
  // Upload a custom (non-AI) image as the design
  // ──────────────────────────────────────────────────────────────

  /// Uploads the user's own image and jumps straight to the result screen.
  /// The backend already links it as the event's final design.
  /// Save a finished image as the event design — used by both "upload your
  /// own design" and "ready template" (the template composed with the event
  /// texts on-device). No prompt, no generation: the backend stores the file
  /// and marks it as the event's final design, so we go straight back to the
  /// wizard with its URL.
  Future<void> uploadCustomImage(File file) => _uploadCustomImageImpl(file);

  // ──────────────────────────────────────────────────────────────
  // Save to event
  // ──────────────────────────────────────────────────────────────

  Future<void> saveImage(int imageId, String imageUrl) async {
    try {
      await _repo.saveImageToEvent(eventId, imageId);
      emit(AiImageSaved(imageUrl));
    } catch (e) {
      emit(AiDesignError(e.toString()));
    }
  }

  // ──────────────────────────────────────────────────────────────
  // Polling
  // ──────────────────────────────────────────────────────────────

  void _cancelPolling() {
    _pollingTimer?.cancel();
    _pollingTimer    = null;
    _elapsedSeconds  = 0;
    _isFetching      = false;
    _trackedImageId  = null;
  }

  AiDesignReady? get _ready =>
      state is AiDesignReady ? state as AiDesignReady : null;

  @override
  Future<void> close() {
    _cancelPolling();
    _fcmSub?.cancel();
    return super.close();
  }

  /// Lets the parts of this cubit kept in other files publish a state.
  void _emit(AiDesignState next) => emit(next);
}
