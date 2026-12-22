import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/practice_models.dart';
import '../theme/practice_theme.dart';
import '../widgets/practice_widgets.dart';
import 'session_summary_screen.dart';

/// Active flashcard session: flip card, Again / Got it, progress.
class FlashcardSessionScreen extends StatefulWidget {
  const new({super.key, required this.cards, this.onSpeak, this.onFinished})
    : assert(cards.length > 0, 'Cards list cannot be empty');

  final List<Flashcard> cards;

  /// Hook up text-to-speech here.
  final ValueChanged<String>? onSpeak;
  final ValueChanged<SessionResult>? onFinished;

  @override
  State<FlashcardSessionScreen> createState() => _FlashcardSessionScreenState();
}

class _FlashcardSessionScreenState extends State<FlashcardSessionScreen>
    with SingleTickerProviderStateMixin {
  static const _slowThresholdSeconds = 8.0;

  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  final Stopwatch _session = Stopwatch()..start();
  final Stopwatch _card = Stopwatch()..start();
  final List<Flashcard> _missed = [];
  final List<TrickyTerm> _slow = [];

  int _index = 0;
  int _mastered = 0;
  bool _back = false;

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.selectionClick();
    setState(() => _back = !_back);
    if (_back) {
      _flip.forward();
    } else {
      _flip.reverse();
    }
  }

  void _answer(bool gotIt) {
    HapticFeedback.lightImpact();
    final card = widget.cards[_index];
    final seconds = _card.elapsedMilliseconds / 1000;

    if (gotIt) {
      _mastered++;
      if (seconds > _slowThresholdSeconds) {
        _slow.add(
          TrickyTerm(
            term: card.term,
            meaning: card.meaning,
            slowSeconds: seconds,
          ),
        );
      }
    } else {
      _missed.add(card);
    }

    if (_index + 1 >= widget.cards.length) {
      _finish();
      return;
    }
    _flip.value = 0;
    _card
      ..reset()
      ..start();
    setState(() {
      _index++;
      _back = false;
    });
  }

  void _confirmQuit() {
    showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('End this session?'),
          content: const Text('Your progress in this session won’t be saved.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep practicing'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx, true);
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
              ),
              child: const Text('End session'),
            ),
          ],
        );
      },
    );
  }

  void _finish() {
    _session.stop();
    final result = SessionResult(
      total: widget.cards.length,
      mastered: _mastered,
      duration: _session.elapsed,
      tricky: [
        ..._missed.map((c) => TrickyTerm(term: c.term, meaning: c.meaning)),
        ..._slow,
      ],
      missedCards: List.of(_missed),
    );

    if (widget.onFinished != null) {
      widget.onFinished!(result);
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (ctx) => SessionSummaryScreen(
          result: result,
          onDone: () => Navigator.of(ctx).pop(),
          onReviewMistakes: result.missedCards.isEmpty
              ? null
              : () => Navigator.of(ctx).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => FlashcardSessionScreen(
                      cards: result.missedCards,
                      onSpeak: widget.onSpeak,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);
    final cards = widget.cards;
    final card = cards[_index];
    final front = _FrontFace(card: card, onSpeak: widget.onSpeak);
    final back = _BackFace(card: card, onSpeak: widget.onSpeak);

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 5, 20, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: _confirmQuit,
                        icon: const Icon(Icons.close_rounded, size: 22),
                        color: p.text,
                        tooltip: 'End session',
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.circle, size: 7, color: p.orange),
                      const SizedBox(width: 6),
                      Text(
                        'VOCABULARY DRILL',
                        style: PracticeText.labelAccent(p),
                      ),
                      const Spacer(),
                      Text(
                        '${_index + 1} / ${cards.length}',
                        style: PracticeText.strong(p).copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: PracticeProgressBar(
                      value: (_index + 1) / cards.length,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Stack(
                  children: [
                    if (cards.length - _index > 1)
                      const Positioned(
                        left: 0,
                        right: 0,
                        top: 26,
                        bottom: 26,
                        child: _Peek(),
                      ),
                    Positioned.fill(
                      left: 14,
                      right: 14,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _toggle,
                        child: RepaintBoundary(
                          child: AnimatedBuilder(
                            animation: _flip,
                            builder: (context, _) {
                              final t = Curves.easeInOutCubic.transform(
                                _flip.value,
                              );
                              return Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.identity()
                                  ..setEntry(3, 2, 0.0012)
                                  ..rotateY(t * math.pi),
                                child: t > 0.5
                                    ? Transform(
                                        alignment: Alignment.center,
                                        transform: Matrix4.rotationY(math.pi),
                                        child: back,
                                      )
                                    : front,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnswerButton(
                    icon: Icons.close_rounded,
                    label: _back ? 'AGAIN' : 'Again',
                    hint: _back ? null : '+1 min',
                    primary: false,
                    onTap: () => _answer(false),
                  ),
                  const SizedBox(width: 56),
                  AnswerButton(
                    icon: Icons.check_rounded,
                    label: _back ? 'GOT IT' : 'Got it',
                    hint: _back ? null : '3 days',
                    primary: true,
                    onTap: () => _answer(true),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Card pieces
// ---------------------------------------------------------------------------

/// Background for boxes sitting on the card (example, translations, hint).
Color _inset(PracticePalette p) =>
    p.bg.withValues(alpha: p.isDark ? 0.55 : 0.85);

class _Peek extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface.withValues(alpha: p.isDark ? 0.7 : 0.9),
        borderRadius: const BorderRadius.all(Radius.circular(28)),
        border: Border.fromBorderSide(BorderSide(color: p.stroke)),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: p.stroke),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(
              p.orange.withValues(alpha: p.isDark ? 0.12 : 0.07),
              p.surfaceHigh,
            ),
            p.surface,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: p.isDark
                ? p.orange.withValues(alpha: 0.18)
                : Colors.black.withValues(alpha: 0.08),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Padding(padding: const EdgeInsets.all(20), child: child),
    );
  }
}

class _FaceBody extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: c.maxHeight),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: children,
          ),
        ),
      ),
    );
  }
}

class _FrontFace extends StatelessWidget {
  const new({required this.card, this.onSpeak});

  final Flashcard card;
  final ValueChanged<String>? onSpeak;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return _CardShell(
      child: Stack(
        children: [
          Positioned.fill(
            child: _FaceBody(
              children: [
                const SizedBox(height: 36),
                Column(
                  children: [
                    _Illustration(imageUrl: card.imageUrl),
                    const SizedBox(height: 18),
                    Text(
                      card.term,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w800,
                        color: p.text,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ExampleBox(card: card),
                    const SizedBox(height: 16),
                    const Center(
                      child: _HintPill(
                        icon: Icons.touch_app_rounded,
                        text: 'Tap anywhere to flip definition',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: SpeakButton(onTap: () => onSpeak?.call(card.term)),
          ),
        ],
      ),
    );
  }
}

class _BackFace extends StatelessWidget {
  const new({required this.card, this.onSpeak});

  final Flashcard card;
  final ValueChanged<String>? onSpeak;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return _CardShell(
      child: _FaceBody(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  TagChip(
                    label: 'REVEALED',
                    color: p.orange,
                    icon: Icons.circle,
                    iconSize: 6,
                  ),
                  const Spacer(),
                  SpeakButton(onTap: () => onSpeak?.call(card.term)),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                card.term,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: p.text,
                ),
              ),
              const SizedBox(height: 14),
              for (final t in card.translations)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _TranslationRow(text: t),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ExampleBox(card: card, showTranslation: true),
              const SizedBox(height: 16),
              const Center(
                child: _HintPill(
                  icon: Icons.sync_rounded,
                  text: 'Tap card to flip back',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const new({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);
    final placeholder = Icon(
      Icons.auto_stories_rounded,
      size: 32,
      color: p.orange.withValues(alpha: 0.75),
    );
    final c1 = p.orange.withValues(alpha: p.isDark ? 0.22 : 0.14);
    final c2 = p.orange.withValues(alpha: p.isDark ? 0.05 : 0.03);

    final url = imageUrl;
    final iconWidget = url == null
        ? placeholder
        : ClipOval(
            child: Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => placeholder,
            ),
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: p.orange.withValues(alpha: 0.28)),
        gradient: RadialGradient(colors: [c1, c2]),
      ),
      child: SizedBox(width: 88, height: 88, child: iconWidget),
    );
  }
}

class _TranslationRow extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: _inset(p),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.stroke),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Text(
          text,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: p.text,
          ),
        ),
      ),
    );
  }
}

class _ExampleBox extends StatelessWidget {
  const new({required this.card, this.showTranslation = false});

  final Flashcard card;
  final bool showTranslation;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    final base = TextStyle(
      fontSize: 13.5,
      height: 1.5,
      fontStyle: FontStyle.italic,
      color: p.text,
    );
    final accent = TextStyle(
      fontWeight: FontWeight.w700,
      color: p.orange,
      decoration: TextDecoration.underline,
      decorationColor: p.orange,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: _inset(p),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.stroke),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showTranslation) ...[
              Row(
                children: [
                  Icon(Icons.format_quote_rounded, size: 14, color: p.orange),
                  const SizedBox(width: 4),
                  Text('EXAMPLE IN CONTEXT', style: PracticeText.label(p)),
                ],
              ),
              const SizedBox(height: 8),
            ],
            Text.rich(
              TextSpan(
                style: base,
                children: [
                  const TextSpan(text: '“'),
                  ...highlightSpans(card.example, card.highlight, accent),
                  const TextSpan(text: '”'),
                ],
              ),
            ),
            if (showTranslation) ...[
              const SizedBox(height: 10),
              Text(
                card.exampleTranslation,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: 13, height: 1.5, color: p.textDim),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HintPill extends StatelessWidget {
  const new({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: _inset(p),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.stroke),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: p.orange),
            const SizedBox(width: 6),
            Text(text, style: TextStyle(fontSize: 11, color: p.textDim)),
          ],
        ),
      ),
    );
  }
}
