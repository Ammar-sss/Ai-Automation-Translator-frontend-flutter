import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_translator_test/core/util/responsive.dart';
import 'package:smart_translator_test/features/user/presentation/widgets/setting_group.dart';
import 'package:smart_translator_test/features/user/presentation/widgets/setting_switch.dart';
import 'package:smart_translator_test/features/user/presentation/widgets/setting_title.dart';
import 'package:smart_translator_test/l10n/app_localizations.dart';

import '../controller/locale_cubit.dart';
import '../controller/locale_state.dart';
import '../controller/theme_cubit.dart';

class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  static const Map<String, String> _languages = {
    'en': 'English',
    'es': 'Spanish',
    'fr': 'French',
  };

  Future<void> _pickLanguage(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final currentLocale = context.read<LocaleCubit>().state.locale.languageCode;
    final pickedCode = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final scheme = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  l10n.selectLanguage,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              for (final entry in _languages.entries)
                ListTile(
                  title: Text(entry.value),
                  trailing: entry.key == currentLocale
                      ? Icon(Icons.check_rounded, color: scheme.primary)
                      : null,
                  onTap: () => Navigator.pop(sheetContext, entry.key),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (pickedCode != null && context.mounted) {
      context.read<LocaleCubit>().setLocale(Locale(pickedCode));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.settings,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        scrolledUnderElevation: 0,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: context.isTablet ? 650 : double.infinity,
          ),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              SettingsGroup(
                title: l10n.preferences,
                children: [
                  BlocBuilder<LocaleCubit, LocaleState>(
                    builder: (context, localeState) {
                      final langName =
                          _languages[localeState.locale.languageCode] ??
                          'English';
                      return SettingTile(
                        icon: Icons.language_outlined,
                        title: l10n.language,
                        subtitle: langName,
                        onTap: () => _pickLanguage(context),
                      );
                    },
                  ),
                  BlocSelector<ThemeCubit, ThemeState, bool>(
                    selector: (state) => state.themeMode == ThemeMode.dark,
                    builder: (context, isDarkMode) {
                      return SettingSwitch(
                        icon: Icons.dark_mode_outlined,
                        title: l10n.darkTheme,
                        subtitle: l10n.darkThemeSubtitle,
                        value: isDarkMode,
                        onChanged: (value) {
                          context.read<ThemeCubit>().toggleTheme(value);
                        },
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
