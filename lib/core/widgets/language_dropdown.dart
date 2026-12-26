import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/core/util/responsive.dart';
import 'package:smart_translator_test/core/util/translation_language.dart';

/// Pill-shaped language picker for source and target language selection.
class LanguageDropdown extends StatelessWidget {
  const new({super.key, required this.selectedValue, required this.onChanged});

  final TranslationLanguage selectedValue;
  final ValueChanged<TranslationLanguage?> onChanged;

  static const List<TranslationLanguage> _languages =
      TranslationLanguage.values;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      height: 48,
      padding: EdgeInsets.symmetric(horizontal: context.wp(3.5)),
      decoration: panelDecoration(context, radius: 24),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TranslationLanguage>(
          value: selectedValue,
          isExpanded: true,
          dropdownColor: menuFill(context),
          borderRadius: BorderRadius.circular(18),
          icon: Icon(
            Icons.unfold_more_rounded,
            size: context.sp(20, min: 18, max: 24),
            color: scheme.primary,
          ),
          style: TextStyle(
            fontSize: context.sp(15, min: 14, max: 17),
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
          items: [
            for (final lang in _languages)
              DropdownMenuItem<TranslationLanguage>(
                value: lang,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.localizedLanguageName(lang),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: lang == selectedValue
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: lang == selectedValue
                              ? scheme.primary
                              : scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}
