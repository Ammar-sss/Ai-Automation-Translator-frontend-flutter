import 'dart:async';

import 'package:flutter/services.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/app_snackbar.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/network/elevenlabs_service.dart';
import 'package:smart_translator_test/core/services/audio_player_service.dart';
import 'package:smart_translator_test/core/util/rtl_helper.dart';

import '../../../../core/util/responsive.dart';
import '../controller/translate_cubit.dart';
import 'translate_style.dart';

class ResultCard extends StatelessWidget {
  const new({
    super.key,
    required this.state,
    required this.isSaving,
    required this.onSave,
    required this.targetLanguageCode,
    this.elevenLabsService,
  });

  final TranslateLoaded state;
  final ValueNotifier<bool> isSaving;
  final VoidCallback onSave;
  final String targetLanguageCode;
  final ElevenLabsService? elevenLabsService;

  static final ButtonStyle _onHero = IconButton.styleFrom(
    backgroundColor: Colors.white.withValues(alpha: 0.18),
    foregroundColor: Colors.white,
  );

  ElevenLabsService _resolveTtsService(BuildContext context) {
    if (elevenLabsService != null) return elevenLabsService!;
    try {
      return context.read<ElevenLabsService>();
    } on ProviderNotFoundException {
      return ElevenLabsService();
    }
  }

  void _copyResult(BuildContext context) {
    final res = state.translation;
    final buffer = StringBuffer();
    buffer.writeln(res.termWord);
    if (res.termDefinitions.isNotEmpty) {
      buffer.writeln(
        context.l10n.clipboardMeanings(res.termDefinitions.join(', ')),
      );
    }
    if (res.exampleSentence.isNotEmpty) {
      buffer.writeln(context.l10n.clipboardExample(res.exampleSentence));
      if (res.exampleDefinition.isNotEmpty) {
        buffer.writeln(
          context.l10n.clipboardTranslation(res.exampleDefinition),
        );
      }
    }
    unawaited(Clipboard.setData(ClipboardData(text: buffer.toString())));
    showAppSnackBar(context, context.l10n.translationCopied);
  }

  Future<void> _pronounceResult(BuildContext context) async {
    final res = state.translation;
    final ttsService = _resolveTtsService(context);
    showAppSnackBar(context, context.l10n.synthesizingSpeech(res.termWord));
    try {
      final audioBytes = await ttsService.textToSpeech(
        res.termWord,
        languageCode: targetLanguageCode,
      );
      if (!context.mounted) return;
      if (audioBytes != null) {
        await AudioPlayerService().playBytes(audioBytes);
      } else {
        showAppSnackBar(context, context.l10n.failedToGenerateSpeech);
      }
    } on Object catch (e) {
      if (!context.mounted) return;
      showAppSnackBar(context, context.l10n.errorPlayingAudio(e.toString()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final res = state.translation;
    final isRtl = isRtlText(targetLanguageCode, res.termWord);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(8),
        decoration: panelDecoration(context, radius: 28),
        child: wrapRtl(
          langCode: targetLanguageCode,
          text: res.termWord,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Translated Word Header & Copy Action
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [heroStart, heroEnd],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        res.termWord,
                        style: text.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: isRtl ? 0 : -0.5,
                          color: Colors.white,
                          height: 1.15,
                        ),
                        textAlign: isRtl ? TextAlign.right : TextAlign.left,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton.filledTonal(
                          onPressed: () => _pronounceResult(context),
                          tooltip: l10n.pronounceTranslation,
                          style: _onHero,
                          icon: const Icon(Icons.volume_up_rounded, size: 20),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          onPressed: () => _copyResult(context),
                          tooltip: l10n.copyTranslation,
                          style: _onHero,
                          icon: const Icon(Icons.copy_rounded, size: 20),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.all(context.wp(3)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: context.hp(1)),

                    // Meanings / Definitions Section
                    Row(
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          size: 16,
                          color: scheme.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.meanings,
                          style: text.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: context.hp(1)),
                    LayoutBuilder(
                      builder: (context, constraints) => Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final def in res.termDefinitions)
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: constraints.maxWidth,
                              ),
                              child: Chip(
                                label: Text(
                                  def,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: scheme.onSecondaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                backgroundColor: scheme.secondaryContainer,
                                side: BorderSide.none,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (res.exampleSentence.isNotEmpty) ...[
                      SizedBox(height: context.hp(3)),
                      Row(
                        children: [
                          Icon(
                            Icons.format_quote_rounded,
                            size: 16,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.exampleSentence,
                            style: text.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: context.hp(1)),
                      Text(
                        res.exampleSentence,
                        style: text.bodyLarge?.copyWith(
                          color: scheme.onSurface,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: isRtl ? TextAlign.right : TextAlign.left,
                      ),
                      if (res.exampleDefinition.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          res.exampleDefinition,
                          style: text.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                          textAlign: isRtl ? TextAlign.right : TextAlign.left,
                        ),
                      ],
                    ],
                    SizedBox(height: context.hp(3)),
                    ValueListenableBuilder<bool>(
                      valueListenable: isSaving,
                      builder: (context, saving, _) {
                        return SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: saving ? null : onSave,
                            icon: saving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.bookmark_add_outlined,
                                    size: 20,
                                  ),
                            label: Text(
                              saving
                                  ? l10n.savingToVocabulary
                                  : l10n.saveToVocabulary,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: heroStart,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: heroStart.withValues(
                                alpha: 0.55,
                              ),
                              disabledForegroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(27),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
