import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_translator_test/core/error/app_exception.dart';
import 'package:smart_translator_test/core/error/app_observability.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/example_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/save_term_request.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term.dart';
import 'package:smart_translator_test/features/vocabulary/data/models/term_definitions.dart';
import 'package:smart_translator_test/features/vocabulary/domain/entities/term_entity.dart';
import 'package:smart_translator_test/features/vocabulary/domain/repositories/vocabulary_repository.dart';

part 'vocabulary_state.dart';

class VocabularyCubit extends Cubit<VocabularyState> {
  final VocabularyRepository vocabularyRepository;

  /// In-memory cache of loaded terms for local list updates.
  List<Term> _cachedTerms = [];

  List<Term> get cachedTerms => _cachedTerms;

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

  Set<String> _cachedTermKeys = {};

  static String _buildTermKey(String word, String? src, String? tgt) {
    return '${word.trim().toLowerCase()}_${src ?? ''}_${tgt ?? ''}';
  }

  void _syncTermKeys() {
    _cachedTermKeys = _cachedTerms
        .map(
          (t) => _buildTermKey(t.termWord, t.sourceLanguage, t.targetLanguage),
        )
        .toSet();
  }

  bool isTermSavedOnline(
    String word, {
    String? sourceLanguage,
    String? targetLanguage,
  }) {
    return _cachedTermKeys.contains(
      _buildTermKey(word, sourceLanguage, targetLanguage),
    );
  }

  Term? getSavedOnlineTerm(
    String word, {
    String? sourceLanguage,
    String? targetLanguage,
  }) {
    final lower = word.trim().toLowerCase();
    for (final term in _cachedTerms) {
      if (term.termWord.trim().toLowerCase() != lower) continue;
      if (sourceLanguage != null && sourceLanguage.isNotEmpty) {
        if (term.sourceLanguage == null ||
            term.sourceLanguage != sourceLanguage) {
          continue;
        }
      }
      if (targetLanguage != null && targetLanguage.isNotEmpty) {
        if (term.targetLanguage == null ||
            term.targetLanguage != targetLanguage) {
          continue;
        }
      }
      return term;
    }
    return null;
  }

  VocabularyCubit(this.vocabularyRepository) : super(const VocabularyInitial());

  Term _mapSaveRequestToTerm(SaveTermRequest req) {
    return Term(
      id: 0,
      termWord: req.termWord,
      sourceLanguage: req.sourceLanguage.backendValue,
      targetLanguage: req.targetLanguage.backendValue,
      termDefinitions: req.termDefinitions
          .map((d) => TermDefinition(id: 0, definition: d))
          .toSet(),
      termExamples: req.exampleSentence.isNotEmpty
          ? {Example(id: 0, exampleSentence: req.exampleSentence)}
          : {},
      exampleDefinitions: req.exampleDefinition.isNotEmpty
          ? {ExampleDefinition(id: 0, exampleDefinition: req.exampleDefinition)}
          : {},
    );
  }

  Future<Term?> confirmTermSave(SaveTermRequest saveTermRequest) async {
    emit(VocabularyLoaded(terms: _cachedTerms, isSaving: true));
    try {
      final response = await vocabularyRepository.confirmTermSave(
        termWord: saveTermRequest.termWord,
        sourceLanguage: saveTermRequest.sourceLanguage.backendValue,
        targetLanguage: saveTermRequest.targetLanguage.backendValue,
        definitions: saveTermRequest.termDefinitions.toSet(),
        exampleSentence: saveTermRequest.exampleSentence,
        exampleDefinition: saveTermRequest.exampleDefinition,
      );

      if (response.statusCode == 409) {
        return await _handleExistingTermConflict(saveTermRequest);
      }

      if (response.data != null ||
          response.statusCode == 200 ||
          response.statusCode == 201) {
        final serverTermEntity = response.data;
        final termWithLangs = serverTermEntity != null
            ? Term(
                id: serverTermEntity.id,
                termWord: serverTermEntity.termWord,
                sourceLanguage:
                    (serverTermEntity.sourceLanguage != null &&
                        serverTermEntity.sourceLanguage!.isNotEmpty)
                    ? serverTermEntity.sourceLanguage
                    : saveTermRequest.sourceLanguage.backendValue,
                targetLanguage:
                    (serverTermEntity.targetLanguage != null &&
                        serverTermEntity.targetLanguage!.isNotEmpty)
                    ? serverTermEntity.targetLanguage
                    : saveTermRequest.targetLanguage.backendValue,
                termDefinitions: serverTermEntity.definitions
                    .map((d) => TermDefinition(id: 0, definition: d))
                    .toSet(),
                termExamples: serverTermEntity.examples
                    .map((ex) => Example(id: 0, exampleSentence: ex))
                    .toSet(),
                exampleDefinitions: serverTermEntity.exampleDefinitions
                    .map(
                      (ed) => ExampleDefinition(id: 0, exampleDefinition: ed),
                    )
                    .toSet(),
              )
            : _mapSaveRequestToTerm(saveTermRequest);

        // Update local list instead of re-fetching all terms from the server
        _cachedTerms = [
          termWithLangs,
          ..._cachedTerms.where((t) => t.termWord != termWithLangs.termWord),
        ];
        _syncTermKeys();
        try {
          if (termWithLangs.id > 0) {
            await vocabularyRepository.updateLocalTerm(
              _mapTermToEntity(termWithLangs),
            );
          }
        } catch (e, st) {
          AppLogger.warning(
            'VocabularyCubit.confirmTermSave failed to update local term cache',
            e,
            st,
          );
        }
        emit(
          VocabularyLoaded(
            terms: _cachedTerms,
            isSaving: false,
            savedTerm: termWithLangs,
          ),
        );
        return termWithLangs;
      } else {
        final errorMsg = response.message.isNotEmpty
            ? response.message
            : 'Failed to sync term online';
        throw AppException(errorMsg, statusCode: response.statusCode);
      }
    } catch (e) {
      final appEx = e is AppException ? e : ApiErrorHandler.handle(e);
      if (appEx.statusCode == 409) {
        return await _handleExistingTermConflict(saveTermRequest);
      }
      emit(
        VocabularyLoaded(
          terms: _cachedTerms,
          isSaving: false,
          message: appEx.message,
        ),
      );
      rethrow;
    }
  }

  Future<Term> _handleExistingTermConflict(
    SaveTermRequest saveTermRequest,
  ) async {
    try {
      final allResponse = await vocabularyRepository.getAllTerms();
      if (allResponse.data != null) {
        _cachedTerms = allResponse.data!.map(_mapEntityToTerm).toList();
        _syncTermKeys();
        final existing = _cachedTerms.firstWhere(
          (t) =>
              t.termWord.trim().toLowerCase() ==
                  saveTermRequest.termWord.trim().toLowerCase() &&
              (t.targetLanguage == null ||
                  t.targetLanguage ==
                      saveTermRequest.targetLanguage.backendValue),
          orElse: () => _mapSaveRequestToTerm(saveTermRequest),
        );
        if (existing.id > 0) {
          try {
            await vocabularyRepository.updateLocalTerm(
              _mapTermToEntity(existing),
            );
          } catch (e, st) {
            AppLogger.warning(
              'VocabularyCubit._handleExistingTermConflict failed to update local term',
              e,
              st,
            );
          }
        }
        emit(
          VocabularyLoaded(
            terms: _cachedTerms,
            isSaving: false,
            savedTerm: existing,
          ),
        );
        return existing;
      }
    } catch (e, st) {
      AppLogger.warning(
        'VocabularyCubit._handleExistingTermConflict failed to fetch synced terms',
        e,
        st,
      );
    }
    // Fallback if getAllTerms fails
    final fallbackTerm = _mapSaveRequestToTerm(saveTermRequest);
    emit(
      VocabularyLoaded(
        terms: _cachedTerms,
        isSaving: false,
        savedTerm: fallbackTerm,
      ),
    );
    return fallbackTerm;
  }

  Future<void> getTermById(int id) async {
    emit(VocabularyLoaded(terms: _cachedTerms, isLoading: true));
    try {
      final response = await vocabularyRepository.getTermById(id);
      if (response.data != null) {
        emit(
          TermDetailLoaded(
            terms: _cachedTerms,
            term: _mapEntityToTerm(response.data!),
          ),
        );
      } else {
        emit(VocabularyLoaded(terms: _cachedTerms, message: response.message));
      }
    } catch (e) {
      final error = e.toString().replaceAll("Exception: ", "");
      emit(VocabularyLoaded(terms: _cachedTerms, message: error));
    }
  }

  Future<void> getAllTerms({bool force = false}) async {
    if (!force && state is VocabularyLoaded && _cachedTerms.isNotEmpty) {
      return;
    }
    emit(VocabularyLoaded(terms: _cachedTerms, isLoading: true));
    try {
      final response = await vocabularyRepository.getAllTerms();
      if (response.data != null) {
        _cachedTerms = response.data!.map(_mapEntityToTerm).toList();
        _syncTermKeys();
        try {
          await vocabularyRepository.updateLocalTerms(
            _cachedTerms.map(_mapTermToEntity).toList(),
          );
        } catch (e, st) {
          AppLogger.warning(
            'VocabularyCubit.getAllTerms failed to update local term cache',
            e,
            st,
          );
        }
        emit(VocabularyLoaded(terms: _cachedTerms));
      } else {
        emit(VocabularyLoaded(terms: _cachedTerms, message: response.message));
      }
    } catch (e) {
      final error = e.toString().replaceAll("Exception: ", "");
      emit(VocabularyLoaded(terms: _cachedTerms, message: error));
    }
  }

  Future<void> deleteTermById(int id) async {
    // Optimistic delete: remove from local list immediately
    final previousTerms = List<Term>.from(_cachedTerms);
    _cachedTerms.removeWhere((t) => t.id == id);
    _syncTermKeys();
    emit(VocabularyLoaded(terms: List.unmodifiable(_cachedTerms)));

    try {
      final response = await vocabularyRepository.deleteTermById(id);
      if (response.statusCode == 200 || response.statusCode == 204) {
        await vocabularyRepository.resetLocalTermCloudStatus(id);
      } else {
        // Rollback on failure
        _cachedTerms = previousTerms;
        _syncTermKeys();
        emit(VocabularyLoaded(terms: _cachedTerms, message: response.message));
      }
    } catch (e) {
      // Rollback on error
      _cachedTerms = previousTerms;
      _syncTermKeys();
      final error = e.toString().replaceAll("Exception: ", "");
      emit(VocabularyLoaded(terms: _cachedTerms, message: error));
    }
  }

  Future<List<Term>> getLocalRecentTerms({int limit = 5}) async {
    final entities = await vocabularyRepository.getLocalRecentTerms(
      limit: limit,
    );
    return entities.map(_mapEntityToTerm).toList();
  }

  Future<Term?> getLocalWordOfTheDay() async {
    final entity = await vocabularyRepository.getLocalWordOfTheDay();
    return entity != null ? _mapEntityToTerm(entity) : null;
  }

  void reset() {
    _cachedTerms = [];
    _syncTermKeys();
    emit(const VocabularyInitial());
  }
}
