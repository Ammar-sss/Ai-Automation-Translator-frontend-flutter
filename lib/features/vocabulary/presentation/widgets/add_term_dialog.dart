import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/core/util/translation_language.dart';
import 'package:smart_translator_test/features/translate/presentation/widgets/language_dropdown.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';

/// Bottom sheet for adding a term by hand. Laid out like the term detail
/// sheet, so what you type looks the way it will once saved.
class AddTermDialog extends StatefulWidget {
  const new({super.key, required this.folderName});

  final String folderName;

  /// Returns the new [Term], or null if dismissed.
  static Future<Term?> show(
    BuildContext context, {
    required String folderName,
  }) {
    return showModalBottomSheet<Term>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => AddTermDialog(folderName: folderName),
    );
  }

  @override
  State<AddTermDialog> createState() => AddTermDialogState();
}

class AddTermDialogState extends State<AddTermDialog> {
  final _word = TextEditingController();
  final List<TextEditingController> _definitionControllers = [
    TextEditingController(),
  ];
  final _example = TextEditingController();
  final _exampleDefinition = TextEditingController();

  TranslationLanguage _sourceLanguage = TranslationLanguage.english;
  TranslationLanguage _targetLanguage = TranslationLanguage.arabic;

  @override
  void dispose() {
    _word.dispose();
    for (final controller in _definitionControllers) {
      controller.dispose();
    }
    _example.dispose();
    _exampleDefinition.dispose();
    super.dispose();
  }

  void _addDefinitionField() {
    setState(() {
      _definitionControllers.add(TextEditingController());
    });
  }

  void _removeDefinitionField(int index) {
    if (_definitionControllers.length > 1) {
      setState(() {
        _definitionControllers[index].dispose();
        _definitionControllers.removeAt(index);
      });
    }
  }

  void _submit() {
    final word = _word.text.trim();
    if (word.isEmpty) return;

    final defs = _definitionControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .map((text) => TermDefinition(id: 0, definition: text))
        .toSet();

    final ex = _example.text.trim();
    final exDef = _exampleDefinition.text.trim();

    Navigator.pop(
      context,
      Term(
        id: 0,
        termWord: word,
        sourceLanguage: _sourceLanguage.backendValue,
        targetLanguage: _targetLanguage.backendValue,
        termDefinitions: defs,
        termExamples: ex.isNotEmpty
            ? {Example(id: 0, exampleSentence: ex)}
            : {},
        exampleDefinitions: exDef.isNotEmpty
            ? {ExampleDefinition(id: 0, exampleDefinition: exDef)}
            : {},
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Padding(
      // Keeps the sheet and its button above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 16),
                  const _SectionHeader(
                    icon: Icons.language_rounded,
                    title: 'Source Language (Term)',
                  ),
                  const SizedBox(height: 8),
                  LanguageDropdown(
                    selectedValue: _sourceLanguage,
                    onChanged: (lang) {
                      if (lang != null) setState(() => _sourceLanguage = lang);
                    },
                  ),
                  const SizedBox(height: 16),
                  ListenableBuilder(
                    listenable: Listenable.merge([
                      ..._definitionControllers,
                      _example,
                    ]),
                    builder: (context, _) {
                      final filledDefsCount = _definitionControllers
                          .where((c) => c.text.trim().isNotEmpty)
                          .length;
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _CountChip(
                            icon: Icons.book_outlined,
                            label: l10n.definitionCount(filledDefsCount),
                          ),
                          _CountChip(
                            icon: Icons.format_quote_rounded,
                            label: l10n.exampleCount(
                              _example.text.trim().isEmpty ? 0 : 1,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  const _SectionHeader(
                    icon: Icons.menu_book_rounded,
                    title: 'Definitions', // or l10n.definitions
                  ),
                  const SizedBox(height: 8),
                  LanguageDropdown(
                    selectedValue: _targetLanguage,
                    onChanged: (lang) {
                      if (lang != null) setState(() => _targetLanguage = lang);
                    },
                  ),
                  const SizedBox(height: 12),
                  for (int i = 0; i < _definitionControllers.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _InputCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${i + 1}',
                              style: text.bodySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _PlainField(
                              controller: _definitionControllers[i],
                              hint: l10n.definitionHint,
                              style: text.bodyLarge,
                              minLines: 2,
                            ),
                          ),
                          if (_definitionControllers.length > 1) ...[
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => _removeDefinitionField(i),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                                color: scheme.error,
                              ),
                              tooltip: 'Remove definition',
                              constraints: const BoxConstraints(),
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _addDefinitionField,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add definition'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionHeader(
                    icon: Icons.subtitles_outlined,
                    title: l10n.examples,
                  ),
                  const SizedBox(height: 12),
                  _InputCard(
                    child: Column(
                      children: [
                        _PlainField(
                          controller: _example,
                          hint: l10n.exampleSentenceField,
                          style: text.bodyLarge?.copyWith(
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Divider(height: 24, color: panelBorder(context)),
                        _PlainField(
                          controller: _exampleDefinition,
                          hint: l10n.exampleTranslation,
                          style: text.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                          onSubmit: _submit,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Pinned, so saving never needs a scroll.
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _word,
              builder: (context, value, _) => FilledButton.icon(
                onPressed: value.text.trim().isEmpty ? null : _submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: heroStart,
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  l10n.add,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 12, 16),
      decoration: BoxDecoration(
        gradient: heroGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.addToFolderTitle(widget.folderName),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton.filledTonal(
                onPressed: () => Navigator.pop(context),
                tooltip: l10n.cancel,
                style: onHeroButtonStyle,
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          _PlainField(
            controller: _word,
            hint: l10n.wordHint,
            autofocus: true,
            cursorColor: Colors.white,
            hintColor: Colors.white.withValues(alpha: 0.55),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          Text(
            l10n.wordRequired,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

/// Borderless field that sits inside a card. Text direction follows what is
/// typed, so Arabic and Kurdish read correctly in an English interface.
class _PlainField extends StatelessWidget {
  const new({
    required this.controller,
    required this.hint,
    this.style,
    this.hintColor,
    this.cursorColor,
    this.autofocus = false,
    this.minLines = 1,
    this.onSubmit,
  });

  static final RegExp _startsRtl = RegExp(
    r'^[^A-Za-z\u00C0-\u024F\u0400-\u04FF]*[\u0591-\u08FF]',
  );

  final TextEditingController controller;
  final String hint;
  final TextStyle? style;
  final Color? hintColor;
  final Color? cursorColor;
  final bool autofocus;
  final int minLines;

  /// Set on the last field only: shows "done" and saves.
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    final muted =
        hintColor ??
        Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.7);

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        autofocus: autofocus,
        minLines: minLines,
        maxLines: 4,
        keyboardType: TextInputType.text,
        textInputAction: onSubmit == null
            ? TextInputAction.next
            : TextInputAction.done,
        onSubmitted: onSubmit == null ? null : (_) => onSubmit!(),
        textDirection: value.text.isEmpty
            ? null
            : _startsRtl.hasMatch(value.text)
            ? TextDirection.rtl
            : TextDirection.ltr,
        style: style,
        cursorColor: cursorColor,
        decoration: InputDecoration(
          hintText: hint,
          hintMaxLines: 2,
          hintStyle: style?.copyWith(color: muted),
          filled: false,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 4),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }
}

/// Panel that outlines itself while one of its fields has focus.
class _InputCard extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      child: Builder(
        builder: (context) {
          final focused = Focus.of(context).hasFocus;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: panelFill(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: focused
                    ? Theme.of(context).colorScheme.primary
                    : panelBorder(context),
                width: 1.4,
              ),
            ),
            child: child,
          );
        },
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const new({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: panelDecoration(context, radius: 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const new({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}
