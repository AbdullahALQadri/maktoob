part of 'app_theme.dart';

/// The text sizes and weights of both themes, in the given colours.
TextTheme _buildTextTheme(Color primaryColor, Color secondaryColor) {
  return TextTheme(
    // Display styles
    displayLarge: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 57,
      fontWeight: FontWeight.bold,
      color: primaryColor,
      height: 1.12,
    ),
    displayMedium: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 45,
      fontWeight: FontWeight.bold,
      color: primaryColor,
      height: 1.16,
    ),
    displaySmall: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 36,
      fontWeight: FontWeight.bold,
      color: primaryColor,
      height: 1.22,
    ),

    // Headline styles
    headlineLarge: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 32,
      fontWeight: FontWeight.bold,
      color: primaryColor,
      height: 1.25,
    ),
    headlineMedium: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 28,
      fontWeight: FontWeight.w600,
      color: primaryColor,
      height: 1.29,
    ),
    headlineSmall: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: primaryColor,
      height: 1.33,
    ),

    // Title styles
    titleLarge: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: primaryColor,
      height: 1.27,
    ),
    titleMedium: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: primaryColor,
      height: 1.5,
    ),
    titleSmall: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: primaryColor,
      height: 1.43,
    ),

    // Body styles
    bodyLarge: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: primaryColor,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: primaryColor,
      height: 1.43,
    ),
    bodySmall: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: secondaryColor,
      height: 1.33,
    ),

    // Label styles
    labelLarge: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: primaryColor,
      height: 1.43,
    ),
    labelMedium: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: primaryColor,
      height: 1.33,
    ),
    labelSmall: TextStyle(
      fontFamily: AppStrings.fontFamily,
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: secondaryColor,
      height: 1.45,
    ),
  );
}
