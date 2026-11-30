part of 'app_theme.dart';

// The light theme: buttons.

final _lightElevatedButtonTheme = ElevatedButtonThemeData(
  style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.primaryColor,
    foregroundColor: AppColors.white,
    disabledBackgroundColor: AppColors.gray200,
    disabledForegroundColor: AppColors.gray500,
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

final _lightOutlinedButtonTheme = OutlinedButtonThemeData(
  style: OutlinedButton.styleFrom(
    foregroundColor: AppColors.primaryDark,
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

final _lightTextButtonTheme = TextButtonThemeData(
  style: TextButton.styleFrom(
    foregroundColor: AppColors.primaryDark,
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

final _lightFloatingActionButtonTheme = const FloatingActionButtonThemeData(
  backgroundColor: AppColors.primaryColor,
  foregroundColor: AppColors.white,
  elevation: 4,
  shape: CircleBorder(),
);
