import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';

import '../models/practice_models.dart';
import '../theme/practice_theme.dart';
import '../widgets/practice_widgets.dart';

class SessionSummaryScreen extends StatelessWidget {
  const new({
    super.key,
    required this.result,
    this.onReviewMistakes,
    this.onDone,
  });

  final SessionResult result;
  final VoidCallback? onReviewMistakes;
  final VoidCallback? onDone;

  String _headline(BuildContext context) {
    final l10n = context.l10n;
    final a = result.accuracy;
    if (a >= 0.8) return l10n.practiceHeadlineHigh;
    if (a >= 0.5) return l10n.practiceHeadlineMid;
    return l10n.practiceHeadlineLow;
  }

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);
    final l10n = context.l10n;
    final mistakes = result.missedCards.length;

    return Scaffold(
      backgroundColor: p.bg,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 420,
            child: _TopGlow(p: p),
          ),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    children: [
                      const Center(child: _Medal()),
                      const SizedBox(height: 14),
                      Center(
                        child: Text(
                          l10n.practiceSessionAccomplished,
                          style: PracticeText.labelAccent(p),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Center(
                        child: Text(
                          _headline(context),
                          style: PracticeText.title(p),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Center(child: _AccuracyRing(value: result.accuracy)),
                      const SizedBox(height: 22),
                      _StreakCard(
                        days: result.streakDays,
                        bonus: result.streakBonus,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _StatTile(
                              icon: Icons.check_rounded,
                              color: p.green,
                              value: '${result.mastered}',
                              label: l10n.mastered,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatTile(
                              icon: Icons.refresh_rounded,
                              color: p.orange,
                              value: '${result.toReview}',
                              label: l10n.practiceToReview,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SurfaceCard(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          children: [
                            _Metric(
                              label: l10n.practiceReviewing,
                              value: l10n.practiceTermsCount(result.total),
                            ),
                            const _Divider(),
                            _Metric(
                              label: l10n.practiceDuration,
                              value: result.durationLabel,
                            ),
                            const _Divider(),
                            _Metric(
                              label: l10n.practiceXpEarned,
                              value: l10n.practiceXpValue(result.xp),
                              color: p.green,
                            ),
                          ],
                        ),
                      ),
                      if (result.tricky.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.practiceTrickyTermsTitle,
                              style: PracticeText.label(p),
                            ),
                            Text(
                              l10n.practiceItemsCount(result.tricky.length),
                              style: PracticeText.labelAccent(p)
                                  .copyWith(letterSpacing: 0.2),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SurfaceCard(
                          padding: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (
                                var i = 0;
                                i < result.tricky.length;
                                i++
                              ) ...[
                                if (i > 0)
                                  Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: p.stroke,
                                  ),
                                _TrickyRow(term: result.tricky[i]),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (mistakes > 0 && onReviewMistakes != null) ...[
                        PracticeButton(
                          label: l10n.practiceReviewMistakes,
                          icon: Icons.replay_rounded,
                          badge: mistakes,
                          onPressed: onReviewMistakes,
                        ),
                        const SizedBox(height: 10),
                      ],
                      PracticeButton(
                        label: l10n.done,
                        primary: false,
                        onPressed: onDone ?? () => Navigator.maybePop(context),
                      ),
                    ],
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

class _TopGlow extends StatelessWidget {
  const new({required this.p});

  final PracticePalette p;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.85),
            radius: 0.95,
            colors: [
              p.orange.withValues(alpha: p.isDark ? 0.30 : 0.12),
              p.orange.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}

class _Medal extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: p.orange.withValues(alpha: 0.14),
        border: Border.all(color: p.orange.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(color: p.orange.withValues(alpha: 0.35), blurRadius: 24),
        ],
      ),
      child: SizedBox(
        width: 56,
        height: 56,
        child: Icon(Icons.workspace_premium_rounded, size: 28, color: p.orange),
      ),
    );
  }
}

class _AccuracyRing extends StatelessWidget {
  const new({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return RepaintBoundary(
      child: SizedBox(
        width: 172,
        height: 172,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: value),
          duration: const Duration(milliseconds: 1400),
          curve: Curves.easeOutQuart,
          builder: (context, v, _) => CustomPaint(
            painter: _RingPainter(v, p),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text.rich(
                    TextSpan(
                      text: '${(v * 100).round()}',
                      style: TextStyle(
                        fontSize: 46,
                        fontWeight: FontWeight.w800,
                        height: 1,
                        letterSpacing: -1.5,
                        color: p.text,
                      ),
                      children: [
                        TextSpan(
                          text: '%',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0,
                            color: p.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.practiceAccuracy,
                    style: PracticeText.label(p)
                        .copyWith(fontSize: 10, letterSpacing: 1.6),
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

class _RingPainter extends CustomPainter {
  const new(this.value, this.p);

  final double value;
  final PracticePalette p;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 10.0;
    final center = size.center(Offset.zero);
    // Leave a little room around the ring so the glow is not clipped.
    final radius = (size.shortestSide - stroke) / 2 - 6;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Soft disc inside the ring.
    canvas.drawCircle(
      center,
      radius - stroke,
      Paint()..color = p.orange.withValues(alpha: p.isDark ? 0.06 : 0.04),
    );

    // Track.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = p.stroke,
    );

    if (value <= 0) return;

    const startAngle = -math.pi / 2;
    final sweep = math.pi * 2 * value;

    // Glow under the progress arc.
    canvas.drawArc(
      rect,
      startAngle,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke + 2
        ..strokeCap = StrokeCap.round
        ..color = p.orange.withValues(alpha: p.isDark ? 0.45 : 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );

    // Progress arc. The palette loops (orange -> light -> orange) so the
    // start and end meet without a visible seam, even at 100%.
    canvas.drawArc(
      rect,
      startAngle,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          colors: [p.orange, p.orangeLight, p.orange],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect),
    );

    // Bright dot at the tip while the ring is still filling.
    if (value < 1) {
      final tip =
          center +
          Offset(math.cos(startAngle + sweep), math.sin(startAngle + sweep)) *
              radius;
      canvas.drawCircle(
        tip,
        stroke * 0.22,
        Paint()..color = Colors.white.withValues(alpha: 0.9),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value || old.p != p;
}

class _StreakCard extends StatelessWidget {
  const new({required this.days, required this.bonus});

  final int days;
  final int bonus;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      color: p.orange.withValues(alpha: p.isDark ? 0.08 : 0.06),
      borderColor: p.orange.withValues(alpha: 0.28),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: p.orange,
              borderRadius: const BorderRadius.all(Radius.circular(14)),
            ),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.local_fire_department_rounded,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.practiceStreakExtended,
                  style: PracticeText.strong(p),
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.practiceStreakDays(days),
                  style: PracticeText.body(p).copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          TagChip(
            label: '+$bonus',
            color: p.orange,
            icon: Icons.bolt_rounded,
            iconSize: 14,
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const new({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.16),
            ),
            child: SizedBox(
              width: 34,
              height: 34,
              child: Icon(icon, size: 18, color: color),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: p.text,
                  height: 1.1,
                ),
              ),
              Text(label, style: PracticeText.body(p).copyWith(fontSize: 11.5)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const new({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return Expanded(
      child: Column(
        children: [
          Text(label, style: PracticeText.label(p).copyWith(fontSize: 9.5)),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: color ?? p.text,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return SizedBox(width: 1, height: 30, child: ColoredBox(color: p.stroke));
  }
}

class _TrickyRow extends StatelessWidget {
  const new({required this.term});

  final TrickyTerm term;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);
    final color = term.missed ? p.red : p.amber;
    final tag = term.missed
        ? context.l10n.practiceMissed
        : context.l10n.practiceSlowTag(term.slowSeconds!.toStringAsFixed(1));

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Icon(Icons.priority_high_rounded, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  term.term,
                  style: PracticeText.strong(p).copyWith(fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  term.meaning,
                  style: PracticeText.body(p).copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          TagChip(label: tag, color: color),
        ],
      ),
    );
  }
}
