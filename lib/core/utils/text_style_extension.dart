part of 'app_text_styles.dart';

/// Extension to create variants of text styles easily
extension TextStyleExtension on TextStyle {
  /// Creates a copy with primary color
  TextStyle get primary => copyWith(color: AppColors.primaryColor);

  /// Creates a copy with secondary color
  TextStyle get secondary => copyWith(color: AppColors.gray500);

  /// Creates a copy with tertiary color
  TextStyle get tertiary => copyWith(color: AppColors.tertiaryColor);

  /// Creates a copy with error color
  TextStyle get errorColor => copyWith(color: AppColors.red500);

  /// Creates a copy with success color
  TextStyle get success => copyWith(color: AppColors.green600);

  /// Creates a copy with warning color
  TextStyle get warning => copyWith(color: AppColors.amber600);

  /// Creates a copy with white color
  TextStyle get white => copyWith(color: AppColors.white);

  /// Creates a copy with black color
  TextStyle get black => copyWith(color: AppColors.gray900);

  /// Creates a bold variant
  TextStyle get bold => copyWith(fontWeight: FontWeight.bold);

  /// Creates a medium variant
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);

  /// Creates a regular variant
  TextStyle get regular => copyWith(fontWeight: FontWeight.w400);

  /// Creates an underlined variant
  TextStyle get underlined => copyWith(decoration: TextDecoration.underline);

}
