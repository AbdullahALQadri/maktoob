part of 'app_theme.dart';

// The dark theme: colours, the app bar and icons.

final _darkColorScheme = const ColorScheme.dark(
  primary: AppColors.primaryColor,
  onPrimary: AppColors.white,
  primaryContainer: AppColors.tertiaryColor,
  onPrimaryContainer: AppColors.darkText,
  secondary: AppColors.darkSurfaceHigh,
  onSecondary: AppColors.darkText,
  secondaryContainer: AppColors.darkSurfaceHigh,
  onSecondaryContainer: AppColors.darkText,
  // Navy is invisible on the navy night, so tertiary turns light sky.
  tertiary: AppColors.primaryLight,
  onTertiary: AppColors.tertiaryColor,
  tertiaryContainer: AppColors.navy700,
  onTertiaryContainer: AppColors.darkText,
  error: AppColors.darkError,
  onError: AppColors.darkBg,
  errorContainer: AppColors.darkErrorContainer,
  onErrorContainer: AppColors.darkOnErrorContainer,
  surface: AppColors.darkSurface,
  onSurface: AppColors.darkText,
  surfaceContainerHighest: AppColors.darkSurfaceHigh,
  onSurfaceVariant: AppColors.darkTextSecondary,
  outline: AppColors.darkBorderStrong,
  outlineVariant: AppColors.darkBorder,
  shadow: AppColors.black,
  scrim: AppColors.black,
  inverseSurface: AppColors.darkText,
  onInverseSurface: AppColors.darkBg,
  inversePrimary: AppColors.primaryDark,
);

final _darkAppBarTheme = const AppBarTheme(
  elevation: 0,
  scrolledUnderElevation: 0,
  centerTitle: true,
  backgroundColor: AppColors.darkBg,
  foregroundColor: AppColors.darkText,
  surfaceTintColor: AppColors.transparent,
  iconTheme: IconThemeData(color: AppColors.darkText, size: 24),
  actionsIconTheme: IconThemeData(color: AppColors.darkText, size: 24),
  titleTextStyle: TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.darkText,
  ),
  systemOverlayStyle: SystemUiOverlayStyle.light,
);

final _darkIconTheme = const IconThemeData(
  color: AppColors.darkTextSecondary,
  size: 24,
);
