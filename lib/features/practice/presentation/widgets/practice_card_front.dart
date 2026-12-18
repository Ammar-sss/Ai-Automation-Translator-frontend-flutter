import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/pill.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/speak_button.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';

class PracticeCardFront extends StatelessWidget {
  const new({
    super.key,
    required this.term,
    required this.isPlayingAudio,
    required this.onSpeakPressed,
    this.onTap,
  });

  final Term term;
  final bool isPlayingAudio;
  final VoidCallback onSpeakPressed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    final languageLabel =
        (term.targetLanguage != null && term.targetLanguage!.isNotEmpty)
        ? term.targetLanguage!.toUpperCase()
        : l10n.vocabulary;
    final sourceLabel =
        (term.sourceLanguage != null && term.sourceLanguage!.isNotEmpty)
        ? term.sourceLanguage!.toUpperCase()
        : null;

    return GestureDetector(
      onTap: onTap,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 430;

          return Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.35),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Pill(
                            color: scheme.surfaceContainerHigh,
                            child: Text(
                              languageLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          if (sourceLabel != null)
                            Pill(
                              color: scheme.primaryContainer.withValues(
                                alpha: 0.5,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              child: Text(
                                '$sourceLabel → $languageLabel',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SpeakButton(
                      isLoading: isPlayingAudio,
                      onPressed: onSpeakPressed,
                    ),
                  ],
                ),

                const Spacer(),

                Text(
                  term.termWord,
                  textAlign: TextAlign.center,
                  style: text.headlineLarge?.copyWith(
                    fontSize: compact ? 32 : 40,
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 10),

                Center(
                  child: Pill(
                    color: scheme.surfaceContainerHigh,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '/${term.termWord.toLowerCase()}/',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),
              ],
            ),
          );
        },
      ),
    );
  }
}
