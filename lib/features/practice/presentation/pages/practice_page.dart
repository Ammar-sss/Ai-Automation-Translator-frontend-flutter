import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/app_snackbar.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/network/elevenlabs_service.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/services/audio_player_service.dart';
import 'package:smart_translator_test/core/services/pronunciation_cubit.dart';
import 'package:smart_translator_test/core/storage/practice_streak_service.dart';
import 'package:smart_translator_test/core/util/language_detect.dart';
import 'package:smart_translator_test/features/practice/presentation/controller/practice_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/folder_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';

import '../models/practice_models.dart';
import 'flashcard_practice_page.dart';

class PracticePage extends StatefulWidget {
  const new({
    super.key,
    this.folder,
    this.initialTerms,
    this.audioPlayerService,
    this.streakService,
  });

  final FolderEntity? folder;
  final List<TermEntity>? initialTerms;
  final AudioPlayerService? audioPlayerService;
  final PracticeStreakService? streakService;

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  List<Flashcard> _flashcards = [];
  bool _isLoading = true;
  bool _loadFailed = false;

  late final ElevenLabsService _elevenLabsService;
  late final AudioPlayerService _audioPlayerService;
  late final PracticeStreakService _streakService;

  @override
  void initState() {
    super.initState();
    try {
      _elevenLabsService = context.read<ElevenLabsService>();
    } on ProviderNotFoundException {
      _elevenLabsService = ElevenLabsService();
    }
    _audioPlayerService =
        widget.audioPlayerService ?? context.read<AudioPlayerService>();
    _streakService =
        widget.streakService ?? context.read<PracticeStreakService>();
    unawaited(_loadDeck());
  }

  Flashcard _mapEntityToFlashcard(TermEntity e) {
    final meaning = e.definitions.isNotEmpty ? e.definitions.first : '';
    final example = e.examples.isNotEmpty ? e.examples.first : e.termWord;
    final exampleTranslation = e.exampleDefinitions.isNotEmpty
        ? e.exampleDefinitions.first
        : '';
    final defs = e.definitions.toList();
    return Flashcard(
      term: e.termWord,
      meaning: meaning.isEmpty ? e.termWord : meaning,
      translations: defs.isEmpty ? [e.termWord] : defs,
      example: example,
      highlight: e.termWord,
      exampleTranslation: exampleTranslation,
    );
  }

  Future<void> _loadDeck() async {
    var cards = <Flashcard>[];
    var failed = false;

    if (widget.initialTerms != null) {
      cards = widget.initialTerms!.map(_mapEntityToFlashcard).toList();
    } else if (widget.folder != null) {
      try {
        final entities = await context.read<PracticeCubit>().loadFolderTerms(
          widget.folder!.id,
        );
        cards = entities.map(_mapEntityToFlashcard).toList();
      } on Object catch (_) {
        failed = true;
      }
    } else {
      try {
        final vocabCubit = context.read<VocabularyCubit>();
        var terms = await vocabCubit.localTerms();
        if (terms.isEmpty) {
          await vocabCubit.getAllTerms();
          terms = vocabCubit.cachedTerms;
        } else {
          unawaited(vocabCubit.getAllTerms());
        }
        cards = terms.map(_mapEntityToFlashcard).toList();
      } on Object catch (e, st) {
        failed = true;
        AppLogger.error('PracticePage._loadDeck all terms failed', e, st);
      }
    }

    if (mounted) {
      setState(() {
        _flashcards = cards;
        _isLoading = false;
        _loadFailed = failed && cards.isEmpty;
      });
    }
  }

  Future<void> _speakWord(String text) async {
    try {
      final code = detectLanguageCode(text) ?? 'en';
      PronunciationCubit? pronunciationCubit;
      try {
        pronunciationCubit = context.read<PronunciationCubit>();
      } on ProviderNotFoundException {
        pronunciationCubit = null;
      }

      if (pronunciationCubit != null) {
        await pronunciationCubit.pronounce(text, languageCode: code);
      } else {
        final audioBytes = await _elevenLabsService.textToSpeech(
          text,
          languageCode: code,
        );
        if (!mounted) return;
        if (audioBytes != null) {
          await _audioPlayerService.playBytes(audioBytes);
        } else {
          showAppSnackBar(
            context,
            context.l10n.practiceFailedToPlayAudio,
            isError: true,
          );
        }
      }
    } on Object catch (e, st) {
      AppLogger.error('PracticePage._speakWord', e, st);
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.practiceFailedToPlayAudio,
          isError: true,
        );
      }
    }
  }

  Future<int> _completeSession() async {
    await _streakService.recordPracticeToday();
    return await _streakService.getCurrentStreakDays();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
    );

    if (_isLoading) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlayStyle,
        child: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    if (_loadFailed) {
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: overlayStyle,
        child: Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.practiceCouldNotLoad),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() => _isLoading = true);
                    unawaited(_loadDeck());
                  },
                  child: Text(l10n.practiceRetry),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: FlashcardPracticePage(
        savedCards: _flashcards,
        onTranslate: () => context.go(AppRoutes.translate),
        onBrowse: () => context.go(AppRoutes.vocabulary),
        onAddWord: (word) {
          showAppSnackBar(context, l10n.practiceWordAdded(word));
        },
        onSpeak: _speakWord,
        onSessionCompleted: _completeSession,
      ),
    );
  }
}
