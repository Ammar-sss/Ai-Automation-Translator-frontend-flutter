import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/app_snackbar.dart';
import 'package:smart_translator_test/core/network/elevenlabs_service.dart';
import 'package:smart_translator_test/core/services/audio_player_service.dart';
import 'package:smart_translator_test/core/util/language_detect.dart';
import 'package:smart_translator_test/core/util/rtl_helper.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';

class VocabularyDetail extends StatelessWidget {
  final Term term;
  final ElevenLabsService? elevenLabsService;

  const VocabularyDetail({
    super.key,
    required this.term,
    this.elevenLabsService,
  });

  ElevenLabsService _resolveTtsService(BuildContext context) {
    if (elevenLabsService != null) return elevenLabsService!;
    try {
      return context.read<ElevenLabsService>();
    } on ProviderNotFoundException {
      return ElevenLabsService();
    }
  }

  /// Opens the detail as a bottom sheet.
  static Future<void> show(BuildContext context, Term term) {
    final scheme = Theme.of(context).colorScheme;
    ElevenLabsService? ttsService;
    try {
      ttsService = context.read<ElevenLabsService>();
    } on ProviderNotFoundException {
      ttsService = null;
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: scheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) =>
          VocabularyDetail(term: term, elevenLabsService: ttsService),
    );
  }

  void _copyWord(BuildContext context) {
    Clipboard.setData(ClipboardData(text: term.termWord));
    showAppSnackBar(context, '"${term.termWord}" copied to clipboard');
  }

  Future<void> _speak(BuildContext context, String text) async {
    final ttsService = _resolveTtsService(context);
    showAppSnackBar(context, 'Synthesizing speech...');
    try {
      final audioBytes = await ttsService.textToSpeech(
        text,
        languageCode: detectLanguageCode(text),
      );
      if (!context.mounted) return;
      if (audioBytes != null) {
        await AudioPlayerService().playBytes(audioBytes);
      } else {
        showAppSnackBar(context, 'Failed to generate speech.');
      }
    } catch (e) {
      if (!context.mounted) return;
      showAppSnackBar(context, 'Error playing audio: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final definitions = term.termDefinitions.toList(growable: false);
    final examples = term.termExamples.toList(growable: false);
    final translations = term.exampleDefinitions.toList(growable: false);
    final paired = translations.length == examples.length;

    final mediaQuery = MediaQuery.of(context);
    final maxHeight = mediaQuery.size.height * 0.85;
    final isRtl = isRtlText(term.sourceLanguage, term.termWord);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: wrapRtl(
            langCode: term.sourceLanguage,
            text: term.termWord,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero Header with Word & Action Buttons
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        term.termWord,
                        style: text.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: scheme.onSurface,
                        ),
                        textAlign: isRtl ? TextAlign.right : TextAlign.left,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton.filledTonal(
                          onPressed: () => _speak(context, term.termWord),
                          tooltip: 'Pronounce word',
                          icon: const Icon(Icons.volume_up_rounded, size: 20),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          onPressed: () => _copyWord(context),
                          tooltip: 'Copy word',
                          icon: const Icon(Icons.copy_rounded, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Summary Stats Chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StatBadge(
                      icon: Icons.book_outlined,
                      label:
                          '${definitions.length} ${definitions.length == 1 ? 'definition' : 'definitions'}',
                    ),
                    if (examples.isNotEmpty)
                      _StatBadge(
                        icon: Icons.format_quote_rounded,
                        label:
                            '${examples.length} ${examples.length == 1 ? 'example' : 'examples'}',
                      ),
                  ],
                ),
                const SizedBox(height: 24),

                // Definitions Section
                _SectionHeader(
                  icon: Icons.menu_book_rounded,
                  title: 'Definitions',
                ),
                const SizedBox(height: 12),
                if (definitions.isEmpty)
                  _EmptyCard(
                    icon: Icons.book_outlined,
                    message: 'No definitions available for this word.',
                  )
                else
                  for (final (i, def) in definitions.indexed)
                    _DefinitionCard(
                      index: i + 1,
                      definition: def.definition,
                      onPronounce: () => _speak(context, def.definition),
                      isRtl: isRtl,
                    ),

                const SizedBox(height: 24),

                // Examples Section
                _SectionHeader(
                  icon: Icons.subtitles_outlined,
                  title: 'Examples',
                ),
                const SizedBox(height: 12),
                if (examples.isEmpty)
                  _EmptyCard(
                    icon: Icons.subtitles_outlined,
                    message: 'No examples available for this word.',
                  )
                else
                  for (final (i, ex) in examples.indexed)
                    _ExampleCard(
                      index: i + 1,
                      example: ex.exampleSentence,
                      translation: paired
                          ? translations[i].exampleDefinition
                          : null,
                      onPronounce: () => _speak(context, ex.exampleSentence),
                      isRtl: isRtl,
                    ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: text.bodySmall?.copyWith(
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
  final IconData icon;
  final String title;

  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(icon, size: 18, color: scheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: text.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: scheme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _DefinitionCard extends StatelessWidget {
  final int index;
  final String definition;
  final VoidCallback onPronounce;
  final bool isRtl;

  const _DefinitionCard({
    required this.index,
    required this.definition,
    required this.onPronounce,
    required this.isRtl,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$index',
              style: text.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              definition,
              style: text.bodyMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
              textAlign: isRtl ? TextAlign.right : TextAlign.left,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: onPronounce,
            tooltip: 'Pronounce',
            icon: Icon(
              Icons.volume_up_rounded,
              size: 18,
              color: scheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  final int index;
  final String example;
  final String? translation;
  final VoidCallback onPronounce;
  final bool isRtl;

  const _ExampleCard({
    required this.index,
    required this.example,
    this.translation,
    required this.onPronounce,
    required this.isRtl,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  '"$example"',
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurface,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: isRtl ? TextAlign.right : TextAlign.left,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: onPronounce,
                tooltip: 'Pronounce example',
                icon: Icon(
                  Icons.volume_up_rounded,
                  size: 18,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          if (translation != null && translation!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              translation!,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              textAlign: isRtl ? TextAlign.right : TextAlign.left,
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyCard({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, size: 28, color: scheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(
            message,
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
