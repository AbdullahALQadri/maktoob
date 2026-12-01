import 'package:flutter_test/flutter_test.dart';
import 'package:maktoob/core/api/request_language.dart';
import 'package:maktoob/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:maktoob/features/settings/presentation/cubit/settings_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the saved language and theme are there from the first frame', () async {
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'first_launch_done': true,
      'app_theme': 'dark',
    });
    final cubit = SettingsCubit(await SharedPreferences.getInstance());
    // Synchronously: no Arabic first frame racing the saved language.
    expect(cubit.state.language, AppLanguage.en);
    expect(cubit.state.theme, AppThemeChoice.dark);
    // Requests ask the server for English messages too.
    expect(RequestLanguage.code, 'en');
    await cubit.close();
  });

  test('a choice is kept for the next launch', () async {
    SharedPreferences.setMockInitialValues({'app_language': 'ar', 'first_launch_done': true});
    final prefs = await SharedPreferences.getInstance();
    final cubit = SettingsCubit(prefs);
    expect(cubit.state.theme, AppThemeChoice.system);

    await cubit.setTheme(AppThemeChoice.light);
    expect(RequestLanguage.code, 'ar');
    await cubit.setLanguage(AppLanguage.en);
    expect(RequestLanguage.code, 'en');
    final again = SettingsCubit(prefs);
    expect(again.state.theme, AppThemeChoice.light);
    expect(again.state.language, AppLanguage.en);
    await cubit.close();
    await again.close();
  });
}
