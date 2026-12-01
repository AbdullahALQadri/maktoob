import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/locale/l10n_context.dart';
import '../../../../core/widgets/page/page_kit.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

/// Light, the navy night, or as the phone is set (the default).
class ThemeCard extends StatelessWidget {
  const ThemeCard({super.key});

  static const _choices = [
    (AppThemeChoice.system, Icons.brightness_auto_outlined, 'settings_theme_system'),
    (AppThemeChoice.light, Icons.light_mode_outlined, 'settings_theme_light'),
    (AppThemeChoice.dark, Icons.dark_mode_outlined, 'settings_theme_dark'),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) => PageCard.rows(
        title: context.tr('settings_theme'),
        rows: [
          for (final (choice, icon, key) in _choices)
            PageRow(
              key: Key('theme_${choice.name}'),
              icon: icon,
              title: context.tr(key),
              selected: state.theme == choice,
              onTap: () => context.read<SettingsCubit>().setTheme(choice),
            ),
        ],
      ),
    );
  }
}
