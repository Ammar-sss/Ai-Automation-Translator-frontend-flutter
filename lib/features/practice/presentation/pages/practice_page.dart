import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/app_snackbar.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/core/network/elevenlabs_service.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/storage/app_database.dart'
    show Folder;
import 'package:smart_translator_test/core/storage/practice_streak_service.dart';
import 'package:smart_translator_test/core/util/language_detect.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/folder_cubit.dart';
import 'package:smart_translator_test/features/vocabulary/presentation/controller/vocabulary_cubit.dart';

import '../models/practice_models.dart';
import 'flashcard_practice_page.dart';

class PracticePage extends StatefulWidget {
  const new({super.key, this.folder, this.initialTerms});

  final Folder? folder;
  final List<Term>? initialTerms;

  @override
  State<PracticePage> createState() => _PracticePageState();
}

class _PracticePageState extends State<PracticePage> {
  List<Flashcard> _flashcards = [];
  bool _isLoading = true;
  bool _loadFailed = false;

  late final ElevenLabsService _elevenLabsService;

  @override
  void initState() {
    super.initState();
    PracticeStreakService.instance.recordPracticeToday();
    try {
      _elevenLabsService = context.read<ElevenLabsService>();
    } on ProviderNotFoundException {
      _elevenLabsService = ElevenLabsService();
    }
    _loadDeck();
  }

  Flashcard _mapTermToFlashcard(Term term) {
    final meaning = term.termDefinitions.isNotEmpty
        ? term.termDefinitions.first.definition
        : '';
    final translations = term.termDefinitions.map((d) => d.definition).toList();
    final example = term.termExamples.isNotEmpty
        ? term.termExamples.first.exampleSentence
        : term.termWord;
    final exampleTranslation = term.exampleDefinitions.isNotEmpty
        ? term.exampleDefinitions.first.exampleDefinition
        : '';
    final fallback = meaning.isEmpty ? term.termWord : meaning;
    return Flashcard(
      term: term.termWord,
      meaning: meaning.isEmpty ? term.termWord : meaning,
      translations: [if (translations.isEmpty) fallback, ...translations],
      example: example,
      highlight: term.termWord,
      exampleTranslation: exampleTranslation,
    );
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

    if (widget.initialTerms != null && widget.initialTerms!.isNotEmpty) {
      cards = widget.initialTerms!.map(_mapTermToFlashcard).toList();
    } else if (widget.folder != null) {
      try {
        final folderCubit = context.read<FolderCubit>();
        final entities = await folderCubit.folderRepository.getTermsByFolderId(
          widget.folder!.id,
        );
        cards = entities.map(_mapEntityToFlashcard).toList();
      } catch (e, st) {
        failed = true;
        AppLogger.error('PracticePage._loadDeck folder terms failed', e, st);
      }
    } else {
      try {
        final vocabCubit = context.read<VocabularyCubit>();
        await vocabCubit.getAllTerms();
        cards = vocabCubit.cachedTerms.map(_mapTermToFlashcard).toList();
      } catch (e, st) {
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
      await _elevenLabsService.textToSpeech(text, languageCode: code);
    } catch (e, st) {
      AppLogger.error('PracticePage._speakWord', e, st);
      if (mounted) {
        showAppSnackBar(context, 'Failed to play audio');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_loadFailed) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not load flashcards'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() => _isLoading = true);
                  _loadDeck();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return FlashcardPracticePage(
      savedCards: _flashcards,
      onTranslate: () => context.go(AppRoutes.translate),
      onBrowse: () => context.go(AppRoutes.vocabulary),
      onAddWord: (word) {
        showAppSnackBar(context, 'Added $word');
      },
      onSpeak: _speakWord,
    );
  }
}
