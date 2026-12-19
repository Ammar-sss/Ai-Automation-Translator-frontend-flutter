import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/app_snackbar.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/network/elevenlabs_service.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/storage/app_database.dart'
    show Folder;
import 'package:smart_translator_test/core/util/language_detect.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/empty_deck_illustration.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/flip_card.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/practice_card_back.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/practice_card_front.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/practice_rating_controls.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/practice_revealed_controls.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/practice_scaffold.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/practice_status_view.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/session_progress_bar.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/session_summary_view.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';

class PracticePage extends StatefulWidget {
  const new({super.key, this.folder, this.initialTerms});

  final Folder? folder;
  final List<Term>? initialTerms;

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage>
    with SingleTickerProviderStateMixin {
  static const Duration _flipDuration = Duration(milliseconds: 340);

  List<Term> _deck = [];
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _loadFailed = false;

  // Session stats (keyed by deck index so unsynced id: 0 terms never collide)
  final Set<int> _masteredIndices = {};
  final List<Term> _trickyTerms = [];
  bool _isSessionFinished = false;
  late DateTime _sessionStartTime;
  Duration _sessionDuration = Duration.zero;

  // Card flip. The flipped flag and audio state live in notifiers so that
  // only the widgets that read them rebuild, not the whole page.
  late final AnimationController _flipController;
  late final CurvedAnimation _flipAnimation;
  final ValueNotifier<bool> _isFlipped = ValueNotifier<bool>(false);

  // Audio TTS
  late final ElevenLabsService _elevenLabsService;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final ValueNotifier<bool> _isPlayingAudio = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    try {
      _elevenLabsService = context.read<ElevenLabsService>();
    } on ProviderNotFoundException {
      _elevenLabsService = ElevenLabsService();
    }
    _sessionStartTime = DateTime.now();

    _flipController = AnimationController(vsync: this, duration: _flipDuration)
      ..addListener(_syncFlipped);
    _flipAnimation = CurvedAnimation(
      parent: _flipController,
      curve: Curves.easeInOutCubic,
    );

    _loadDeck();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _flipController.duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _flipDuration;
  }

  @override
  void dispose() {
    _flipAnimation.dispose();
    _flipController.dispose();
    _isFlipped.dispose();
    _isPlayingAudio.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _syncFlipped() {
    _isFlipped.value = _flipController.value >= 0.5;
  }

  Term _mapEntityToTerm(TermEntity e) => Term(
    id: e.id,
    termWord: e.termWord,
    sourceLanguage: e.sourceLanguage,
    targetLanguage: e.targetLanguage,
    termDefinitions: e.definitions
        .map((d) => TermDefinition(id: 0, definition: d))
        .toSet(),
    termExamples: e.examples
        .map((ex) => Example(id: 0, exampleSentence: ex))
        .toSet(),
    exampleDefinitions: e.exampleDefinitions
        .map((ed) => ExampleDefinition(id: 0, exampleDefinition: ed))
        .toSet(),
  );

  Future<void> _loadDeck() async {
    var terms = <Term>[];
    var failed = false;

    if (widget.initialTerms != null && widget.initialTerms!.isNotEmpty) {
      terms = List.from(widget.initialTerms!);
    } else if (widget.folder != null) {
      try {
        final folderCubit = context.read<FolderCubit>();
        final entities = await folderCubit.folderRepository.getTermsByFolderId(
          widget.folder!.id,
        );
        terms = entities.map(_mapEntityToTerm).toList();
      } catch (e, st) {
        failed = true;
        AppLogger.error('PracticePage._loadDeck folder terms failed', e, st);
      }
    } else {
      try {
        final vocabCubit = context.read<VocabularyCubit>();
        await vocabCubit.getAllTerms();
        terms = List.from(vocabCubit.cachedTerms);
      } catch (e, st) {
        failed = true;
        AppLogger.error('PracticePage._loadDeck all terms failed', e, st);
      }
    }

    if (mounted) {
      setState(() {
        _deck = terms;
        _isLoading = false;
        _loadFailed = failed && terms.isEmpty;
        _sessionStartTime = DateTime.now();
      });
    }
  }

  void _retryLoad() {
    setState(() {
      _isLoading = true;
      _loadFailed = false;
    });
    _loadDeck();
  }

  void _toggleFlip() {
    if (_flipController.isAnimating) return;
    if (_flipController.isCompleted) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
  }

  Future<void> _speakCurrentTerm(String text) async {
    if (_isPlayingAudio.value) return;
    _isPlayingAudio.value = true;

    try {
      final currentTerm = _deck.isNotEmpty && _currentIndex < _deck.length
          ? _deck[_currentIndex]
          : null;
      final termLang =
          currentTerm?.sourceLanguage ?? currentTerm?.targetLanguage;
      final code = termLang != null && termLang.isNotEmpty
          ? termLang
          : (detectLanguageCode(text) ?? 'en');

      final bytes = await _elevenLabsService.textToSpeech(
        text,
        languageCode: code,
      );

      if (!mounted) return;

      if (bytes != null) {
        await _audioPlayer.stop();
        await _audioPlayer.play(BytesSource(bytes));
      } else {
        showAppSnackBar(context, context.l10n.audioSynthesisUnavailable);
      }
    } catch (e, st) {
      AppLogger.error('PracticePage._speakCurrentTerm', e, st);
      if (mounted) {
        showAppSnackBar(context, context.l10n.failedToPlayAudio);
      }
    } finally {
      if (mounted) {
        _isPlayingAudio.value = false;
      }
    }
  }

  void _handleAnswer({required bool isMastered, bool isHard = false}) {
    if (_deck.isEmpty) return;

    final currentTerm = _deck[_currentIndex];
    if (isMastered) {
      _masteredIndices.add(_currentIndex);
    } else if (isHard) {
      // Re-insert card 2 positions ahead for spaced repetition interval in the same session
      final insertIndex = math.min(_currentIndex + 2, _deck.length);
      _deck.insert(insertIndex, currentTerm);

      if (!_trickyTerms.any(
        (t) => t.id == currentTerm.id && t.termWord == currentTerm.termWord,
      )) {
        _trickyTerms.add(currentTerm);
      }
    } else {
      if (!_trickyTerms.any(
        (t) =>
            t.id == currentTerm.id &&
            t.termWord.trim().toLowerCase() ==
                currentTerm.termWord.trim().toLowerCase() &&
            t.sourceLanguage == currentTerm.sourceLanguage &&
            t.targetLanguage == currentTerm.targetLanguage,
      )) {
        _trickyTerms.add(currentTerm);
      }
    }

    if (_currentIndex + 1 < _deck.length) {
      setState(() => _currentIndex++);
      _flipController.reset();
    } else {
      setState(() {
        _sessionDuration = DateTime.now().difference(_sessionStartTime);
        _isSessionFinished = true;
      });
    }
  }

  void _restartWithTrickyTerms() {
    if (_trickyTerms.isEmpty) return;
    setState(() {
      _deck = List.from(_trickyTerms);
      _currentIndex = 0;
      _masteredIndices.clear();
      _trickyTerms.clear();
      _isSessionFinished = false;
      _sessionStartTime = DateTime.now();
    });
    _flipController.reset();
  }

  void _onClose() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      context.go(AppRoutes.vocabulary);
    }
  }

  void _confirmQuit() {
    showDialog<bool>(
      context: context,
      builder: (ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        final l10n = ctx.l10n;
        return AlertDialog(
          title: Text(l10n.quitSessionTitle),
          content: Text(l10n.quitSessionContent),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.keepPracticing),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx, true);
                _onClose();
              },
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              child: Text(l10n.quitSessionAction),
            ),
          ],
        );
      },
    );
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.space) {
      _toggleFlip();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_isLoading) {
      return PracticeScaffold(
        title: l10n.practice,
        closeTooltip: l10n.close,
        onClose: _onClose,
        child: Center(
          child: CircularProgressIndicator(semanticsLabel: l10n.loadingCards),
        ),
      );
    }

    if (_loadFailed) {
      return PracticeScaffold(
        title: l10n.practice,
        closeTooltip: l10n.close,
        onClose: _onClose,
        child: PracticeStatusView(
          leading: Icon(
            Icons.error_outline_rounded,
            size: 56,
            color: Theme.of(context).colorScheme.error,
          ),
          title: l10n.couldNotLoadCardsTitle,
          message: l10n.couldNotLoadCardsMessage,
          actionLabel: l10n.tryAgain,
          actionIcon: Icons.refresh_rounded,
          onAction: _retryLoad,
        ),
      );
    }

    if (_deck.isEmpty) {
      return PracticeScaffold(
        title: l10n.practice,
        closeTooltip: l10n.close,
        onClose: _onClose,
        child: PracticeStatusView(
          leading: const EmptyDeckIllustration(saved: 0, needed: 5),
          title: l10n.noCardsToPracticeTitle,
          message: l10n.noCardsToPracticeMessage,
          actionLabel: l10n.openVocabulary,
          actionIcon: Icons.folder_open_rounded,
          onAction: () => context.go(AppRoutes.vocabulary),
        ),
      );
    }

    if (_isSessionFinished) {
      return PracticeScaffold(
        title: l10n.sessionSummary,
        closeTooltip: l10n.close,
        onClose: _onClose,
        child: SessionSummaryView(
          totalCards: _deck.length,
          masteredCount: _masteredIndices.length,
          trickyTerms: _trickyTerms,
          duration: _sessionDuration,
          onReviewTricky: _restartWithTrickyTerms,
          onDone: _onClose,
        ),
      );
    }

    final term = _deck[_currentIndex];
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    void speak() => _speakCurrentTerm(term.termWord);
    void again() => _handleAnswer(isMastered: false);
    void hard() => _handleAnswer(isMastered: false, isHard: true);
    void gotIt() => _handleAnswer(isMastered: true);

    return Focus(
      autofocus: true,
      onKeyEvent: _onKeyEvent,
      child: PracticeScaffold(
        title: widget.folder?.name ?? l10n.practice,
        closeTooltip: l10n.exitSession,
        onClose: _confirmQuit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SessionProgressBar(
                current: _currentIndex + 1,
                total: _deck.length,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ValueListenableBuilder<bool>(
                  valueListenable: _isPlayingAudio,
                  builder: (context, isPlaying, _) => FlipCard(
                    animation: _flipAnimation,
                    front: PracticeCardFront(
                      term: term,
                      isPlayingAudio: isPlaying,
                      onSpeakPressed: speak,
                      onTap: _toggleFlip,
                    ),
                    back: PracticeCardBack(
                      term: term,
                      isPlayingAudio: isPlaying,
                      onSpeakPressed: speak,
                      onTap: _toggleFlip,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ValueListenableBuilder<bool>(
                valueListenable: _isFlipped,
                builder: (context, flipped, _) => AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  child: flipped
                      ? PracticeRevealedControls(
                          key: const ValueKey<String>('revealed'),
                          onAgain: again,
                          onGotIt: gotIt,
                        )
                      : PracticeRatingControls(
                          key: const ValueKey<String>('rating'),
                          onAgain: again,
                          onHard: hard,
                          onGotIt: gotIt,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
