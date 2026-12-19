import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_translator_test/core/storage/app_database.dart'
    show Folder;
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';

import 'practice_state.dart';

class PracticeCubit extends Cubit<PracticeState> {
  new({this.folderRepository, this.vocabularyRepository})
    : super(const PracticeInitial());

  final FolderRepository? folderRepository;
  final VocabularyRepository? vocabularyRepository;

  late DateTime _sessionStartTime;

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

  Future<void> loadDeck({Folder? folder, List<Term>? initialTerms}) async {
    emit(const PracticeLoading());
    try {
      var terms = <Term>[];
      if (initialTerms != null && initialTerms.isNotEmpty) {
        terms = List.from(initialTerms);
      } else if (folder != null && folderRepository != null) {
        final entities = await folderRepository!.getTermsByFolderId(folder.id);
        terms = entities.map(_mapEntityToTerm).toList();
      } else if (vocabularyRepository != null) {
        final entities = await vocabularyRepository!.getLocalTerms();
        terms = entities.map(_mapEntityToTerm).toList();
      }

      _sessionStartTime = DateTime.now();

      emit(
        PracticeLoaded(
          deck: terms,
          currentIndex: 0,
          isFlipped: false,
          masteredIndices: const {},
          trickyTerms: const [],
          isSessionFinished: false,
          sessionDuration: Duration.zero,
        ),
      );
    } catch (e) {
      emit(PracticeFailure(message: e.toString()));
    }
  }

  void toggleFlip() {
    final currentState = state;
    if (currentState is PracticeLoaded) {
      emit(currentState.copyWith(isFlipped: !currentState.isFlipped));
    }
  }

  void answerCard({required bool isMastered}) {
    final currentState = state;
    if (currentState is! PracticeLoaded) return;
    if (currentState.deck.isEmpty) return;

    final currentTerm = currentState.deck[currentState.currentIndex];
    final masteredIndices = Set<int>.from(currentState.masteredIndices);
    final trickyTerms = List<Term>.from(currentState.trickyTerms);

    if (isMastered) {
      masteredIndices.add(currentState.currentIndex);
    } else {
      if (!trickyTerms.any(
        (t) => t.id == currentTerm.id && t.termWord == currentTerm.termWord,
      )) {
        trickyTerms.add(currentTerm);
      }
    }

    final nextIndex = currentState.currentIndex + 1;
    final isFinished = nextIndex >= currentState.deck.length;
    final duration = DateTime.now().difference(_sessionStartTime);

    if (isFinished) {
      emit(
        currentState.copyWith(
          masteredIndices: masteredIndices,
          trickyTerms: trickyTerms,
          isSessionFinished: true,
          sessionDuration: duration,
        ),
      );
    } else {
      emit(
        currentState.copyWith(
          currentIndex: nextIndex,
          isFlipped: false,
          masteredIndices: masteredIndices,
          trickyTerms: trickyTerms,
          sessionDuration: duration,
        ),
      );
    }
  }

  void resetSession() {
    final currentState = state;
    if (currentState is PracticeLoaded) {
      _sessionStartTime = DateTime.now();
      emit(
        PracticeLoaded(
          deck: currentState.deck,
          currentIndex: 0,
          isFlipped: false,
          masteredIndices: const {},
          trickyTerms: const [],
          isSessionFinished: false,
          sessionDuration: Duration.zero,
        ),
      );
    }
  }
}
