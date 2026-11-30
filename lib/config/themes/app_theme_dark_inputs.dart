part of 'app_theme.dart';

// The dark theme: fields, ticks, switches and chips.

final _darkInputDecorationTheme = InputDecorationTheme(
  filled: true,
  fillColor: AppColors.darkSurfaceHigh,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    borderSide: const BorderSide(color: AppColors.darkBorder),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    borderSide: const BorderSide(color: AppColors.darkBorder),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    borderSide: const BorderSide(color: AppColors.primaryColor, width: 1.5),
  ),
  errorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    borderSide: const BorderSide(color: AppColors.darkError),
  ),
  focusedErrorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    borderSide: const BorderSide(color: AppColors.darkError, width: 1.5),
  ),
  disabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    borderSide: const BorderSide(color: AppColors.darkBorder),
  ),
  hintStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.darkTextMuted,
  ),
  labelStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.darkTextSecondary,
  ),
  errorStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.darkError,
  ),
);

final _darkChipTheme = ChipThemeData(
  backgroundColor: AppColors.darkSurfaceHigh,
  selectedColor: AppColors.primaryColor.withValues(alpha: 0.2),
  disabledColor: AppColors.darkSurfaceHigh,
  labelStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.darkText,
  ),
  secondaryLabelStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.primaryLight,
  ),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
  ),
  side: BorderSide.none,
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
);

final _darkCheckboxTheme = CheckboxThemeData(
  fillColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.selected)) {
      return AppColors.primaryColor;
    }
    return AppColors.transparent;
  }),
  checkColor: WidgetStateProperty.all(AppColors.white),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(4),
  ),
  side: const BorderSide(color: AppColors.darkBorderStrong, width: 1.5),
);

final _darkRadioTheme = RadioThemeData(
  fillColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.selected)) {
      return AppColors.primaryColor;
    }
    return AppColors.darkTextMuted;
  }),
);

final _darkSwitchTheme = SwitchThemeData(
  thumbColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.selected)) {
      return AppColors.white;
    }
    return AppColors.darkTextSecondary;
  }),
  trackColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.selected)) {
      return AppColors.primaryColor;
    }
    return AppColors.darkBorderStrong;
  }),
  trackOutlineColor: WidgetStateProperty.all(AppColors.transparent),
);
