part of 'ai_design_cubit.dart';

/// Waiting for a prompt or a picture: push messages, polling and what to do when it ends.
extension AiDesignCubitProgress on AiDesignCubit {
  void _onFcmPayload(Map<String, dynamic> data) {
    dev.log('FCM payload received: $data', name: 'AiDesignCubit');
    final type = data['type']?.toString();
    if (type == null) return;

    final pushImageId = int.tryParse(data['image_id']?.toString() ?? '');
    dev.log('FCM tracked=$_trackedImageId push=$pushImageId type=$type waitingForPrompt=$_waitingForPrompt',
        name: 'AiDesignCubit');
    if (_trackedImageId == null || pushImageId != _trackedImageId) return;

    if (type == 'prompt.ready' && _waitingForPrompt) {
      // FCM data payloads are capped at ~4 KB. The full Arabic prompt plus
      // improvement_suggestions[] + prompt_version frequently exceed that, so
      // we trade an extra HTTP round-trip for guaranteed completeness instead
      // of trying to emit from inline FCM data. The previous version of this
      // cubit emitted directly when inline data was present, which silently
      // dropped the new fields when they pushed the payload over 4 KB.
      _fetchPromptThenEmit(pushImageId!);
    } else if (type == 'image.completed' && !_waitingForPrompt) {
      // Same reasoning as prompt.ready — re-fetch so generation_time_ms is
      // available even if the FCM payload had to drop it.
      _fetchImageThenEmit(pushImageId!);
    } else if (type == 'image.failed') {
      _cancelPolling();
      _handleError(data['error']?.toString() ?? 'Generation failed');
    }
  }

  Future<void> _fetchPromptThenEmit(int imageId) async {
    try {
      final s = await _repo.getStatus(eventId, imageId);
      if (isClosed) return;
      if (_trackedImageId != null && _trackedImageId != imageId) return;
      if (s.isPromptReady && (s.promptText ?? '').isNotEmpty) {
        _cancelPolling();
        _emit(AiPromptReady(
          imageId: s.imageId,
          promptText: s.promptText!,
          promptVersion: s.promptVersion,
          improvementSuggestions: s.improvementSuggestions,
          styleTitle: _trackedStyleTitle,
        ));
      } else if (s.isFailed) {
        _handleError(s.error ?? 'Generation failed');
      } else {
        _startPolling(imageId, waitForPrompt: true);
      }
    } catch (e) {
      dev.log('Fetch prompt fallback failed: $e', name: 'AiDesignCubit');
      _startPolling(imageId, waitForPrompt: true);
    }
  }

  Future<void> _fetchImageThenEmit(int imageId) async {
    try {
      final s = await _repo.getStatus(eventId, imageId);
      if (isClosed) return;
      if (_trackedImageId != null && _trackedImageId != imageId) return;
      if (s.isCompleted && (s.imageUrl ?? '').isNotEmpty) {
        _cancelPolling();
        _emit(AiImageCompleted(
          imageId:  s.imageId,
          imageUrl: s.imageUrl!,
          provider: s.provider,
          model:    s.model,
          generationTimeMs: s.generationTimeMs,
          styleTitle: _trackedStyleTitle,
        ));
      } else if (s.isFailed) {
        _handleError(s.error ?? 'Generation failed');
      } else {
        _startPolling(imageId, waitForPrompt: false);
      }
    } catch (e) {
      dev.log('Fetch image fallback failed: $e', name: 'AiDesignCubit');
      _startPolling(imageId, waitForPrompt: false);
    }
  }

  Future<void> _generatePromptImpl() async {
    final s = _ready;
    if (s == null) return;
    _cancelPolling();
    _trackedStyleTitle = s.selectedImageTitle;
    _emit(s.copyWith(isGenerating: true, clearError: true));

    try {
      final imageId = await _repo.generatePrompt(
        eventId,
        // "Custom design": an optional template picked as inspiration is
        // the base prompt; the user's own words then ride along as extra
        // instructions (the backend prefers base_prompt over prompt).
        basePrompt:     s.selectedBasePrompt,
        freeformPrompt: s.selectedBasePrompt == null ? s.freeformPromptText : null,
        eventTypeId:    eventTypeId,
        formValues:     s.formValues,
        customPrompt:   s.selectedBasePrompt != null &&
                s.freeformPromptText.trim().isNotEmpty
            ? s.freeformPromptText.trim()
            : s.customPrompt,
        moodTags:       s.selectedMoodTags,
      );
      _startPolling(imageId, waitForPrompt: true);
    } catch (e) {
      _emit((_ready ?? s).copyWith(isGenerating: false, generationError: e.toString()));
      // A refusal (no designs left on this event) turns the button off.
      unawaited(_refreshAllowance());
    }
  }

  Future<void> _uploadCustomImageImpl(File file) async {
    final s = _ready;
    _cancelPolling();
    if (s != null) _emit(s.copyWith(isUploading: true, clearError: true));
    try {
      final image = await _repo.uploadCustomDesign(eventId, file);
      if (isClosed) return;
      if (image.imageUrl.isEmpty) throw Exception('upload returned no image_url');
      _emit(AiImageSaved(image.imageUrl));
    } catch (e) {
      if (isClosed) return;
      final cur = _ready ?? s;
      if (cur != null) {
        _emit(cur.copyWith(isUploading: false, generationError: e.toString()));
      } else {
        _emit(AiDesignError(e.toString()));
      }
    }
  }

  void _startPolling(int imageId, {required bool waitForPrompt}) {
    _cancelPolling();
    _elapsedSeconds   = 0;
    _waitingForPrompt = waitForPrompt;
    _trackedImageId   = imageId;
    final timeoutSeconds = waitForPrompt ? 180 : 300;

    _isFetching = false;

    _pollingTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      _elapsedSeconds += 8;
      if (_elapsedSeconds > timeoutSeconds) {
        _cancelPolling();
        _handleTimeout();
        return;
      }
      if (_isFetching) return;
      _isFetching = true;
      _repo.getStatus(eventId, imageId).then((status) {
        _isFetching = false;
        if (isClosed) return;
        _allowance = status.allowance ?? _allowance;
        if (status.isPromptReady && waitForPrompt) {
          _cancelPolling();
          _emit(AiPromptReady(
            imageId: status.imageId,
            promptText: status.promptText ?? '',
            promptVersion: status.promptVersion,
            improvementSuggestions: status.improvementSuggestions,
            styleTitle: _trackedStyleTitle,
          ));
        } else if (status.isCompleted && !waitForPrompt) {
          _cancelPolling();
          _emit(AiImageCompleted(
            imageId:  status.imageId,
            imageUrl: status.imageUrl ?? '',
            provider: status.provider,
            model:    status.model,
            generationTimeMs: status.generationTimeMs,
            styleTitle: _trackedStyleTitle,
          ));
        } else if (status.isFailed) {
          _cancelPolling();
          _handleError(status.error ?? 'Generation failed');
        }
      }).catchError((e) {
        _isFetching = false;
        if (isClosed) return;
        // A 404 never heals (the image or event is gone, or isn't the
        // host's): stop polling instead of retrying until the timeout.
        if (e is NotFoundException) {
          if (_trackedImageId != imageId) return; // a newer poll took over
          dev.log('AI polling: image $imageId not found, stopping',
              name: 'AiDesignCubit');
          _cancelPolling();
          _handleError(AiDesignCubit.notFoundError);
          return;
        }
        dev.log('AI polling error (will retry): $e', name: 'AiDesignCubit');
      });
    });
  }

  void _handleTimeout() {
    final s = _ready;
    if (s != null) {
      _emit(s.copyWith(isGenerating: false, generationError: 'timeout'));
    } else {
      _emit(const AiDesignError('timeout'));
    }
  }

  void _handleError(String message) {
    final s = _ready;
    if (s != null) {
      _emit(s.copyWith(isGenerating: false, generationError: message, allowance: _allowance));
    } else {
      _emit(AiDesignError(message));
    }
  }
}
