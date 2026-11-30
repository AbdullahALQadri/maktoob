part of 'app_theme.dart';

// The dark theme: tabs and the bottom bar.

final _darkTabBarTheme = const TabBarThemeData(
  labelColor: AppColors.primaryLight,
  unselectedLabelColor: AppColors.darkTextMuted,
  indicatorColor: AppColors.primaryColor,
  labelStyle: TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  ),
  unselectedLabelStyle: TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
  ),
  indicatorSize: TabBarIndicatorSize.label,
);

final _darkBottomNavigationBarTheme = const BottomNavigationBarThemeData(
  backgroundColor: AppColors.darkSurface,
  selectedItemColor: AppColors.primaryLight,
  unselectedItemColor: AppColors.darkTextMuted,
  type: BottomNavigationBarType.fixed,
  elevation: 8,
  selectedLabelStyle: TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
  ),
  unselectedLabelStyle: TextStyle(
    fontFamily: AppStrings.fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
  ),
);
