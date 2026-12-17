import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/app_snackbar.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/network/elevenlabs_service.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/storage/app_database.dart'
    show Folder;
import 'package:smart_translator_test/core/util/language_detect.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/empty_deck_illustration.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/pill.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/practice_card_back.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/practice_card_front.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/practice_rating_controls.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/practice_revealed_controls.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/summary_stat_tile.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/tricky_term_row.dart';
import 'package:smart_translator_test/features/practice/presentation/widgets/user_avatar.dart';

class PracticePage extends StatefulWidget {
  final Folder? folder;
  final List<Term>? initialTerms;

  const PracticePage({super.key, this.folder, this.initialTerms});

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage>
    with SingleTickerProviderStateMixin {
  List<Term> _deck = [];
  int _currentIndex = 0;
  bool _isLoading = true;
  bool _isFlipped = false;

  // Session stats (keyed by deck index so unsynced id: 0 terms never collide)
  final Set<int> _masteredIndices = {};
  final List<Term> _trickyTerms = [];
  bool _isSessionFinished = false;
  late DateTime _sessionStartTime;
  Duration _sessionDuration = Duration.zero;

  // Card Flip Animation
  late final AnimationController _flipController;
  late final Animation<double> _flipAnimation;

  // Audio TTS
  late final ElevenLabsService _elevenLabsService;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlayingAudio = false;

  @override
  void initState() {
    super.initState();
    try {
      _elevenLabsService = context.read<ElevenLabsService>();
    } on ProviderNotFoundException {
      _elevenLabsService = ElevenLabsService();
    }
    _sessionStartTime = DateTime.now();

    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );

    _flipAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOutCubic),
    );

    _flipController.addListener(() {
      if (_flipController.value >= 0.5 && !_isFlipped) {
        setState(() => _isFlipped = true);
      } else if (_flipController.value < 0.5 && _isFlipped) {
        setState(() => _isFlipped = false);
      }
    });

    _loadDeck();
  }

  @override
  void dispose() {
    _flipController.dispose();
    _audioPlayer.dispose();
    super.dispose();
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
    setState(() => _isLoading = true);

    List<Term> terms = [];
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
        AppLogger.error('PracticePage._loadDeck folder terms failed', e, st);
      }
    } else {
      try {
        final vocabCubit = context.read<VocabularyCubit>();
        await vocabCubit.getAllTerms();
        terms = List.from(vocabCubit.cachedTerms);
      } catch (e, st) {
        AppLogger.error('PracticePage._loadDeck all terms failed', e, st);
      }
    }

    if (mounted) {
      setState(() {
        _deck = terms;
        _isLoading = false;
        _sessionStartTime = DateTime.now();
      });
    }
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
    if (_isPlayingAudio) return;
    setState(() => _isPlayingAudio = true);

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
        showAppSnackBar(context, 'Audio synthesis unavailable');
      }
    } catch (e, st) {
      AppLogger.error('PracticePage._speakCurrentTerm', e, st);
      if (mounted) {
        showAppSnackBar(context, 'Failed to play audio');
      }
    } finally {
      if (mounted) {
        setState(() => _isPlayingAudio = false);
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
      setState(() {
        _currentIndex++;
        _isFlipped = false;
      });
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
      _isFlipped = false;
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: _onClose,
          ),
          title: const Text('Loading Practice...'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_deck.isEmpty) {
      return _buildEmptyState(context);
    }

    if (_isSessionFinished) {
      return _buildSessionSummary(context);
    }

    return Focus(
      autofocus: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.space) {
          _toggleFlip();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: _buildActiveSession(context),
    );
  }

  PreferredSizeWidget _buildAppBar({
    required String title,
    required VoidCallback onClose,
    String? closeTooltip,
  }) {
    return AppBar(
      centerTitle: true,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(Icons.close_rounded),
        tooltip: closeTooltip,
        onPressed: onClose,
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
      ),
      actions: const [
        Padding(padding: EdgeInsets.only(right: 16), child: UserAvatar()),
      ],
    );
  }

  void _confirmQuit() {
    showDialog<bool>(
      context: context,
      builder: (ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        return AlertDialog(
          title: const Text('Quit practice session?'),
          content: const Text(
            'Your current session progress will not be saved.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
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
              child: const Text('Quit'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(title: 'Practice', onClose: _onClose),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const EmptyDeckIllustration(saved: 0, needed: 5),
            const SizedBox(height: 24),
            Text(
              'No terms to practice yet',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Add at least 5 terms to your vocabulary to start practicing.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.go(AppRoutes.vocabulary),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add terms'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveSession(BuildContext context) {
    final term = _deck[_currentIndex];
    final progress = (_currentIndex + 1) / _deck.length;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: _buildAppBar(title: 'Practice Session', onClose: _confirmQuit),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              // Progress Bar & Counter
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: scheme.surfaceContainerHigh,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          scheme.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    '${_currentIndex + 1}/${_deck.length}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Sub-header (Folder / Category badge & Hint)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Pill(
                    color: scheme.secondaryContainer,
                    child: Text(
                      widget.folder != null
                          ? widget.folder!.name.toUpperCase()
                          : 'VOCABULARY DRILL',
                      style: TextStyle(
                        color: scheme.onSecondaryContainer,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.space_bar_rounded,
                        size: 14,
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Space to flip',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Interactive Flashcard (Front / Back Flip View)
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 500),
                    child: AnimatedBuilder(
                      animation: _flipAnimation,
                      builder: (context, child) {
                        final angle = _flipAnimation.value * math.pi;
                        final isShowingBack = angle >= math.pi / 2;

                        return Transform(
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY(angle),
                          alignment: Alignment.center,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _toggleFlip,
                            child: isShowingBack
                                ? Transform(
                                    transform: Matrix4.identity()
                                      ..rotateY(math.pi),
                                    alignment: Alignment.center,
                                    child: PracticeCardBack(
                                      term: term,
                                      isPlayingAudio: _isPlayingAudio,
                                      onSpeakPressed: () =>
                                          _speakCurrentTerm(term.termWord),
                                      onTap: _toggleFlip,
                                    ),
                                  )
                                : PracticeCardFront(
                                    term: term,
                                    isPlayingAudio: _isPlayingAudio,
                                    onSpeakPressed: () =>
                                        _speakCurrentTerm(term.termWord),
                                    onTap: _toggleFlip,
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: KeyedSubtree(
                    key: ValueKey<bool>(_isFlipped),
                    child: _isFlipped
                        ? PracticeRevealedControls(
                            onAgain: () => _handleAnswer(isMastered: false),
                            onGotIt: () => _handleAnswer(isMastered: true),
                          )
                        : PracticeRatingControls(
                            onAgain: () => _handleAnswer(isMastered: false),
                            onHard: () =>
                                _handleAnswer(isMastered: false, isHard: true),
                            onGotIt: () => _handleAnswer(isMastered: true),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSessionSummary(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final totalCards = _deck.length;
    final masteredCount = _masteredIndices.length;
    final accuracy = totalCards > 0
        ? (masteredCount / totalCards * 100).round()
        : 0;
    final minutes = _sessionDuration.inMinutes;
    final seconds = _sessionDuration.inSeconds % 60;
    final timeStr = minutes > 0 ? '${minutes}m ${seconds}s' : '${seconds}s';

    return Scaffold(
      appBar: _buildAppBar(title: 'Session Summary', onClose: _onClose),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primaryContainer.withValues(alpha: 0.4),
                ),
                child: Center(
                  child: Text(
                    '$accuracy%',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: scheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                accuracy >= 80 ? 'Fantastic Job!' : 'Keep Practicing!',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'You reviewed $totalCards terms in $timeStr',
                style: TextStyle(
                  fontSize: 14,
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$masteredCount of $totalCards terms mastered',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$accuracy% score',
                style: TextStyle(
                  fontSize: 14,
                  color: scheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: SummaryStatTile(
                      icon: Icons.check_circle_rounded,
                      color: Colors.green,
                      value: '$masteredCount',
                      label: 'Mastered',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SummaryStatTile(
                      icon: Icons.refresh_rounded,
                      color: Colors.amber,
                      value: '${_trickyTerms.length}',
                      label: 'To Review',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              if (_trickyTerms.isNotEmpty) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Tricky Terms (${_trickyTerms.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _trickyTerms.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final term = _trickyTerms[i];
                    return TrickyTermRow(term: term);
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _restartWithTrickyTerms,
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Review Tricky Terms'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ] else ...[
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _onClose,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Done'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
