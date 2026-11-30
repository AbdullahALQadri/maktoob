part of 'app_theme.dart';

// The dark theme: buttons.

final _darkElevatedButtonTheme = ElevatedButtonThemeData(
  style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.primaryColor,
    foregroundColor: AppColors.white,
    disabledBackgroundColor: AppColors.darkSurfaceHigh,
    disabledForegroundColor: AppColors.darkTextMuted,
    elevation: 0,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    ),
    textStyle: const TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
  ),
);

final _darkOutlinedButtonTheme = OutlinedButtonThemeData(
  style: OutlinedButton.styleFrom(
    foregroundColor: AppColors.primaryLight,
    side: const BorderSide(color: AppColors.primaryColor, width: 1.5),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    ),
    textStyle: const TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
  ),
);

final _darkTextButtonTheme = TextButtonThemeData(
  style: TextButton.styleFrom(
    foregroundColor: AppColors.primaryLight,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
    ),
    textStyle: const TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    ),
  ),
);

final _darkFloatingActionButtonTheme = const FloatingActionButtonThemeData(
  backgroundColor: AppColors.primaryColor,
  foregroundColor: AppColors.white,
  elevation: 4,
  shape: CircleBorder(),
);
