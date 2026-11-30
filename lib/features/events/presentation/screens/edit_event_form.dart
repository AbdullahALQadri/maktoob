part of 'edit_event_screen.dart';

/// The fields of the edit page.
extension _EditEventForm on _EditEventScreenState {
  Widget _buildView(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return BlocConsumer<EditEventCubit, EditEventState>(
      listener: (context, state) {
        if (state.status == EditEventStatus.saved) {
          state.redoDesign
              ? AppSnackBar.showWarning(context, message: t.translate('edit_event_redo_design'))
              : AppSnackBar.showSuccess(context, message: t.translate('edit_event_saved'));
          Navigator.pop(context, true);
        } else if (state.status == EditEventStatus.requestSubmitted) {
          AppSnackBar.showSuccess(context,
              message: t.translate('edit_event_request_submitted'));
          Navigator.pop(context, true);
        } else if (state.status == EditEventStatus.failure &&
            state.errorMessage != null) {
          AppSnackBar.showError(context, message: state.errorMessage!);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: context.overlayBg,
          body: Column(
            children: [
              _buildHeader(context, state, t),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(context.dynamicWidth(0.04)),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!state.editsDirectly)
                          EditRequestBanner(waiting: state.hasPendingRequest),
                        EditEventTextField(
                          label: t.translate('edit_event_name'),
                          controller: _nameController,
                          focusNode: _nameFocus,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) => _venueFocus.requestFocus(),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return t.translate('edit_event_name_required');
                            }
                            return null;
                          },
                          onChanged: context.read<EditEventCubit>().updateName,
                        ),
                        SizedBox(height: context.dynamicHeight(0.02)),
                        if (state.editsDirectly)
                          OccasionAnswersFields(
                            answers: state.savedAnswers,
                            onChanged: context.read<EditEventCubit>().updateAnswer,
                          ),
                        EditEventTextField(
                          label: t.translate('edit_event_venue'),
                          controller: _venueController,
                          focusNode: _venueFocus,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) =>
                              _descriptionFocus.requestFocus(),
                          onChanged:
                              context.read<EditEventCubit>().updateVenue,
                        ),
                        SizedBox(height: context.dynamicHeight(0.02)),
                        EditEventTextField(
                          label: t.translate('edit_event_description'),
                          controller: _descriptionController,
                          focusNode: _descriptionFocus,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) =>
                              _maxCompanionsFocus.requestFocus(),
                          onChanged: context
                              .read<EditEventCubit>()
                              .updateDescription,
                          maxLines: 3,
                        ),
                        SizedBox(height: context.dynamicHeight(0.02)),
                        EditEventDateField(
                          label: t.translate('edit_event_date'),
                          value: state.eventDate,
                          onChanged:
                              context.read<EditEventCubit>().updateEventDate,
                        ),
                        SizedBox(height: context.dynamicHeight(0.02)),
                        EditEventDateField(
                          label: t.translate('edit_event_rsvp_deadline'),
                          value: state.rsvpDeadline,
                          onChanged:
                              context.read<EditEventCubit>().updateRsvpDeadline,
                        ),
                        SizedBox(height: context.dynamicHeight(0.02)),
                        EditEventSwitchField(
                          label: t.translate('edit_event_allow_companions'),
                          value: state.allowCompanions,
                          onChanged: context
                              .read<EditEventCubit>()
                              .updateAllowCompanions,
                        ),
                        if (state.allowCompanions) ...[
                          SizedBox(height: context.dynamicHeight(0.02)),
                          EditEventTextField(
                            label: t.translate('edit_event_max_companions'),
                            controller: _maxCompanionsController,
                            focusNode: _maxCompanionsFocus,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) =>
                                FocusScope.of(context).unfocus(),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return t.translate(
                                    'edit_event_max_companions_required');
                              }
                              final parsed = int.tryParse(value);
                              if (parsed == null) {
                                return t.translate(
                                    'edit_event_max_companions_invalid');
                              }
                              if (parsed < 1) {
                                return t.translate(
                                    'edit_event_max_companions_min');
                              }
                              if (parsed > 10) {
                                return t.translate(
                                    'edit_event_max_companions_max');
                              }
                              return null;
                            },
                            onChanged: (value) {
                              final parsed = int.tryParse(value);
                              if (parsed != null) {
                                context
                                    .read<EditEventCubit>()
                                    .updateMaxCompanions(parsed);
                              }
                            },
                          ),
                        ],
                        if (!state.editsDirectly &&
                            state.previousRequests.isNotEmpty) ...[
                          SizedBox(height: context.dynamicHeight(0.03)),
                          Text(
                            t.translate('edit_event_previous_requests'),
                            style: AppTextStyles.titleSmall.copyWith(
                              color: context.textPrimary,
                            ),
                          ),
                          SizedBox(height: context.dynamicHeight(0.015)),
                          ...state.previousRequests
                              .map((r) => EditRequestStatusCard(request: r)),
                        ],
                        SizedBox(height: context.dynamicHeight(0.04)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
