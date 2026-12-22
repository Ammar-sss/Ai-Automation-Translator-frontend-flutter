import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/core/util/responsive.dart';
import 'package:smart_translator_test/core/widgets/setting_group.dart';
import 'package:smart_translator_test/core/widgets/setting_switch.dart';
import 'package:smart_translator_test/core/widgets/setting_tile.dart';
import 'package:smart_translator_test/l10n/app_localizations.dart';

import '../controller/locale_cubit.dart';
import '../controller/theme_cubit.dart';

class SettingPage extends StatelessWidget {
  const new({super.key});

  String _getLanguageName(BuildContext context, String code) {
    final l10n = AppLocalizations.of(context)!;
    switch (code) {
      case 'en':
        return l10n.english;
      case 'es':
        return l10n.spanish;
      case 'fr':
        return l10n.french;
      case 'ar':
        return l10n.arabic;
      default:
        return l10n.english;
    }
  }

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
              for (final code in ['en', 'es', 'fr', 'ar'])
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 2,
                  ),
                  child: ListTile(
                    selected: code == currentLocale,
                    selectedColor: scheme.primary,
                    selectedTileColor: scheme.primary.withValues(alpha: 0.14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: Text(
                      _getLanguageName(sheetContext, code),
                      style: TextStyle(
                        fontWeight: code == currentLocale
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    trailing: code == currentLocale
                        ? const Icon(Icons.check_circle_rounded)
                        : null,
                    onTap: () => Navigator.pop(sheetContext, code),
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (pickedCode != null && context.mounted) {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      if (context.mounted) {
        context.read<LocaleCubit>().setLocale(Locale(pickedCode));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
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
                        final langName = _getLanguageName(
                          context,
                          localeState.locale.languageCode,
                        );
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
      ),
    );
  }
}
