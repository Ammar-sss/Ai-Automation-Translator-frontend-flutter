import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';

import '../theme/practice_theme.dart';
import '../widgets/practice_widgets.dart';

/// Shown when the learner has fewer saved terms than needed to practise.
class FlashcardsEmptyScreen extends StatelessWidget {
  const new({
    super.key,
    required this.savedCount,
    this.requiredCount = 5,
    this.recommended = const ['Serendipity', 'Epiphany', 'Luminescence'],
    this.onTranslate,
    this.onBrowse,
    this.onAddWord,
    this.onViewAll,
  });

  final int savedCount;
  final int requiredCount;
  final List<String> recommended;
  final VoidCallback? onTranslate;
  final VoidCallback? onBrowse;
  final ValueChanged<String>? onAddWord;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);
    final l10n = context.l10n;
    final remaining = (requiredCount - savedCount).clamp(0, requiredCount);
    final progress = requiredCount == 0
        ? 1.0
        : (savedCount / requiredCount).clamp(0.0, 1.0);
    final percent = (progress * 100).round();

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  _DeckIllustration(saved: savedCount, goal: requiredCount),
                  const SizedBox(height: 8),
                  Center(
                    child: TagChip(
                      label: l10n.practiceDeckIncomplete,
                      color: p.orange,
                      icon: Icons.circle,
                      iconSize: 6,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: Text(
                      l10n.practiceNotEnoughTermsTitle,
                      style: PracticeText.title(p),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text.rich(
                    TextSpan(
                      style: PracticeText.body(p),
                      children: [
                        TextSpan(
                          text: l10n.practiceNotEnoughTermsPrefix(
                            requiredCount,
                          ),
                        ),
                        TextSpan(
                          text: l10n.practiceNotEnoughTermsSaved(savedCount),
                          style: TextStyle(
                            color: p.orange,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.trending_up_rounded,
                              size: 18,
                              color: p.orange,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.practiceReadinessMilestone,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: p.text,
                                ),
                              ),
                            ),
                            Text(
                              l10n.practiceTermsSavedProgress(
                                savedCount,
                                requiredCount,
                              ),
                              style: PracticeText.labelAccent(p)
                                  .copyWith(fontSize: 9.5),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        PracticeProgressBar(value: progress, height: 6),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.practiceMoreToUnlock(remaining),
                              style: PracticeText.body(p)
                                  .copyWith(fontSize: 12),
                            ),
                            Text(
                              '$percent%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: p.orange,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  PracticeButton(
                    label: l10n.practiceTranslateWord,
                    icon: Icons.translate_rounded,
                    onPressed: onTranslate,
                  ),
                  const SizedBox(height: 10),
                  PracticeButton(
                    label: l10n.practiceBrowseVocabulary,
                    icon: Icons.library_books_rounded,
                    primary: false,
                    onPressed: onBrowse,
                  ),
                  if (recommended.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.practiceQuickAddRecommended,
                          style: PracticeText.label(p),
                        ),
                        GestureDetector(
                          onTap: onViewAll,
                          child: Text(
                            l10n.viewAll,
                            style: PracticeText.labelAccent(p)
                                .copyWith(letterSpacing: 0.2),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final w in recommended)
                          _QuickAddChip(
                            word: w,
                            onTap: () => onAddWord?.call(w),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 20),
                  const _ProTip(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeckIllustration extends StatelessWidget {
  const new({required this.saved, required this.goal});

  final int saved;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return RepaintBoundary(
      child: SizedBox(
        height: 160,
        child: Stack(
          alignment: Alignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    p.orange.withValues(alpha: 0.22),
                    p.orange.withValues(alpha: 0),
                  ],
                ),
              ),
              child: const SizedBox(width: 170, height: 170),
            ),
            Transform.rotate(
              angle: -0.14,
              child: const _MiniCard(opacity: 0.35),
            ),
            Transform.rotate(angle: 0.07, child: const _MiniCard(opacity: 0.6)),
            _MiniCard(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: p.orange.withValues(alpha: 0.2),
                          ),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: Icon(
                              Icons.bookmark_rounded,
                              size: 12,
                              color: p.orange,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '$saved / $goal',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: p.orange,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    _Bar(width: 92, color: p.stroke),
                    const SizedBox(height: 6),
                    _Bar(width: 60, color: p.orange.withValues(alpha: 0.7)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  const new({this.opacity = 1, this.child});

  final double opacity;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surfaceHigh.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.stroke),
      ),
      child: SizedBox(width: 150, height: 96, child: child),
    );
  }
}

class _Bar extends StatelessWidget {
  const new({required this.width, required this.color});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
      child: SizedBox(width: width, height: 6),
    );
  }
}

class _QuickAddChip extends StatelessWidget {
  const new({required this.word, required this.onTap});

  final String word;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return Material(
      color: p.surfaceHigh,
      shape: StadiumBorder(side: BorderSide(color: p.stroke)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 7, 8, 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                word,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: p.text,
                ),
              ),
              const SizedBox(width: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.orange.withValues(alpha: 0.2),
                ),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: Icon(Icons.add_rounded, size: 14, color: p.orange),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProTip extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);
    final l10n = context.l10n;

    return SurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.amber.withValues(alpha: 0.16),
            ),
            child: SizedBox(
              width: 36,
              height: 36,
              child: Icon(Icons.lightbulb_rounded, size: 18, color: p.amber),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.practiceProTipLabel,
                  style: PracticeText.labelAccent(p),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.practiceProTipBody,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: p.textDim,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
