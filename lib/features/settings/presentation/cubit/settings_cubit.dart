import 'dart:ui' as ui;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_state.dart';
import '../../../../core/api/request_language.dart';

/// The app's language and theme, read before the first frame.
///
/// They used to be read after the app had started in Arabic: the Arabic
/// strings then finished loading after the saved language's and won, so an
/// English user saw Arabic text laid out left to right.
class SettingsCubit extends Cubit<SettingsState> {
  static const String _languageKey = 'app_language';
  static const String _themeKey = 'app_theme';
  static const String _firstLaunchKey = 'first_launch_done';

  SettingsCubit(this._prefs) : super(_initial(_prefs));

  final SharedPreferences? _prefs;

  static SettingsState _initial(SharedPreferences? prefs) {
    if (prefs == null) return const SettingsState();
    var code = prefs.getString(_languageKey);
    if (code == null || prefs.getBool(_firstLaunchKey) != true) {
      // First launch: the phone's language when the app speaks it.
      code = ui.PlatformDispatcher.instance.locale.languageCode;
      prefs.setString(_languageKey, _codeFromLanguage(_languageFromCode(code)));
      prefs.setBool(_firstLaunchKey, true);
    }
    RequestLanguage.code = _codeFromLanguage(_languageFromCode(code));
    return SettingsState(
      language: _languageFromCode(code),
      theme: AppThemeChoice.values.asNameMap()[prefs.getString(_themeKey)] ?? AppThemeChoice.system,
    );
  }

  static AppLanguage _languageFromCode(String code) {
    switch (code) {
      case 'en':
        return AppLanguage.en;
      case 'tr':
        return AppLanguage.tr;
      default:
        return AppLanguage.ar;
    }
  }

  static String _codeFromLanguage(AppLanguage language) {
    switch (language) {
      case AppLanguage.en:
        return 'en';
      case AppLanguage.tr:
        return 'tr';
      case AppLanguage.ar:
        return 'ar';
    }
  }

  Future<void> setLanguage(AppLanguage language) async {
    RequestLanguage.code = _codeFromLanguage(language);
    emit(state.copyWith(language: language));
    await _prefs?.setString(_languageKey, _codeFromLanguage(language));
  }

  Future<void> setTheme(AppThemeChoice theme) async {
    emit(state.copyWith(theme: theme));
    await _prefs?.setString(_themeKey, theme.name);
  }
}
