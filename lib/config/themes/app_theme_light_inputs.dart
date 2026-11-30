part of 'app_theme.dart';

// The light theme: fields, ticks, switches and chips.

final _lightInputDecorationTheme = InputDecorationTheme(
  filled: true,
  fillColor: AppColors.gray100,
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    borderSide: const BorderSide(color: AppColors.gray200),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    borderSide: const BorderSide(color: AppColors.gray200),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    borderSide: const BorderSide(color: AppColors.primaryColor, width: 1.5),
  ),
  errorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    borderSide: const BorderSide(color: AppColors.red500),
  ),
  focusedErrorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    borderSide: const BorderSide(color: AppColors.red500, width: 1.5),
  ),
  disabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    borderSide: const BorderSide(color: AppColors.gray200),
  ),
  hintStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.gray400,
  ),
  labelStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.gray700,
  ),
  errorStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.red500,
  ),
);

final _lightChipTheme = ChipThemeData(
  backgroundColor: AppColors.gray100,
  selectedColor: AppColors.sky50,
  disabledColor: AppColors.gray100,
  labelStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.gray700,
  ),
  secondaryLabelStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.primaryDark,
  ),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
  ),
  side: BorderSide.none,
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
);

final _lightCheckboxTheme = CheckboxThemeData(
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
  side: const BorderSide(color: AppColors.gray400, width: 1.5),
);

final _lightRadioTheme = RadioThemeData(
  fillColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.selected)) {
      return AppColors.primaryColor;
    }
    return AppColors.gray400;
  }),
);

final _lightSwitchTheme = SwitchThemeData(
  thumbColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.selected)) {
      return AppColors.white;
    }
    return AppColors.white;
  }),
  trackColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.selected)) {
      return AppColors.primaryColor;
    }
    return AppColors.gray300;
  }),
  trackOutlineColor: WidgetStateProperty.all(AppColors.transparent),
);
