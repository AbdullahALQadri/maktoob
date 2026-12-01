import 'package:equatable/equatable.dart';

enum AppLanguage { ar, en, tr }

/// Light, the navy night, or whatever the phone uses (the default).
enum AppThemeChoice { system, light, dark }

class SettingsState extends Equatable {
  final AppLanguage language;
  final AppThemeChoice theme;
  final bool isLoading;

  const SettingsState({
    this.language = AppLanguage.ar, // Arabic as default
    this.theme = AppThemeChoice.system,
    this.isLoading = false,
  });

  SettingsState copyWith({AppLanguage? language, AppThemeChoice? theme, bool? isLoading}) {
    return SettingsState(
      language: language ?? this.language,
      theme: theme ?? this.theme,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [language, theme, isLoading];
}
