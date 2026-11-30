part of 'app_dialog.dart';

/// The dialog's buttons, coloured by what the dialog says.
extension AppDialogButtons on AppDialog {
  Widget _buildButtons(BuildContext context) {
    final buttonHeight = context.dynamicHeight(0.06);
    final borderRadius = context.dynamicWidth(0.035);

    if (secondaryButtonText != null && primaryButtonText != null) {
      return Row(
        children: [
          Expanded(
            child: SecondaryButton(
              text: secondaryButtonText!,
              onPressed: onSecondaryPressed ?? () => Navigator.of(context).pop(),
              height: buttonHeight,
              borderRadius: borderRadius,
              useGradientBorder: false,
              borderColor: context.borderColor,
              textColor: context.textTertiary,
            ),
          ),
          SizedBox(width: context.dynamicWidth(0.029)),
          Expanded(
            child: PrimaryButton(
              text: primaryButtonText!,
              onPressed: isPrimaryEnabled ? onPrimaryPressed : null,
              isLoading: isPrimaryLoading,
              isDisabled: !isPrimaryEnabled,
              height: buttonHeight,
              borderRadius: borderRadius,
              gradientColors: _getPrimaryButtonColors(),
            ),
          ),
        ],
      );
    }

    if (primaryButtonText != null) {
      return PrimaryButton(
        text: primaryButtonText!,
        onPressed: isPrimaryEnabled ? onPrimaryPressed : null,
        isLoading: isPrimaryLoading,
        isDisabled: !isPrimaryEnabled,
        height: buttonHeight,
        borderRadius: borderRadius,
        gradientColors: _getPrimaryButtonColors(),
      );
    }

    if (secondaryButtonText != null) {
      return SecondaryButton(
        text: secondaryButtonText!,
        onPressed: onSecondaryPressed ?? () => Navigator.of(context).pop(),
        height: buttonHeight,
        borderRadius: borderRadius,
      );
    }

    return const SizedBox.shrink();
  }

  List<Color>? _getPrimaryButtonColors() {
    switch (type) {
      case DialogType.error:
        return [AppColors.red500, AppColors.rose600];
      case DialogType.warning:
        return [AppColors.amber500, AppColors.orange500];
      case DialogType.success:
        return [AppColors.green600, AppColors.emerald600];
      default:
        return null; // Use default gradient
    }
  }
}
