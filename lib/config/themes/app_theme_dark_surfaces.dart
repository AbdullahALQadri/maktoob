part of 'app_theme.dart';

// The dark theme: cards, dialogs, sheets, snack bars and lists.

final _darkCardTheme = CardThemeData(
  elevation: 0,
  color: AppColors.darkSurface,
  surfaceTintColor: AppColors.transparent,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    side: const BorderSide(color: AppColors.darkBorder),
  ),
  margin: EdgeInsets.zero,
);

final _darkDialogTheme = DialogThemeData(
  elevation: 16,
  backgroundColor: AppColors.darkSurface,
  surfaceTintColor: AppColors.transparent,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
  ),
  titleTextStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppColors.darkText,
  ),
  contentTextStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.darkTextSecondary,
  ),
);

final _darkBottomSheetTheme = const BottomSheetThemeData(
  backgroundColor: AppColors.darkSurface,
  surfaceTintColor: AppColors.transparent,
  elevation: 8,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
      top: Radius.circular(AppSpacing.radiusXl),
    ),
  ),
  dragHandleColor: AppColors.darkBorderStrong,
  dragHandleSize: Size(40, 4),
  showDragHandle: false,
);

final _darkSnackBarTheme = SnackBarThemeData(
  backgroundColor: AppColors.darkSurfaceHigh,
  contentTextStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.darkText,
  ),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    side: const BorderSide(color: AppColors.darkBorder),
  ),
  behavior: SnackBarBehavior.floating,
  elevation: 4,
);

final _darkListTileTheme = const ListTileThemeData(
  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  iconColor: AppColors.darkTextSecondary,
  textColor: AppColors.darkText,
  titleTextStyle: TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.darkText,
  ),
  subtitleTextStyle: TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.darkTextSecondary,
  ),
);

final _darkDividerTheme = const DividerThemeData(
  color: AppColors.darkBorder,
  thickness: 1,
  space: 1,
);

final _darkProgressIndicatorTheme = const ProgressIndicatorThemeData(
  color: AppColors.primaryColor,
  linearTrackColor: AppColors.darkBorder,
  circularTrackColor: AppColors.darkBorder,
);
