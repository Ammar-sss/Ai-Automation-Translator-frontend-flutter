import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/accuracy_ring_painter.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/summary_stat_tile.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/tricky_term_row.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';

/// End-of-session results: accuracy ring, stats, tricky terms and actions.
///
/// The tricky terms scroll lazily while the actions stay pinned at the bottom.
class SessionSummaryView extends StatelessWidget {
  const new({
    super.key,
    required this.totalCards,
    required this.masteredCount,
    required this.trickyTerms,
    required this.duration,
    required this.onReviewTricky,
    required this.onDone,
  });

  final int totalCards;
  final int masteredCount;
  final List<Term> trickyTerms;
  final Duration duration;
  final VoidCallback onReviewTricky;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;

    final accuracy = totalCards > 0
        ? (masteredCount / totalCards * 100).round()
        : 0;
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    final timeLabel = minutes > 0
        ? l10n.timeMinutesSeconds(minutes, seconds)
        : l10n.timeSeconds(seconds);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Column(
                    children: [
                      _AccuracyRing(accuracy: accuracy),
                      const SizedBox(height: 20),
                      Text(
                        accuracy >= 80
                            ? l10n.strongSession
                            : l10n.keepPracticing,
                        textAlign: TextAlign.center,
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.cardsInTime(totalCards, timeLabel),
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: SummaryStatTile(
                              icon: Icons.check_rounded,
                              color: scheme.primary,
                              value: '$masteredCount',
                              label: l10n.mastered,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SummaryStatTile(
                              icon: Icons.refresh_rounded,
                              color: scheme.tertiary,
                              value: '${trickyTerms.length}',
                              label: l10n.toReview,
                            ),
                          ),
                        ],
                      ),
                      if (trickyTerms.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            l10n.trickyTerms,
                            style: text.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                sliver: SliverList.builder(
                  itemCount: trickyTerms.length,
                  itemBuilder: (context, index) =>
                      TrickyTermRow(term: trickyTerms[index]),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: _SummaryActions(
            trickyCount: trickyTerms.length,
            onReviewTricky: onReviewTricky,
            onDone: onDone,
          ),
        ),
      ],
    );
  }
}

class _AccuracyRing extends StatelessWidget {
  const new({required this.accuracy});

  final int accuracy;

  static const double _size = 168;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: context.l10n.accuracySemantics(accuracy),
      excludeSemantics: true,
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: _size,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: accuracy / 100),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) => CustomPaint(
              painter: AccuracyRingPainter(
                progress: value,
                track: scheme.surfaceContainerHighest,
                start: scheme.primary,
                end: scheme.primary,
                strokeWidth: 14,
              ),
              child: child,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$accuracy%',
                    style: text.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Text(
                    context.l10n.accuracyLabel,
                    style: text.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryActions extends StatelessWidget {
  const new({
    required this.trickyCount,
    required this.onReviewTricky,
    required this.onDone,
  });

  final int trickyCount;
  final VoidCallback onReviewTricky;
  final VoidCallback onDone;

  static final ButtonStyle _style = FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(52),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (trickyCount == 0) {
      return FilledButton.icon(
        onPressed: onDone,
        style: _style,
        icon: const Icon(Icons.check_rounded),
        label: Text(context.l10n.done),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: onReviewTricky,
          style: _style,
          icon: const Icon(Icons.replay_rounded),
          label: Text(context.l10n.reviewTrickyTerms(trickyCount)),
        ),
        const SizedBox(height: 8),
        FilledButton.tonal(
          onPressed: onDone,
          style: _style,
          child: Text(context.l10n.done),
        ),
      ],
    );
  }
}
