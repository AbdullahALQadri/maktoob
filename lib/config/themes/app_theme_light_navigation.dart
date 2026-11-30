part of 'app_theme.dart';

// The light theme: tabs and the bottom bar.

final _lightTabBarTheme = const TabBarThemeData(
  labelColor: AppColors.primaryDark,
  unselectedLabelColor: AppColors.gray500,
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

final _lightBottomNavigationBarTheme = const BottomNavigationBarThemeData(
  backgroundColor: AppColors.white,
  selectedItemColor: AppColors.primaryColor,
  unselectedItemColor: AppColors.gray400,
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
