import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/utils/app_colors.dart';
import '../../core/utils/app_strings.dart';
import '../../core/utils/app_spacing.dart';

part 'app_theme_dark_base.dart';
part 'app_theme_dark_buttons.dart';
part 'app_theme_dark_inputs.dart';
part 'app_theme_dark_navigation.dart';
part 'app_theme_dark_surfaces.dart';
part 'app_theme_light_base.dart';
part 'app_theme_light_buttons.dart';
part 'app_theme_light_inputs.dart';
part 'app_theme_light_navigation.dart';
part 'app_theme_light_surfaces.dart';
part 'app_theme_text.dart';

/// Application theme configuration.
///
/// This class provides complete theme definitions for light and dark modes
/// with consistent styling across all Material widgets.
class AppTheme {
  AppTheme._();

  // ===========================================================================
  // LIGHT THEME
  // ===========================================================================

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: AppStrings.fontFamily,

    // Colors
    primaryColor: AppColors.primaryColor,
    scaffoldBackgroundColor: AppColors.surfaceBg,

    // Color Scheme
    colorScheme: _lightColorScheme,

    // AppBar Theme
    appBarTheme: _lightAppBarTheme,

    // Text Theme
    textTheme: _buildTextTheme(AppColors.gray900, AppColors.gray600),

    // Icon Theme
    iconTheme: _lightIconTheme,

    // Button Themes
    elevatedButtonTheme: _lightElevatedButtonTheme,

    outlinedButtonTheme: _lightOutlinedButtonTheme,

    textButtonTheme: _lightTextButtonTheme,

    // Input Decoration Theme
    inputDecorationTheme: _lightInputDecorationTheme,

    // Card Theme
    cardTheme: _lightCardTheme,

    // Dialog Theme
    dialogTheme: _lightDialogTheme,

    // Bottom Sheet Theme
    bottomSheetTheme: _lightBottomSheetTheme,

    // Snackbar Theme
    snackBarTheme: _lightSnackBarTheme,

    // Chip Theme
    chipTheme: _lightChipTheme,

    // Checkbox Theme
    checkboxTheme: _lightCheckboxTheme,

    // Radio Theme
    radioTheme: _lightRadioTheme,

    // Switch Theme
    switchTheme: _lightSwitchTheme,

    // Tab Bar Theme
    tabBarTheme: _lightTabBarTheme,

    // Bottom Navigation Bar Theme
    bottomNavigationBarTheme: _lightBottomNavigationBarTheme,

    // Floating Action Button Theme
    floatingActionButtonTheme: _lightFloatingActionButtonTheme,

    // Divider Theme
    dividerTheme: _lightDividerTheme,

    // Progress Indicator Theme
    progressIndicatorTheme: _lightProgressIndicatorTheme,

    // List Tile Theme
    listTileTheme: _lightListTileTheme,
  );

  // ===========================================================================
  // DARK THEME
  // ===========================================================================

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: AppStrings.fontFamily,

    // Colors
    primaryColor: AppColors.primaryColor,
    scaffoldBackgroundColor: AppColors.darkBg,

    // Color Scheme
    colorScheme: _darkColorScheme,

    // AppBar Theme
    appBarTheme: _darkAppBarTheme,

    // Text Theme
    textTheme: _buildTextTheme(AppColors.darkText, AppColors.darkTextSecondary),

    // Icon Theme
    iconTheme: _darkIconTheme,

    // Button Themes
    elevatedButtonTheme: _darkElevatedButtonTheme,

    outlinedButtonTheme: _darkOutlinedButtonTheme,

    textButtonTheme: _darkTextButtonTheme,

    // Input Decoration Theme
    inputDecorationTheme: _darkInputDecorationTheme,

    // Card Theme
    cardTheme: _darkCardTheme,

    // Dialog Theme
    dialogTheme: _darkDialogTheme,

    // Bottom Sheet Theme
    bottomSheetTheme: _darkBottomSheetTheme,

    // Snackbar Theme
    snackBarTheme: _darkSnackBarTheme,

    // Chip Theme
    chipTheme: _darkChipTheme,

    // Checkbox Theme
    checkboxTheme: _darkCheckboxTheme,

    // Radio Theme
    radioTheme: _darkRadioTheme,

    // Switch Theme
    switchTheme: _darkSwitchTheme,

    // Tab Bar Theme
    tabBarTheme: _darkTabBarTheme,

    // List Tile Theme
    listTileTheme: _darkListTileTheme,

    // Divider Theme
    dividerTheme: _darkDividerTheme,

    // Progress Indicator Theme
    progressIndicatorTheme: _darkProgressIndicatorTheme,

    // Bottom Navigation Bar Theme
    bottomNavigationBarTheme: _darkBottomNavigationBarTheme,

    // Floating Action Button Theme
    floatingActionButtonTheme: _darkFloatingActionButtonTheme,
  );
}
