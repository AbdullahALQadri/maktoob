part of 'app_dialog.dart';

/// How the dialog is drawn: its icon, its text and its buttons.
extension AppDialogView on AppDialog {
  Widget _buildView(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: context.dynamicWidth(0.061),
        vertical: context.dynamicHeight(0.03),
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: context.dynamicWidth(0.901),
          maxHeight: context.dynamicHeight(0.85),
        ),
        padding: EdgeInsets.all(context.dynamicWidth(0.061)),
        decoration: BoxDecoration(
          color: context.cardBg,
          borderRadius: BorderRadius.circular(context.dynamicWidth(0.061)),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.15),
              blurRadius: context.dynamicWidth(0.08),
              offset: Offset(0, context.dynamicHeight(0.02)),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Close button
              if (showCloseButton)
                Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: context.dynamicWidth(0.091),
                      height: context.dynamicWidth(0.091),
                      decoration: BoxDecoration(
                        color: context.overlayBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: context.dynamicWidth(0.051),
                        color: context.iconSecondary,
                      ),
                    ),
                  ),
                ),

              // Icon
              _buildIcon(context),

              // Title
              if (title != null) ...[
                SizedBox(height: context.dynamicHeight(0.02)),
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppStrings.fontFamily,
                    fontSize: context.dynamicWidth(0.056),
                    fontWeight: FontWeight.bold,
                    color: _getTitleColor(context),
                  ),
                ),
              ],

              // Message
              if (message != null) ...[
                SizedBox(height: context.dynamicHeight(0.012)),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.dynamicWidth(0.021),
                  ),
                  child: Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppStrings.fontFamily,
                      fontSize: context.dynamicWidth(0.037),
                      fontWeight: FontWeight.w400,
                      color: context.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
              ],

              // Custom content
              if (content != null) ...[
                SizedBox(height: context.dynamicHeight(0.025)),
                content!,
              ],

              // Buttons
              if (primaryButtonText != null || secondaryButtonText != null) ...[
                SizedBox(height: context.dynamicHeight(0.03)),
                _buildButtons(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getTitleColor(BuildContext context) {
    switch (type) {
      case DialogType.error:
        return AppColors.red500;
      case DialogType.warning:
        return AppColors.amber700;
      default:
        return context.textPrimary;
    }
  }

  Widget _buildIcon(BuildContext context) {
    final dialogIcon = icon ?? _getDefaultIcon();
    final dialogIconColor = iconColor ?? _getIconColor();
    final dialogIconBackground = iconBackgroundColor ?? _getIconBackground();

    return Container(
      width: context.dynamicWidth(0.2),
      height: context.dynamicWidth(0.2),
      decoration: BoxDecoration(
        color: dialogIconBackground,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: dialogIconColor.withValues(alpha: 0.2),
            blurRadius: context.dynamicWidth(0.051),
            offset: Offset(0, context.dynamicHeight(0.01)),
          ),
        ],
      ),
      child: Icon(
        dialogIcon,
        size: context.dynamicWidth(0.101),
        color: dialogIconColor,
      ),
    );
  }

  IconData _getDefaultIcon() {
    switch (type) {
      case DialogType.success:
        return Icons.check_circle_rounded;
      case DialogType.error:
        return Icons.error_rounded;
      case DialogType.warning:
        return Icons.warning_amber_rounded;
      case DialogType.info:
        return Icons.info_rounded;
      case DialogType.confirmation:
        return Icons.help_rounded;
    }
  }

  Color _getIconColor() {
    switch (type) {
      case DialogType.success:
        return AppColors.green600;
      case DialogType.error:
        return AppColors.red500;
      case DialogType.warning:
        return AppColors.amber600;
      case DialogType.info:
        return AppColors.blue600;
      case DialogType.confirmation:
        return AppColors.primaryColor;
    }
  }

  Color _getIconBackground() {
    switch (type) {
      case DialogType.success:
        return AppColors.green100;
      case DialogType.error:
        return AppColors.red500.withValues(alpha: 0.12);
      case DialogType.warning:
        return AppColors.amber500.withValues(alpha: 0.12);
      case DialogType.info:
        return AppColors.blue50;
      case DialogType.confirmation:
        return AppColors.purple50;
    }
  }
}
