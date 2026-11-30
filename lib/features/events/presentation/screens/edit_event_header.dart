part of 'edit_event_screen.dart';

/// The top of the edit page and its save button.
extension _EditEventHeader on _EditEventScreenState {
  Widget _buildHeader(
      BuildContext context, EditEventState state, AppLocalizations t) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryColor, AppColors.tertiaryColor],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                context.dynamicWidth(0.04),
                context.dynamicHeight(0.015),
                context.dynamicWidth(0.04),
                context.dynamicHeight(0.03),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: context.dynamicWidth(0.101),
                          height: context.dynamicWidth(0.101),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Icon(Icons.close,
                              color: Colors.white,
                              size: context.dynamicWidth(0.056)),
                        ),
                      ),
                      const Spacer(),
                      _buildSaveButton(context, state, t),
                    ],
                  ),
                  SizedBox(height: context.dynamicHeight(0.025)),
                  Row(
                    children: [
                      Container(
                        width: context.dynamicWidth(0.12),
                        height: context.dynamicWidth(0.12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(
                              context.dynamicWidth(0.04)),
                        ),
                        child: Icon(Icons.edit_outlined,
                            color: Colors.white,
                            size: context.dynamicWidth(0.061)),
                      ),
                      SizedBox(width: context.dynamicWidth(0.035)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.translate('edit_event_title'),
                              style: AppTextStyles.headlineMedium.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: context.dynamicHeight(0.005)),
                            Text(
                              state.event?.name ?? '',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: -30,
              right: -30,
              child: IgnorePointer(
                child: Container(
                  width: context.dynamicWidth(0.4),
                  height: context.dynamicWidth(0.4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -50,
              left: -30,
              child: IgnorePointer(
                child: Container(
                  width: context.dynamicWidth(0.3),
                  height: context.dynamicWidth(0.3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton(
      BuildContext context, EditEventState state, AppLocalizations t) {
    if (state.isSaving) {
      return Container(
        width: context.dynamicWidth(0.101),
        height: context.dynamicWidth(0.101),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(context.dynamicWidth(0.025)),
          child: const MkSpinner(
            strokeWidth: 2,
            color: Colors.white,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: state.canSave ? _saveChanges : null,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.dynamicWidth(0.04),
          vertical: context.dynamicHeight(0.012),
        ),
        decoration: BoxDecoration(
          color: state.canSave
              ? Colors.white
              : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(context.dynamicWidth(0.051)),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Text(
          state.editsDirectly
              ? t.translate('common_save')
              : t.translate('edit_event_submit_request'),
          style: TextStyle(
            color: state.canSave
                ? AppColors.primaryColor
                : Colors.white.withValues(alpha: 0.5),
            fontWeight: FontWeight.w600,
            fontSize: context.dynamicWidth(0.033),
          ),
        ),
      ),
    );
  }
}
