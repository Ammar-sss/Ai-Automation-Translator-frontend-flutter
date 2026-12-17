import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/folder_repository.dart';

part 'folder_terms_state.dart';

class FolderTermsCubit extends Cubit<FolderTermsState> {
  final FolderRepository folderRepository;

  FolderTermsCubit({required this.folderRepository})
    : super(const FolderTermsInitial());

  TermEntity _mapTermToEntity(Term t) => TermEntity(
    id: t.id,
    termWord: t.termWord,
    sourceLanguage: t.sourceLanguage,
    targetLanguage: t.targetLanguage,
    definitions: t.termDefinitions.map((d) => d.definition).toSet(),
    examples: t.termExamples.map((e) => e.exampleSentence).toSet(),
    exampleDefinitions: t.exampleDefinitions
        .map((ed) => ed.exampleDefinition)
        .toSet(),
  );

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

  Future<void> loadTermsInFolder(int folderId) async {
    emit(FolderTermsLoading(folderId: folderId));
    try {
      final entities = await folderRepository.getTermsByFolderId(folderId);
      final terms = entities.map(_mapEntityToTerm).toList();
      emit(FolderTermsLoaded(folderId: folderId, terms: terms));
    } catch (e) {
      emit(FolderTermsFailure(message: e.toString()));
    }
  }

  Future<void> saveTermToFolder({
    required Term term,
    required int folderId,
  }) async {
    try {
      await folderRepository.saveTermToFolder(
        term: _mapTermToEntity(term),
        folderId: folderId,
      );
      await loadTermsInFolder(folderId);
    } catch (e) {
      emit(
        FolderTermsFailure(
          message: 'Failed to save term to folder: ${e.toString()}',
        ),
      );
      rethrow;
    }
  }

  Future<void> removeTermFromFolder({
    required int termId,
    required int folderId,
    String? termWord,
    String? sourceLanguage,
    String? targetLanguage,
  }) async {
    try {
      await folderRepository.removeTermFromFolder(
        termId: termId,
        folderId: folderId,
        termWord: termWord,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );
      await loadTermsInFolder(folderId);
    } catch (e) {
      emit(
        FolderTermsFailure(message: 'Failed to remove term: ${e.toString()}'),
      );
    }
  }

  void reset() {
    emit(const FolderTermsInitial());
  }
}
