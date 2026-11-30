part of 'app_theme.dart';

// The light theme: cards, dialogs, sheets, snack bars and lists.

final _lightCardTheme = CardThemeData(
  elevation: 0,
  color: AppColors.white,
  surfaceTintColor: AppColors.transparent,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
    side: const BorderSide(color: AppColors.gray200),
  ),
  margin: EdgeInsets.zero,
);

final _lightDialogTheme = DialogThemeData(
  elevation: 16,
  backgroundColor: AppColors.white,
  surfaceTintColor: AppColors.transparent,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
  ),
  titleTextStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppColors.gray900,
  ),
  contentTextStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.gray600,
  ),
);

final _lightBottomSheetTheme = const BottomSheetThemeData(
  backgroundColor: AppColors.white,
  surfaceTintColor: AppColors.transparent,
  elevation: 8,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(
      top: Radius.circular(AppSpacing.radiusXl),
    ),
  ),
  dragHandleColor: AppColors.gray300,
  dragHandleSize: Size(40, 4),
  showDragHandle: false,
);

final _lightSnackBarTheme = SnackBarThemeData(
  backgroundColor: AppColors.gray900,
  contentTextStyle: const TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.white,
  ),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
  ),
  behavior: SnackBarBehavior.floating,
  elevation: 4,
);

final _lightDividerTheme = const DividerThemeData(
  color: AppColors.gray200,
  thickness: 1,
  space: 1,
);

final _lightProgressIndicatorTheme = const ProgressIndicatorThemeData(
  color: AppColors.primaryColor,
  linearTrackColor: AppColors.gray200,
  circularTrackColor: AppColors.gray200,
);

final _lightListTileTheme = const ListTileThemeData(
  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  iconColor: AppColors.gray600,
  textColor: AppColors.gray900,
  titleTextStyle: TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.gray900,
  ),
  subtitleTextStyle: TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.gray500,
  ),
);
