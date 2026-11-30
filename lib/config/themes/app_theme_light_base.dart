part of 'app_theme.dart';

// The light theme: colours, the app bar and icons.

final _lightColorScheme = const ColorScheme.light(
  primary: AppColors.primaryColor,
  onPrimary: AppColors.white,
  primaryContainer: AppColors.sky50,
  onPrimaryContainer: AppColors.tertiaryColor,
  secondary: AppColors.secondaryColor,
  onSecondary: AppColors.tertiaryColor,
  secondaryContainer: AppColors.gray100,
  onSecondaryContainer: AppColors.gray900,
  tertiary: AppColors.tertiaryColor,
  onTertiary: AppColors.white,
  tertiaryContainer: AppColors.navy50,
  onTertiaryContainer: AppColors.tertiaryColor,
  error: AppColors.red500,
  onError: AppColors.white,
  errorContainer: AppColors.red100,
  onErrorContainer: AppColors.red500,
  surface: AppColors.white,
  onSurface: AppColors.gray900,
  surfaceContainerHighest: AppColors.gray100,
  onSurfaceVariant: AppColors.gray600,
  outline: AppColors.gray300,
  outlineVariant: AppColors.gray200,
  shadow: AppColors.black,
  scrim: AppColors.black,
  inverseSurface: AppColors.gray900,
  onInverseSurface: AppColors.white,
  inversePrimary: AppColors.primaryLight,
);

final _lightAppBarTheme = const AppBarTheme(
  elevation: 0,
  scrolledUnderElevation: 0,
  centerTitle: true,
  backgroundColor: AppColors.surfaceBg,
  foregroundColor: AppColors.gray900,
  surfaceTintColor: AppColors.transparent,
  iconTheme: IconThemeData(color: AppColors.gray900, size: 24),
  actionsIconTheme: IconThemeData(color: AppColors.gray900, size: 24),
  titleTextStyle: TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.gray900,
  ),
  systemOverlayStyle: SystemUiOverlayStyle.dark,
);

final _lightIconTheme = const IconThemeData(
  color: AppColors.gray700,
  size: 24,
);
